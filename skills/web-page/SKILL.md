---
name: web-page
description: 用于设计、开发与改版网页、落地页、应用界面、仪表盘、HTML 展示页和 HTML Artifact。在 impeccable 与 frontend-design 之上把 AESTHETIC 落成可执行流程，覆盖页面模式判定、开工简报与反默认自查、OKLCH 对比度实测、中文排版、多视口渲染验收及 Artifact 发布。当用户要求做网页、写落地页、做应用界面或仪表盘、改版现有页面、生成 HTML 展示页或 Artifact（web page, landing page, dashboard, app UI, redesign, HTML artifact）时触发。
---

# web-page

面向网页、落地页、应用界面、仪表盘、HTML 展示页、HTML Artifact 以及存量页面改版的端到端执行规范。本技能位于本机已装 `impeccable` v4.10.0 与 `frontend-design` 之上，将用户美学原则落成可验收的步骤。

动手前先读 `~/.claude/design/AESTHETIC.md`。设计冲突一律按该文档的“优先级”一节裁决：底线最高，其次是用户明确要求，再次是项目既有设计来源，最后才采用本文与美学的默认取向。

## 一、先判定页面模式

模式由当前页面的任务决定，不由整个产品决定。例如开发者工具的营销页仍是 Persuade，消费品牌的帮助文档仍是 Read（impeccable v4.10.0）。下表规定四种模式下大胆与克制的落点。

| 模式 | 典型页面 | 大胆体现在哪里 | 克制体现在哪里 |
|---|---|---|---|
| Persuade | 落地页、活动页、定价页 | 首屏主角、鲜明视觉立场、全页唯一一处编排动效 | 行动收束到单个主动作，不塞假评价和无关订阅框 |
| Operate | 应用界面、仪表盘、后台、工具 | 细节精度，如异常信号、数字对齐、操作状态反馈 | 扫描效率与原生习惯居首，不靠花哨版式抢注意力 |
| Read | 文档、文章、指南、更新日志 | 字号字重阶梯清晰，版面节奏让人愿意读完 | 严守栏宽、行高与留白，去掉多余容器和装饰 |
| Experience | 作品集、画廊、展陈页 | 让作品本身从首屏直接领衔，视觉张力给足 | 导航与控件退到次位，不与展品争夺焦点 |

判定标准：在简报首行写明唯一模式，并说明该模式下哪一处负责出彩、其余区块如何安静。

## 二、开工流程

1. 解析 Impeccable 启动器并读取项目设计来源。
   保持当前工作目录（cwd）在用户项目根目录，先从已装 `impeccable` 技能目录解析 Windows 启动器，再加载 `PRODUCT.md`、`DESIGN.md` 与对应界面简报（`impeccable` v4.10.0 `SKILL.md` Setup）。本机启动器位于 `~/.claude/skills/impeccable/scripts/impeccable.cmd`，仅在未找到时回退项目内 `.claude/skills/impeccable/scripts/impeccable.cmd`（类 Unix/sh 环境去掉 `.cmd` 后缀）。针对具体页面或路由操作时必须传入 `--target <页面路径或路由>`，后续 `font-fetch` 与 `shot` 统一复用同一 `$IMPECCABLE` 变量：

```powershell
$IMPECCABLE = @(
  "$HOME\.claude\skills\impeccable\scripts\impeccable.cmd",
  ".claude\skills\impeccable\scripts\impeccable.cmd"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
& $IMPECCABLE context --target <页面路径或路由>
```

   项目级任务无指定单页时可省略 `--target`。若 `$IMPECCABLE` 不存在或首次执行失败，不重试，先说明情况再直接读取现有 `PRODUCT.md` 和 `DESIGN.md`，不停工。同时检查代码库已有的 tokens、主题变量、CSS 入口与组件库，优先复用并在原来源上演进（AESTHETIC 优先级第 3 条）。用户提供 Figma 链接且环境装有 Figma Context MCP 时，直接读取结构化元数据，不靠截图猜参数（repo-digest）。

2. 清点改版前功能（改版任务必做）。
   先区分细修与改版：细修保持既有身份、文案和行为；改版保留产品真相与全部功能，只替换视觉世界（impeccable v4.10.0）。动代码前，把旧页面所有链接、表单字段、事件处理、标题和关键交互逐条列出存档，改完后从正常入口全量复测，少一项即未完成（Hallmark、AESTHETIC 收尾第 1 条）。

