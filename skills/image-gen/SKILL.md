---
name: image-gen
description: 图片生成与视觉素材工作流，覆盖插画、海报、配图、图标、示意图与生成艺术的途径选择、数值化提示词、尺寸规范、抠图合成、中文文字叠加、组图一致性及验收清单。当用户需要画图、生成图片、做海报、配图、插画、流程图、示意图、抠图或生成艺术（image generation, illustration, poster, diagram, icon, background removal, generative art）时触发。
---

# image-gen：图片生成与素材工作流

需要一张或一组图片时，先选对生产途径，再写数值化提示词、做后期合成与看图验收。

## 先读什么

动手前先读 `~/.claude/design/AESTHETIC.md`，冲突时按它的“优先级”一节裁决，底线和用户明确要求高于一切默认偏好。如果目标项目已有 `DESIGN.md`、品牌规范或图标库，直接沿用原来源，不另建平行色板（AESTHETIC 优先级 3）。涉及 A2A 派图或跨厂商复核时，同步核对本地中枢 `D:\闭环调控Agent\agent_hub\hub.py` 的通道状态。

## 途径选择

不是所有画面都该交给生成模型。先按图像性质分流，把每种需求交给最可靠的工具。

| 图像类型 | 首选途径 | 做法与验收方式 |
|---|---|---|
| 概念插画、封面配图、写实或材质主视觉 | A2A 下交给 ChatGPT | 运行 `py -3.12 hub.py image --task <ID> --prompt "..." --out <目录> [--n 2]`，约 4 分钟一张（A2A 本地实测约 230 秒一张），由 Opus 看图验收 |
| 静态海报、画册单页、艺术作品 | `canvas-design`（已装） | 先写设计哲学 `.md`，再绘制高工艺 `.png` 或 `.pdf`，文字精简并在首版后做第二轮精修 |
| 生成艺术、流场、粒子、数学图案 | `algorithmic-art`（已装） | 先写算法哲学 `.md`，基于模板输出内嵌 p5.js、带随机种子与参数控件的单文件 HTML，画布默认 1200×1200 |
| 示意图、流程图、架构图 | 代码（SVG / Mermaid）或 Excalidraw | 定稿结构用 SVG 或 Mermaid 精确绘制；未定稿方案讨论用手绘风格（Excalidraw / Rough.js）并标注“草案”（AESTHETIC 原则 5） |
| 数据图、科研统计图 | `dataviz` 或 Python `matplotlib` | 本机未装 `dataviz` 时用 `py -3.12` 调用 `matplotlib` 和 `numpy`；严禁用生成模型画数据图（AESTHETIC 场景默认值） |
| 图标与图标集 | Lucide 等矢量图标库 | 无既有图标体系时默认用 Lucide，保持线宽与风格统一；不用 emoji 当图标，不用生成模型画图标集（AESTHETIC 原则 7） |
| 真实人物或实景素材 | 用户实拍或开放图源 | 优先用用户提供的真实素材，或选用允许 AI 选用且可署名的 Wikimedia Commons 图源（repo-digest Hallmark） |

同一张图里如果同时包含实测数据与待定方案，数据部分必须精确画法，方案部分才用手绘（AESTHETIC 原则 5）。

## 工作流

