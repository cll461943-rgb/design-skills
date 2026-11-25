# design-skills

我和 Opus 一起沉淀的设计美学和一套视觉类 Claude Code skills。覆盖页面、PPT、剪辑动画、视频生成、图片生成，后续持续完善。

起点是 seeco 推荐的 18 个 AI 设计仓库清单和一篇用代码做动效视频的长文。我们读完原始材料，提炼出自己的规则，再把规则写成能直接调用的 skill。

## 核心：`AESTHETIC.md`

**有出处的克制**：画面里的每个决定都要说得出来源，要么来自题材本身，要么来自数据，要么来自读者的处境。说不出来源的装饰就删掉。

文件里包括：
- 冲突时的优先级：底线 → 用户要求 → 项目已有设计 → 本文取向
- 八条原则
- 收尾的验证流程（用证据结束）
- 场景默认值
- 18 个仓库的工具箱

所有 skill 开工前都会先读它。

## skills

| skill | 管什么 |
|---|---|
| `visual-craft` | 总入口：判断任务属于哪个领域，转给对应的 skill，统一开工前三问和交付检查 |
| `web-page` | 网页、落地页、应用界面、仪表盘、HTML Artifact、改版 |
| `slides` | 演示文稿：答辩、组会、路演、讲稿 |
| `motion` | 用代码画的动画、片头、动态文字，渲染成 MP4，动效检查 |
| `video-gen` | 整条成片：分镜、镜头来源、剪辑、配乐字幕、导出 |
| `image-gen` | 插画、海报、配图、示意图、生成艺术 |

## 目录

```
AESTHETIC.md            设计美学（唯一真源，install 会复制到 ~/.claude/design/）
skills/<name>/SKILL.md  各领域 skill
sources/
  manifest.json         第三方来源清单：地址、许可证、用途、安装方式
  repo-digest.md        18 个仓库的设计主张摘要（我们自己写的）
  notes/                长文读书笔记（转述，不含原文）
research/               美学的历史版本、ChatGPT 的复核记录
examples/a2a-relay/     示范：A2A 协作台总览改版（模板 + 生成脚本）
scripts/install.ps1     接入本机 Claude Code（test_install.ps1 是它的自测）
scripts/check_skills.py 检查各 SKILL.md 的格式、长度、虚假"已安装"声明和默认款式
```

第三方仓库的原文和代码**不收录**，只收清单、摘要和安装命令。需要时从上游安装，许可证见 `sources/manifest.json`。

## 安装

```powershell
pwsh -NoProfile -File scripts/install.ps1 -DryRun   # 先看会做什么
pwsh -NoProfile -File scripts/install.ps1           # 把 skills/ 链接进 ~/.claude/skills，复制 AESTHETIC.md
pwsh -NoProfile -File scripts/install.ps1 -List     # 列出第三方来源和安装命令
```

skills 以目录联接（junction）方式接入，所以在仓库里改完立刻生效。改了 `AESTHETIC.md` 后要重跑一次 install，把它同步到 `~/.claude/design/`。

## 怎么继续完善

沿用 A2A 的分工：
- Opus 识别任务、写任务单、验收；
- Gemini 起草文档；
- ChatGPT 写有测试的代码、画图，并做跨厂商复核；
- 每一步都记进本机协作台（`D:\闭环调控Agent\agent_hub`）。

每次真实使用后，把踩过的坑写回对应的 skill 或 `AESTHETIC.md`，并在提交信息里写明来源。美学 v1.2 的"派生数据先对原始记录"就是这样来的。

## 来源

- 18 个仓库清单：https://x.com/seeconvm/status/2124956200450052431
- 动效长文：https://x.com/seeconvm/status/2122405510779375668