3. 写出题材物件与一句话方向。
   从题材本身抽出 3 个独有物件或词汇，不编造数据、评价或客户标（AESTHETIC 原则 1）。随后用一句话定下全页方向（AESTHETIC 原则 2），后续视觉决定必须能指回这句话。缺可省佐证时直接删块，缺核心事实时集中问一次用户。

4. 拟定紧凑 token 方案。
   写代码前先用下面模板定稿，再自检，避免边写边拼凑（本机已装 `frontend-design/SKILL.md`）。

```text
模式：Persuade | Operate | Read | Experience
方向：<一句话方向，以及落在页面哪三个位置>
颜色（4-6 个命名值）：bg / surface / text / muted / accent / semantic
字体角色：标题字体（作用）+ 正文字体（作用）+ 等宽字体（仅代码或数据）
版式与对齐：<一句话版式结构、对齐方式，可附 4-6 行 ASCII 线框>
唯一动效时刻：<非操作触发的编排动效只写一处，或写“无”>
```

5. 自查是否落入默认款式。
   拿着上面的方案，逐条对照以下高频默认款式。只要轴是空的且撞上条目，就必须重写并记下改了什么、为什么改；若用户简报明确要求保留，按 AESTHETIC 优先级第 2 条照做并记录理由。以下细则除 `AESTHETIC.md` 概括的方向外，分别对应本机已装上游文件（仓库 `ref/` 尚未镜像的细则以本机上游版本为准，后续可在 `ref/` 补齐摘录）：
   - 来自本机已装 `frontend-design/SKILL.md`（Design principles 与 Process 节 L39–48）：暖奶油底（近 `#F4F1EA`）配高对比衬线标题和陶土色强调（近 `#D97757`）；近黑底配单一荧光酸绿或朱红强调；无圆角细线框的密集报刊多栏；SaaS 卡片套件（全页切等大圆角卡片、所有层级同一圆角、`rgba(0,0,0,.1)` 统一灰影、装饰性渐变底）；跨题材反复出现的模板件（全大写加宽眉标、中点拼接元信息 `'A · B · C'`、破折号拼接标签 `'WORD — fragment'`、偏色近黑 `#0B0B0B`/`#111` 替代黑字、等宽字体扮小数据标签、链接按钮一律后缀 `'→'`）；标题内单字异色或斜体、全大写标签、每节同款淡入上滑和卡片统悬停。
   - 来自本机已装 `impeccable` v4.10.0（`~/.claude/skills/impeccable/reference/craft-floor.md`）：标题上方眉标或 kicker 在 `craft-floor.md` 中属于硬禁令，任何简报都不恢复；本技能依据 `AESTHETIC.md` 优先级第 2 条与原则 4 裁决，仅当用户明确点名要求保留时破例照做并写明理由，其余一律删除。同文列出的默认款式还包括：等大“图标 + 标题 + 文本”卡片墙与卡片嵌套卡片；“大数字 + 小标签”指标英雄区；无真实顺序信息的 `01 / 02 / 03` 编号；不需要打断流程却硬塞弹窗；渐变文字；无功能目的的毛玻璃与背景模糊；圆角盒子单侧彩色竖条；非新粗野主义却用零模糊硬投影（`box-shadow: 4px 4px 0`）；充当占位装饰的迷你折线图和进度环；把等宽字体当技术感戏服；拿系统黑体或 Impact 硬撑独立展示标题；用 emoji 或 Unicode 字符替代图标库；用圆形或多边形几何遮罩冒充真实透明抠图；按行业刻板印象而非使用光线挑浅深色。

6. 落代码并先冷审首屏。
   首次修改 UI 前，从已装 `impeccable` 技能目录加载 `~/.claude/skills/impeccable/reference/craft-floor.md`。先只完成首屏并截图冷看一遍，确认方向成立再做其余区块（AESTHETIC 收尾第 4 条、Hallmark）。同时把浏览器默认表面纳入调色板，包括文本选中色、输入框光标、焦点环、滚动条与下划线偏移（`impeccable` v4.10.0 `craft-floor.md`）。写样式时控制 CSS 选择器权重，防止容器类与元素类互相抵消外边距或内边距（本机已装 `frontend-design/SKILL.md` L55）。单页 HTML 在首段 CSS 注释里记录方向与关键决定，组件化项目把决定写回 `DESIGN.md`（AESTHETIC 原则 8）。所有编排动效与 JS、WebGL 循环都接入 `prefers-reduced-motion`（AESTHETIC 原则 6）。