1. 明确用途与方向。确认图像用在什么介质、需要什么比例和色板，写出一句话方向，并列出题材独有的 3 个具体物件（AESTHETIC 原则 1、2）。
2. 按上表选定途径。需要生成模型时检查 A2A 通道；能用代码、图表库或图标库解决的直接走代码，不绕路生成位图。
3. 起草提示词或设计哲学。走 `hub.py image` 时按九要素写英文或中英混合提示词，严格留出文字负空间且禁放中文字；走 `canvas-design` 或 `algorithmic-art` 时先输出哲学文档。
4. 执行生成并记录过程。A2A 下先用 `py -3.12 hub.py task new` 建任务单取得 `<ID>`，再在 `D:\闭环调控Agent\agent_hub` 调用 `py -3.12 hub.py image --task <ID> --prompt "..." --out <目录>`，预计耗时超过几分钟时放后台运行。
5. 后期处理与叠加文字。用本机 Python PIL 做裁切与缩放，需要去背景时在征得同意并完成小图推理验收后用 `rembg` 保留真实 alpha；中文标题与图注一律用 HTML/CSS、Canvas 或 PIL 叠加。
6. 证据验收与收尾。把成品渲染到实际使用尺寸和浅深色背景（如适用）里查看（AESTHETIC 收尾第 3 条），逐条核对验收清单。A2A 任务通过后运行 `py -3.12 hub.py log --task <ID> --agent opus --event accept --msg "结论" --check "核验项"` 记账闭环；未通过则附上具体缺陷说明运行 `py -3.12 hub.py log --task <ID> --agent opus --event reject --msg "缺陷说明"` 退回返工，同一执行者最多返工一轮。

## 图片提示词结构

写提示词遵循“数字代替形容词”（动效课程笔记）。用焦距毫米数、色温开尔文值、构图占比和十六进制色值代替“高级、好看、大气、柔和”一类空词。

| 要素 | 填写要求 | 判定标准 |
|---|---|---|
| 主体 | 写清核心物件、数量、空间关系，优先题材独有物件 | 去掉风格词后仍能看懂画的是什么 |
| 构图与镜头 | 写清视角、焦距、景别、主体占比及留白方位占比 | 明确写出如“35mm 镜头、主体占右下 55%、左上 35% 干净留白” |
| 光线色温 | 写清主光方向、色温（如 5200K）与明暗反差 | 不出现“氛围感打光”等模糊词 |
| 材质 | 写清表面纹理与触感，如哑光棉纸、拉丝铝、磨砂玻璃 | 材质和题材相符，无塑料油光感 |
| 色板 hex | 给出 3 到 5 个具体十六进制色值并标明主次占比 | 背景、主色、强调色各自对应明确 hex |
| 风格参照 | 指向具体媒介或流派，如科学插图版画、瑞士网格摄影 | 不照抄在世艺术家个人签名风格 |
| 排除项 BANS | 明确列出禁止出现的元素 | 必含“无任何文字与水印”，且避开奶油陶土、紫粉渐变、发光球 |
| 尺寸比例 | 写明纵横比与朝向，如 3:4 竖版或 16:9 横版 | 与目标介质一致 |
| 用途 | 写明最终摆放位置，如论文封面背景或答辩首页配图 | 画面复杂度与留白区服从该用途 |

默认排除项直接写进每条提示词：no text, no letters, no Chinese characters, no watermarks, no warm cream background with terracotta accent, no purple-pink gradient, no glowing floating spheres, no glossy 3D plastic look（AESTHETIC 原则 3、7）。

### 示例一：EEG 论文封面配图

```text
Subject: Semi-transparent geometric head contour with a precision 64-channel EEG electrode mesh grid and fine multi-channel time-series waveforms emerging from the temporal region, clean scientific editorial illustration.
Composition & Lens: Front three-quarter angle, 85mm flat-field perspective, subject occupies lower-right 60% of the frame, clean quiet negative space on top 30% for journal title overlay.
Lighting & Temperature: Even diffused studio key light from upper-left at 45 degrees, neutral 5500K daylight balance, subtle micro-shadows on electrode nodes.
Material: Matte archival cotton paper grain paired with crisp 0.5pt technical ink lines and brushed anodized slate-blue metal contacts.
Palette (hex): Background #F4F6F8 (65%), primary ink #162436 (20%), grid lines #5C728A (10%), single signal accent #0F766E (5%).
Style Reference: Editorial scientific monograph diagram, restrained Swiss precision.
BANS: No text, no numbers, no axis labels, no watermarks, no warm cream and terracotta palette, no purple-pink gradient, no glowing brain orbs, no neon rays.
Aspect Ratio & Use: 3:4 vertical, academic journal cover visual with top title safe zone.
```

### 示例二：建模竞赛海报主视觉

