"""把协作台快照（/api/state）和 events.jsonl 整理成示范页的内嵌数据。

用法：py -3.12 build_relay.py <state.json> <events.jsonl>
规则：同一执行者的 start 与其后第一个 done/fail 配成一次运行；不跨执行者拼接。
只收录快照时刻之前的事件。
"""
import ast, datetime as dt, json, os, sys

state = json.load(open(sys.argv[1], encoding="utf-8"))
now = dt.datetime.fromisoformat(state["now"])
T = dt.datetime.fromisoformat
events = [json.loads(l) for l in open(sys.argv[2], encoding="utf-8") if l.strip()]
events = [e for e in events if T(e["ts"]) <= now]
events.sort(key=lambda e: e["ts"])

def lit(v):
    if isinstance(v, (dict, list)) or v is None:
        return v
    try:
        return ast.literal_eval(v)
    except Exception:
        return v

def tok(e):
    t = lit(e.get("tokens"))
    return {"in": t.get("in", 0), "out": t.get("out", 0)} if isinstance(t, dict) else None

window = now - dt.timedelta(hours=72)
by_task = {}
for e in events:
    by_task.setdefault(e["task"], []).append(e)

tasks = []
for t in state["tasks"]:
    if T(t["updated"]) < window and t["status"] == "accepted":
        continue
    evs = by_task.get(t["id"], [])
    plan = next((e for e in evs if e["event"] == "plan"), None)
    dispatches = [{"ts": e["ts"], "to": e.get("to")} for e in evs if e["event"] == "dispatch"]
    runs, open_run = [], {}
    for e in evs:
        a = e["agent"]
        if e["event"] == "start":
            r = {"agent": a, "start": e["ts"], "end": None, "status": "open", "model": e.get("model")}
            runs.append(r); open_run[a] = r
        elif e["event"] in ("done", "fail"):
            r = open_run.pop(a, None)
            if r is None:
                r = {"agent": a, "start": None, "end": None, "status": "open", "model": e.get("model")}
                runs.append(r)
            r["end"] = e["ts"]; r["status"] = e["event"]
            s = lit(e.get("seconds"))
            r["seconds"] = float(s) if isinstance(s, (int, float, str)) and str(s).replace(".", "", 1).isdigit() else None
            r["tokens"] = tok(e); r["msg"] = e.get("msg")
    verdicts = [{"ts": e["ts"], "event": e["event"], "msg": e.get("msg")} for e in evs if e["event"] in ("accept", "reject")]
    tasks.append({
        "id": t["id"], "title": t["title"], "owner": t["owner"], "kind": t["kind"], "cx": t.get("complexity"),
        "status": t["status"], "reason": t.get("reason"), "criteria": t.get("criteria"), "updated": t["updated"],
        "plan": plan["ts"] if plan else None, "dispatches": dispatches, "runs": runs, "verdicts": verdicts,
    })
order = {"running": 0}
tasks.sort(key=lambda x: (order.get(x["status"], 1), -T(x["updated"]).timestamp()))

ev_out = []
for e in events:
    if T(e["ts"]) < window:
        continue
    ev_out.append({"ts": e["ts"], "task": e["task"], "agent": e["agent"], "event": e["event"],
                   "msg": e.get("msg") or "", "tokens": tok(e)})

status = {t["id"]: t["status"] for t in state["tasks"]}
accepted_at = {}
for e in events:
    if e["event"] == "accept":
        accepted_at[e["task"]] = e["ts"]
outputs = []
for e in reversed(events):
    arts = lit(e.get("artifacts"))
    if e["event"] == "done" and isinstance(arts, list) and arts:
        p = str(arts[0])
        outputs.append({"file": os.path.basename(p.replace("\\", "/")), "dir": os.path.dirname(p.replace("\\", "/")),
                        "by": e["agent"], "task": e["task"], "ts": e["ts"],
                        "accepted": accepted_at.get(e["task"]) if accepted_at.get(e["task"], "") >= e["ts"] else None})
    if len(outputs) == 4:
        break

running = [{"id": t["id"], "title": t["title"], "owner": t["owner"], "updated": t["updated"],
            "idleHours": int((now - T(t["updated"])).total_seconds() // 3600)}
           for t in state["tasks"] if t["status"] != "accepted"]

data = {
    "now": state["now"], "totals": state["totals"], "models": state["models"], "edges": state["edges"],
    "agents": state["agents"],
    "tokenTotals": {"in": sum(a["tokens_in"] for a in state["agents"]), "out": sum(a["tokens_out"] for a in state["agents"])},
    "tasks": tasks, "events": ev_out, "outputs": outputs, "running": running,
}
tpl = open("a2a-relay.template.html", encoding="utf-8").read()
js = json.dumps(data, ensure_ascii=False).replace("</", r"<\/")
open("a2a-relay.html", "w", encoding="utf-8").write(tpl.replace("__DATA__", js))
open("_relay-test.html", "w", encoding="utf-8").write('<meta charset="utf-8">\n' + tpl.replace("__DATA__", js))
print(f"tasks={len(tasks)} events={len(ev_out)} outputs={len(outputs)} bytes={len(js)}")
for t in tasks[:6]:
    print(t["id"], t["status"], [(r["agent"], (r["start"] or "")[11:16], (r["end"] or "")[11:16], r["status"]) for r in t["runs"]])