## 三、颜色与对比度实测

做法按四步推进：先由使用场景和环境光定浅色或深色基调；再用 OKLCH 按目标对比度推演背景与文字色阶，而非肉眼挑色（AESTHETIC 原则 3、Leonardo）；一个操作强调色只配给可点击元素，中性色微带主色色相，有色底上的次要文字取该底色或前景色相，不用死灰（impeccable v4.10.0）；图表分类色与成功、警告、错误语义色各自独立保留，状态同时配文字或图形（AESTHETIC 原则 3、4）。

对比度底线按 WCAG 2.2 执行（AESTHETIC 原则 3）：普通正文与占位符 ≥ 4.5:1；大字（约 24px 常规或 18.66px 粗体，中文按等效字号）≥ 3:1；必要图形、表单与按钮边界、焦点环及状态标识 ≥ 3:1。

判定标准必须分四类逐项验收，不能单凭自动脚本输出空表就判全页通过：

1. 自动脚本核查正文、占位符、控件边界与非装饰内联 SVG。
   在渲染后的浏览器控制台或内置浏览器执行下面脚本。脚本先沿祖先链自底向上按 alpha 与 `opacity` 合成实际背景与前景，再用未舍入的原始比值直接与门槛比较（仅在输出表中保留 3 位小数）。默认页面画布回退白底 `[255, 255, 255]`，若深色页仅靠浏览器 `color-scheme: dark` 未显式设置根背景色，需以截图取样复核。脚本同时输出 `fails` 与 `manual` 两张表，`fails` 必须为空。

```js
(() => {
  const c = document.createElement('canvas').getContext('2d', { willReadFrequently: true });
  const toRgba = (v) => {
    c.clearRect(0, 0, 1, 1);
    c.fillStyle = 'rgba(0,0,0,0)';
    c.fillStyle = v;
    c.fillRect(0, 0, 1, 1);
    const [r, g, b, a] = c.getImageData(0, 0, 1, 1).data;
    return [r, g, b, a / 255];
  };
  const comp = ([tr, tg, tb, ta], [br, bg, bb, ba]) => {
    const a = ta + ba * (1 - ta);
    if (!a) return [0, 0, 0, 0];
    return [
      (tr * ta + br * ba * (1 - ta)) / a,
      (tg * ta + bg * ba * (1 - ta)) / a,
      (tb * ta + bb * ba * (1 - ta)) / a,
      a,
    ];
  };
  const resolve = (el, fg = [0, 0, 0, 0]) => {
    let px = fg, hasBgImg = false, hidden = false;
    for (let n = el; n; n = n.parentElement) {
      const ns = getComputedStyle(n);
      const op = parseFloat(ns.opacity);
      if (ns.display === 'none' || op === 0) hidden = true;
      if (ns.backgroundImage !== 'none') hasBgImg = true;
      px = comp(px, toRgba(ns.backgroundColor));
      px = [px[0], px[1], px[2], px[3] * (Number.isNaN(op) ? 1 : op)];
    }
    return { rgb: comp(px, [255, 255, 255, 1]).slice(0, 3), hasBgImg, hidden };
  };
  const lum = ([r, g, b]) =>
    [r, g, b].map((x) => {
      const s = x / 255;
      return s <= 0.04045 ? s / 12.92 : ((s + 0.055) / 1.055) ** 2.4;
    }).reduce((a, v, i) => a + v * [0.2126, 0.7152, 0.0722][i], 0);
  const ratio = (a, b) => {
    const [l1, l2] = [lum(a), lum(b)].sort((x, y) => y - x);
    return (l1 + 0.05) / (l2 + 0.05);
  };
  const fails = [], manual = [];
  const check = (el, type, c4, bgRgb, min) => {
    const val = ratio(resolve(el, c4).rgb, bgRgb);
    if (val < min) fails.push({ el, type, ratio: +val.toFixed(3), min });
  };
  document.querySelectorAll('body *').forEach((el) => {
    const s = getComputedStyle(el);
    const rect = el.getBoundingClientRect();
    const bgRes = resolve(el);
    if (bgRes.hidden || s.visibility === 'hidden' || (!rect.width && !rect.height)) return;
    const sz = parseFloat(s.fontSize), bold = parseInt(s.fontWeight, 10) >= 700;
    const textMin = sz >= 24 || (bold && sz >= 18.66) ? 3 : 4.5;
    const isField = el.matches('textarea,select')
      || (el.tagName === 'INPUT' && !/^(hidden|checkbox|radio|range|file|color|submit|button|reset|image)$/.test(el.type));
    const hasText = [...el.childNodes].some((n) => n.nodeType === 3 && n.textContent.trim())
      || (isField && !!el.value);
    if (hasText) {
      check(el, 'text', toRgba(s.color), bgRes.rgb, textMin);
      if (bgRes.hasBgImg) manual.push({ el, reason: 'bg-image-or-gradient' });
    }
    if (el.matches('input,textarea') && el.placeholder) {
      const ps = getComputedStyle(el, '::placeholder');
      const pc = toRgba(ps.color), pop = parseFloat(ps.opacity);
      pc[3] *= Number.isNaN(pop) ? 1 : pop;
      check(el, 'placeholder', pc, bgRes.rgb, textMin);
    }
    if (el.matches('button,select,textarea,[role="button"],input:not([type="hidden"])')) {
      const pBg = el.parentElement ? resolve(el.parentElement).rgb : [255, 255, 255];
      const sides = ['Top', 'Right', 'Bottom', 'Left'].filter((d) => parseFloat(s[`border${d}Width`]) > 0);
      sides.forEach((d) => check(el, `border-${d.toLowerCase()}`, toRgba(s[`border${d}Color`]), pBg, 3));
      if (!sides.length && isField) {
        if (s.boxShadow !== 'none') manual.push({ el, reason: 'box-shadow-boundary' });
        else {
          const val = ratio(bgRes.rgb, pBg);
          if (val < 3) fails.push({ el, type: 'control-fill', ratio: +val.toFixed(3), min: 3 });
        }
      }
    }
    if (el.matches('svg path,svg circle,svg rect,svg line,svg polyline,svg polygon') && !el.closest('[aria-hidden="true"]')) {
      ['fill', 'stroke'].forEach((p) => {
        if (p === 'stroke' && parseFloat(s.strokeWidth) <= 0) return;
        const v = s[p];
        if (!v || v === 'none' || v.startsWith('url(')) return;
        const c4 = toRgba(v), po = parseFloat(s[`${p}Opacity`]);
        c4[3] *= Number.isNaN(po) ? 1 : po;
        if (c4[3] > 0) check(el, `svg-${p}`, c4, bgRes.rgb, 3);
      });
    }
  });
  console.table(fails);
  if (manual.length) console.table(manual);
})();
```

