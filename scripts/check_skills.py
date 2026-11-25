"""检查 skills/*/SKILL.md 的基本合规：front matter、长度、虚假的"已安装"声明、默认款式。
用法：py -3.12 scripts/check_skills.py [skill名...]"""
import pathlib, re, sys
root = pathlib.Path(__file__).resolve().parent.parent / "skills"
names = sys.argv[1:] or sorted(p.name for p in root.iterdir() if (p / "SKILL.md").exists())
NOT_INSTALLED = ["ffmpeg", "ffprobe", "ImageMagick", "magick", "moviepy", "opencv", "python-pptx", "Playwright", "Remotion", "HyperFrames", "Blender", "rembg", "faster-whisper", "librosa"]
CLAIM = re.compile(r"(已安装|已装|本机有|已经安装|is installed|already installed)")
BANNED = ["#F4F1EA", "#D97757", "紫色渐变作为", "glow orb"]
bad = 0
for n in names:
    p = root / n / "SKILL.md"; t = p.read_text(encoding="utf-8"); lines = t.splitlines(); issues = []
    m = re.match(r"^---\n(.*?)\n---\n", t, re.S)
    if not m: issues.append("缺 front matter")
    else:
        fm = m.group(1)
        keys = [l.split(":")[0].strip() for l in fm.splitlines() if re.match(r"^\w[\w-]*:", l)]
        if sorted(keys) != ["description", "name"]: issues.append(f"front matter 键={keys}")
        nm = re.search(r"^name:\s*(.+)$", fm, re.M)
        if not nm or nm.group(1).strip() != n: issues.append(f"name 不等于目录名 {n}")
        d = re.search(r"^description:\s*(.+)$", fm, re.M | re.S)
        if d and len(d.group(1)) > 650: issues.append(f"description 过长 {len(d.group(1))}")
    if not (100 <= len(lines) <= 300): issues.append(f"行数 {len(lines)}")
    if "AESTHETIC.md" not in t: issues.append("没有引用 AESTHETIC.md")
    for i, l in enumerate(lines, 1):
        for tool in NOT_INSTALLED:
            if tool.lower() in l.lower() and CLAIM.search(l) and not re.search(r"(未|没|不|缺|检测|是否|if|not)", l):
                issues.append(f"L{i} 疑似声称已装 {tool}: {l.strip()[:80]}")
        for b in BANNED:
            if b.lower() in l.lower() and not re.search(r"(不要|避免|禁|BANS|回避|默认款式|不用|frontend-design|impeccable)", l):
                issues.append(f"L{i} 出现默认款式 {b}: {l.strip()[:80]}")
    if t.lstrip().startswith("```"): issues.append("被包在代码块里")
    print(f"{n}: {len(lines)} 行", "OK" if not issues else "")
    for x in issues: print("   -", x)
    bad += bool(issues)
sys.exit(1 if bad else 0)