```text
Subject: An architectural topographic elevation model built from stacked matte paper contour layers, intersected by three thin copper-wire optimization trajectories converging toward a single saddle point.
Composition & Lens: Isometric overhead 45-degree view, 50mm lens, subject anchored in center-right 55% of canvas, unobstructed dark-slate breathing area on the left 40% for Chinese poster typography.
Lighting & Temperature: Directional raking side light from 30 degrees right at 4800K, casting sharp stepped shadows across contour layers to reveal elevation hierarchy.
Material: Uncoated heavy cardstock texture, raw matte graphite base, fine satin brass wire trajectories.
Palette (hex): Background #182026 (55%), paper strata #D8DEE4 and #9AA7B4 (30%), shadow depth #0E1419 (10%), trajectory accent #D97706 (5%).
Style Reference: Museum architectural model photography, tactile and analytical.
BANS: No text, no formulas, no letters, no watermarks, no warm cream terracotta theme, no violet-magenta gradient, no glowing spheres, no sci-fi HUD overlays.
Aspect Ratio & Use: 2:3 vertical, mathematical modeling competition poster hero visual.
```

## 尺寸与用途对照

下表给出常用参考像素与比例。具体平台规则、期刊栏宽和印刷出血以目标投稿或发布指南为准，缺失参数在简报里记为待补。`hub.py image` 的默认输出分辨率待实测补录，比例不一致时用 PIL 等比裁切缩放，严禁拉伸变形。

| 用途场景 | 常用纵横比 | 参考像素尺寸 | 备注 |
|---|---|---|---|
| 社媒方图 / 卡片配图 | 1:1 | 1080×1080 | 生成艺术 p5.js 默认画布为 1200×1200 |
| 社媒竖图 / 封面图 | 4:5 或 16:9 | 1080×1350 或 1200×675 | 具体平台最新裁切线以官方说明为准（待补） |
| 幻灯片配图（宽屏） | 16:9 | 1920×1080 | 半屏配图按实际版心比例如 4:3 或 1:1 裁切 |
| 印刷海报（A4 / A3） | 约 1:1.414 | 2480×3508 / 3508×4961（300 DPI） | 展板或特殊开本按印厂尺寸重算（待补）；出血位另计 |
| 论文插图 | 按版面单栏或双栏 | 宽度约 1000–2400 px（300 DPI 对应栏宽） | 矢量图优先导 PDF/SVG；具体期刊栏宽与 DPI 规范待补 |

## 一组图的一致性

做系列配图、多页海报或整套章节插画时，单张好看不够，整组必须像出自同一双手。

1. 固定色板。全组共用同一份 4 到 6 个命名 hex 色值，锁定背景明度和主强调色占比；验收时抽样吸色，色偏超出肉眼可辨一致范围即判不通过。
2. 固定风格描述段。把构图视角、焦距、色温、材质、风格参照和 BANS 写成不可改动的模板段，每张图只替换主体和局部构图；验收时对照提示词记录，风格段须逐字一致。
3. 复用同一锚点。A2A 批量出图时在提示词里保持同一参考描述或基准图方向，单次加 `--n 2` 挑出最稳的一张当后续参照；`canvas-design` 共用同一份设计哲学 `.md`；`algorithmic-art` 固定配色与核心参数，只切换 seed 生成系列变体。

## 抠图、合成与中文文字处理

### 抠图与真实 alpha