2. 占位符专项复核。
   上述脚本已检查 `input, textarea` 的 `::placeholder` 实渲染对比度。若页面使用自定义浮层占位符或支持深色主题，需在浅深主题下分别确认 `fails` 中无 `placeholder` 失败项。

3. 焦点指示器专项验收。
   脚本调用 `.focus()` 未必触发 `:focus-visible`，不能用静态脚本替代焦态检查。必须用键盘 Tab 实际遍历所有可聚焦控件，通过 DevTools 或焦态截图取样，确认焦点环（`outline` 或 `box-shadow`）相对相邻背景 ≥ 3:1，且不被父容器 `overflow: hidden` 裁切。

4. 必要图形与复杂背景像素复核。
   对 `manual` 表列出的背景图或渐变上文字、`box-shadow` 边界控件，以及图表数据系列、状态图形、非内联 `img` 和 `canvas`，用截图像素取样核实达到对应门槛（必要图形与边界 ≥ 3:1，正文 ≥ 4.5:1）。

## 四、中文排版默认值

以下规则直接落实 AESTHETIC 原则 4，除非用户或品牌规范另有要求。

- 正文行高设 1.7–1.8；宽屏中文栏宽上限控制在 35–40 个汉字（例如 `max-width: 38em`），英文上限 65–75ch。这是上限而非定宽，窄屏和 200% 放大时允许正常回流，不靠压小字号凑行宽。
- 有性格的展示标题选用思源宋体、霞鹜文楷等字体，正文配思源黑体，避免用系统默认黑体硬撑标题；需自托管 Google 字体时，在项目目录复用第二节解析出的启动器运行 `& $IMPECCABLE font-fetch <Family>`（`impeccable` v4.10.0 `craft-floor.md`）。
- 中文不设负字距；浏览器支持时用 `text-spacing-trim` 收紧连续全角标点。
- 数值表格与仪表盘先确认字体包含 `tnum` 特性再启用 `font-variant-numeric: tabular-nums`，数值列统一右对齐且小数精度一致。
- 层级交给字号、字重与留白，标题上方留白大于下方（`impeccable` v4.10.0 `craft-floor.md`）；验收时必须用真实长中文、长英文单词、URL 和长编号测试断行与溢出。

## 五、渲染与交互验收流程

所有修改合并后再做一次完整批检，修完问题再复拍，避免每改一行就截一次图（impeccable v4.10.0）。

1. 多视口整页截图。
   保持工作目录在用户项目根目录，复用第二节解析出的启动器运行 `& $IMPECCABLE shot <页面路径或URL> --viewport 1280x900,375x812 --full`。在同一次看图里检查首屏构图、层级、留白、断行与图标一致性，并按项目断点补测 768px、320px 窄屏与 200% 缩放（AESTHETIC 收尾第 3 条）。
2. 内置浏览器切换视口与深色主题。
   在内置浏览器打开页面，使用 `resize_window` 切换桌面与移动端尺寸，页面支持深色模式时切换深浅主题分别核查，并在两种主题下各完成一次第三节的四类对比度验收。
3. 真实交互与键盘走查。
   从正常入口逐一点击导航、筛选、切换器、表单提交以及错误恢复路径，用 Tab 和 Enter 走查焦点顺序并完成第三节的焦点环对比度验收。改版页面必须逐项勾对开工第 2 步的功能清单；出现无实际提交的假表单或空按钮即判不通过（AESTHETIC 原则 7、收尾第 1 条）。
4. 派生数据核对原始记录。
   凡由日志、表格或接口计算得到的数字、阶段时长、配对关系和汇总值，抽查若干条回到原始记录逐项比对，重点查多人、多来源汇总处（AESTHETIC 收尾第 2 条）。
5. 独立眼光复核。
   有条件时把截图与代码交给未参与制作的审阅者，例如通过 A2A 协作中枢调用 ChatGPT `review` 或 `impeccable-finish-reviewer`；无可用审阅器时自己完整重核，并在交付说明中标注“未经独立审阅”（AESTHETIC 收尾第 5 条）。

## 六、Artifact 发布要点

交付独立 HTML 展示页或 Claude 桌面端 Artifact 时遵守以下四条。

- 完整页面放进独立 `.html` 文件，结构、样式与脚本自包含，首段 CSS 注释写清方向、模式与关键决定（AESTHETIC 原则 8）。
- 颜色、边框与表面全部走 CSS 自定义属性 token；同时支持浅色与深色时，把两套语义 token 成对定义在 `:root` 与 `[data-theme="dark"]`（或 `prefers-color-scheme: dark`）中，不写散落硬编码色值。
- 任意目标视口（320px、375px、768px、1280px）均不出现横向滚动条，判定标准为控制台执行 `document.documentElement.scrollWidth <= window.innerWidth` 返回 `true`。
- 默认私有发布，不把内部数据、私有路径或未脱敏记录设为公开链接；需要对外分享时先征得用户确认。

## 七、正反案例：`examples/a2a-relay/`

仓库中的 `examples/a2a-relay/`（协作台总览改版）是一次典型复盘。做对的地方在于版式取舍：全页只押“五站接力”这一条骨架，贴合 Operate 模式的克制取向和 AESTHETIC 原则 2，去掉了杂乱卡片墙，状态推进一眼可读。

错在派生数据映射：第一版界面渲染整齐，但逻辑层把两个执行者的并行运行拼成了一条串联接力。这类错误光看多视口截图根本查不出来，直到交给未参与制作的 ChatGPT 复核才被指出。v2 改为按执行者配对呈现后，画面既保留清晰节奏，又与原始运行记录一致。这个案例直接证明：截图通过不等于正确，派生数据必须回查原始记录，并尽量引入独立审阅。

## 八、工具与环境检测

本机已具备 Node 24、npx、`py -3.12`（PIL、numpy、matplotlib），以及 `impeccable`（v4.10.0，Windows 启动器位于 `~/.claude/skills/impeccable/scripts/impeccable.cmd`）、`frontend-design`、`theme-factory`、`web-artifacts-builder`、`webapp-testing`、`brand-guidelines`、`gongwen-skill`、Claude 桌面端 Artifact 和 A2A 协作中枢 `D:\闭环调控Agent\agent_hub\hub.py`。需要原创配图时可调用 `py -3.12 hub.py image --task <ID> --prompt "..." --out <目录>`（由 ChatGPT 生成，约 4 分钟一张）；图标无既定品牌体系时默认选 Lucide（AESTHETIC 原则 7）。