抠图使用 `rembg`，提取真实 alpha 通道，禁止用 CSS 圆角或几何遮罩冒充抠图（impeccable / AESTHETIC 工具箱）。本机尚未安装 `rembg`，使用前先按“工具与环境检测”一节验证 `rembg` 与 ONNX 推理后端可导入且 CLI 可执行，不能只跑 `pip show`。缺失时告知用户与硬件匹配的安装命令并征得同意后再装：CPU 路径使用 `rembg[cpu,cli]`，有兼容 GPU 时按 [rembg 安装文档](https://github.com/danielgatis/rembg#installation) 选用对应的推理后端与 CLI。获准安装后先用小图跑通一次推理验收，确认能正常产出 RGBA 图像再处理正式素材。

- 硬边缘素材（产品、Logo、界面截图）直接用默认模式。
- 强彩色背景在发丝或细边缘残留色晕时，优先加 `-dc` 开启颜色去污，注意 `-dc` 不可与 `-ppm` 二值化遮罩混用（repo-digest `danielgatis/rembg`）。
- 选用 `bria-rmbg` 或 `birefnet-*` 等新模型时先试 `-dc`，只有遮罩轮廓本身切坏边缘再改用 `-a`（内置去污）或 `-vm`（repo-digest `danielgatis/rembg`）。
- 商用项目使用前必须核对模型权重协议，例如默认 `bria-rmbg` 商用需付费授权（repo-digest `danielgatis/rembg`）。

合成、裁切、缩放与多图拼版直接用本机已装的 Python PIL（`py -3.12`）。

### 中文文字处理

生成模型产出的文字一律不可信，中文更易出现缺笔与乱码。

- 做法：提示词里明令禁止任何中英文字符，同时按用途预留干净低对比负空间；中文标题、副标题、标注和图注在出图后用 HTML/CSS、Canvas/SVG 或 Python PIL 叠加。
- 排版与对比度：优先用思源宋体或霞鹜文楷配思源黑体，不在标题上方堆小眉标（AESTHETIC 原则 4）。叠加后的文字必须用实际渲染像素核算对比度，正文不低于 4.5:1，大字（约 24px 常规或 18.66px 粗体）及必要图形不低于 3:1（AESTHETIC 原则 3）。
- 判定标准：生成底图中零文字残影，后期叠加文字无乱码、无截断、无压住主体关键区域，实测对比度过线。

## 工具与环境检测

基于 2026-11-24 本机实测，已装工具包括 Node 24、npx、Python 3.12（`py -3.12`，仅装 PIL、numpy、matplotlib）、Claude Code 技能 `canvas-design` / `algorithmic-art` / `impeccable` / `frontend-design`，以及 A2A 中枢 `D:\闭环调控Agent\agent_hub\hub.py`。未装工具包括 `rembg`、ImageMagick、`dataviz`、Excalidraw、Rough.js、Lucide 本地包等。

执行相关步骤前先跑只读检测：

```powershell
# 检查 Python 与 PIL / matplotlib（注意系统 python 是 3.6，一律用 py -3.12）
py -3.12 -c "import PIL, numpy, matplotlib; print('OK')"

# 检查 A2A 通道（ChatGPT 画图与复核）
cd D:\闭环调控Agent\agent_hub; py -3.12 hub.py ping

# 检测 rembg 与 ONNX 推理后端是否可导入、CLI 是否可执行（不要只看 pip show）
py -3.12 -c "import rembg, onnxruntime; print('IMPORT_OK')"
rembg --help

# 检测 ImageMagick（可选，未装时征得同意后再装，或改用 PIL）
magick -version
```

若 `rembg` 导入或 CLI 检测未通过，先向用户说明需安装与硬件匹配的推理后端和 CLI 并征得同意，再执行安装与小图推理验收（CPU 路径默认 `rembg[cpu,cli]`；有兼容 GPU 时按官方文档改选对应后端与 CLI）：

```powershell
# 征得用户同意后安装（CPU 路径）
py -3.12 -m pip install "rembg[cpu,cli]"

# 再次验证导入与 CLI
py -3.12 -c "import rembg, onnxruntime; print('IMPORT_OK')"
rembg --help

# 小图推理验收：生成 128x128 样例图跑一次抠图，确认推理走通并产出 RGBA，随后清理临时文件
py -3.12 -c "from PIL import Image, ImageDraw; im = Image.new('RGB', (128, 128), (240, 240, 240)); ImageDraw.Draw(im).ellipse((32, 32, 96, 96), fill=(30, 60, 120)); im.save('_rembg_test_in.png')"
rembg i _rembg_test_in.png _rembg_test_out.png
py -3.12 -c "from PIL import Image; im = Image.open('_rembg_test_out.png'); assert im.mode == 'RGBA'; print('REMBG_OK', im.size, im.mode, im.getchannel('A').getextrema())"
Remove-Item _rembg_test_in.png, _rembg_test_out.png
```

如果 `hub.py ping` 显示 Codex 不可用，先告知用户，再按图像类型改用 `canvas-design`、SVG/Canvas 代码或暂停等待，不静默降级造假。

## 交付前检查清单

每条必须客观核验，未检查项在交付说明中如实写明（AESTHETIC 收尾第 6 条）。

- [ ] 主体清晰：缩放到目标使用尺寸和缩略图尺寸查看，核心主体一眼可辨，没有喧宾夺主的背景杂物。
- [ ] 文字零乱码：生成底图里没有任何畸形字母、伪汉字或水印；后期叠加的中文无缺字、无重叠、无溢出画布。
- [ ] 结构准确：人物手指、肢体比例、器械接口、几何透视和对称轴线没有断裂或多余结构。
- [ ] 色板与对比度合格：画面色温、主色与预定 hex 色板一致；组图之间无明显漂移；叠加文字满足 WCAG 2.2 对比度底线。
- [ ] 尺寸与多端渲染匹配：像素宽高和长宽比符合目标用途，已在浅深色背景（如适用）和实际缩放尺寸下渲染确认（AESTHETIC 收尾第 3 条）。
- [ ] 真实性与合规过关：未生成冒充真实人物、真实机构或伪造实验结果的图像；含派生数据的图表已对照原始记录核对（AESTHETIC 收尾第 2 条）；商用前已确认图源与 `rembg` 模型协议。
- [ ] 独立审阅与留痕完成：A2A 下 ChatGPT 生成的图片已由 Opus 看图验收，并用 `py -3.12 hub.py log --task <ID> --agent opus --event accept --msg "..."`（或退回时 `reject --msg "缺陷说明"`）记账；代码合成的图文页面在条件允许时经非制作者审阅（A2A 下可交 ChatGPT `review`），未做独立审阅时在交付说明里写明（AESTHETIC 收尾第 5、6 条）。

## 常见问题与修法

- 底图里仍然蹦出乱码文字：把“海报、封面、图表、标签”等诱发文字的词从主体描述里删掉，改成纯视觉物件与留白方位，并在 BANS 靠前位置写明 no text, no typography。
- 画面滑向奶油陶土、紫蓝渐变或发光球套路：删掉“现代、科技感、温暖、高级”等触发词，换成明确 hex 色板、实体材质和具体色温数值，重跑一轮。
- 组图越画越飘：检查是否改写了风格段里的镜头或色温；把第一张验收通过的图记为基准，锁定风格段并用 `--n 2` 挑选最接近的一张。
- 抠图边缘发绿或发灰：重跑 `rembg` 时加上 `-dc` 颜色去污；若轮廓被切缺，改用 `-a` 或换 `birefnet-*` 模型后重新对比原图。
- 数据被直接塞进文生图提示词：立即停掉生成路径，改用 `py -3.12` 配 `matplotlib` 出精确图，再按需拼版或叠加说明。
- ChatGPT 出图慢或超时：单张约需 4 分钟（A2A 本地实测约 230 秒），调用 `hub.py image` 时走后台执行并留好 `--out` 目录，不要在同一任务里重复并发提交。

## 与其他 skill 的分工

| 相关 skill | 边界与交接点 |
|---|---|
| `canvas-design` | 静态艺术海报、画册单页和印刷级视觉作品直接交给它，不经文生图硬拼版面 |
| `algorithmic-art` | 数学规律、流场、粒子等需要参数与随机种子探索的视觉作品交给它 |
| `frontend-design` / `impeccable` | 图片生成并叠加完毕后，需要放进网页布局、做响应式和底线检查时交接 |
| `A2A` | 涉及 `hub.py image` 派单、后台记账、Opus 看图验收或跨厂商 `review` 时遵守它的流程 |
| `gongwen-skill` | 正式公文、评审材料里的插图规范与版式以公文要求或用户模板为准（AESTHETIC 优先级 2） |