本机尚未安装 Playwright、rembg、DESIGN.md CLI 与 Figma Context MCP。流程中若需调用这些工具，必须先做无下载本地探测再处理，不能假设已装。探测 Playwright 时不要运行 `npx playwright --version`，以免在征得同意前触发 npm 自动下载，且版本号无法证明 Chromium 二进制可用；改为本地模块解析并试启动 Chromium：

```powershell
node -e "const pw = require(require.resolve('playwright', { paths: [process.cwd()] })); pw.chromium.launch().then(b => b.close()).then(() => console.log('playwright chromium ready')).catch(e => { console.error(e.message); process.exit(1); })"
py -3.12 -c "import rembg; print(rembg.__version__)"
```

判定标准：Playwright 探测命令退出码为 0 且打印 `playwright chromium ready` 才算就绪；`rembg` 探测打印版本号且退出码为 0 才算就绪。检测缺失时，把具体安装命令（例如 `npm install -D playwright && npx playwright install chromium` 或 `py -3.12 -m pip install rembg`）和用途告知用户，征得同意后再安装。若暂不安装，也不停工：截图改走 `$IMPECCABLE shot` 与内置浏览器，并在交付说明里注明跳过的环节（AESTHETIC 优先级）。

## 九、交付前检查清单

- 模式已写明，页面只有一句话方向，且能指出它落地的三个具体位置。
- 方案已对照本机已装 `frontend-design` 与 `impeccable` 清单自查；默认不含标题上方眉标，若因用户明确要求保留眉标或存在其他破例，均已写明理由。
- 对比度完成四类分项验收：自动脚本 `fails` 为空（已合成透明前景与背景并用未舍入比值判定，覆盖正文、占位符、控件四边边界与非装饰内联 SVG），键盘实测焦点环与 `manual` 项中的背景图文字、必要图形均达对应门槛，状态不只靠颜色区分。
- 中文行高 1.7–1.8、栏宽上限合理，真实长文案、URL 和长编号在 375px 与 1280px 下无溢出、无横向滚动。
- 键盘焦点可见、`prefers-reduced-motion` 覆盖 CSS 与 JS/WebGL、无假按钮或假表单。
- 改版页面逐项核对完开工功能清单，且抽查的派生数据与原始记录一致。
- 已完成多视口截图、内置浏览器深浅色核查（如支持深色）及真实点击；已做独立审阅或明示“未经独立审阅”。
- 交付说明写清了方向、破例默认及理由、实测视口与未验证项（AESTHETIC 收尾第 6 条）。

## 十、常见问题与修法

- 改版好看但少了原有筛选或提交逻辑：回到开工第 2 步清点清单，把每个旧交互补齐后再做点击复测，不能以“新设计更简洁”为由删功能。
- 深色模式下次要文字或边框看不清：把死灰替换成带背景色相的 OKLCH 色值，补足边界对比度到 3:1 以上，再跑一次四类对比度验收。
- 仪表盘刷新时数字列左右抖动：确认字体支持 `tnum` 后加 `font-variant-numeric: tabular-nums`，固定小数位并右对齐。
- 截图无瑕疵但统计值或时间线失真：按 `examples/a2a-relay/` 的教训，抽 3–5 条代表记录对照原始日志或接口载荷，查清聚合与配对键。

## 十一、与其他 skill 的分工

- `impeccable`：提供项目上下文加载、24 个定向精修命令（如 `distill`、`quieter`、`harden`）、`craft-floor.md` 底线与 `shot`、`font-fetch` 工具；本技能在它之上补充美学裁决、中文排版和数据核验。
- `frontend-design`：需要探索强差异化视觉概念或打磨界面文案语气时配合参考。
- `web-artifacts-builder`：单页静态或轻量交互 HTML 直接按本技能输出；涉及多组件状态管理和复杂前端工程的 Artifact 再调用它搭脚手架。
- `webapp-testing`：需要编写可重复运行的端到端脚本时转交它（调用前先按第八节做无下载 Playwright 探测）。
- `gongwen-skill`：正式公文与评审稿不适用本技能，直接交由 `gongwen-skill` 或用户模板（AESTHETIC 场景默认值）。
