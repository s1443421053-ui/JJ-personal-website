# 第六版个人网站：新对话交接精要

> 最后核对日期：2026-08-24  
> 当前网站目录：`E:\Desktop\个人网站设计\2026-08-22-JJ个人网站（版本号：6）`  
> 当前状态：网站可运行，静态校验通过；最新一项 Hero 红蓝标签 hover 调整尚未实施。

## 给新 Agent 的第一条指令

请先完整阅读本文件，再检查当前文件中的实际代码，然后执行用户接下来发出的修改指令。不要重新创建第七版，不要改动无关区域，不要把本文中的历史行号当作永久准确值。

本项目没有 Git 仓库，也没有 `.openai/hosting.json`。所有修改直接发生在“版本号：6”目录。现有文件可能包含用户自己的修改，必须保留无关内容。

## 当前最重要的未完成事项

用户刚提出：

> Hero 页头像附近的红色 Hello 卡片和蓝色 Project Mindset 卡片，在鼠标放上去后播放交互动画；动画结束后不要保持放大，只展示摇摆动画。

这项需求尚未修改代码。当前原因位于 `index.html`：

```css
.hero-visual .sticker:hover{
  transform:translateY(-6px) rotate(-2deg) scale(1.08);
  box-shadow:8px 8px 0 var(--ink)
}
.hero-visual .st1:hover{animation:wobble .6s ease}
.hero-visual .st3:hover{animation:bounce .5s ease}
```

后面还有针对粗指针设备的覆盖：

```css
.hero-visual .st1:hover:not(.anim-wobble){transform:rotate(-8deg);animation:none}
.hero-visual .st3:hover:not(.anim-bounce){transform:rotate(-4deg);animation:none}
.hero-visual .st1.anim-wobble{animation:wobble .6s ease}
.hero-visual .st3.anim-bounce{animation:bounce .5s ease}
```

直接问题是通用 hover 规则包含 `scale(1.08)`。需要移除 hover 的持续缩放，并确保动画结束后回到标签原始旋转角度与原始尺寸。

需要向用户确认的唯一语义点：红色标签当前是 `wobble`，蓝色标签当前是 `bounce`。用户口头说“仅展示摇摆动画”，可能表示：

1. 红色继续 wobble、蓝色继续 bounce，只取消放大；或
2. 红色和蓝色都统一改为 wobble。

除此之外，不要改变点击动画、手机端交互、标签位置、颜色、阴影或文字。

## 上一项刚完成的修改

Hero 头像 PC 端已完成以下调整：

- 取消头像底部渐隐，恢复清晰硬边。
- 保留头像 `scale(1.1)` 和 `transform-origin:right bottom`。
- 保留人物可见底边与左侧 Hero 按钮底线的动态对齐。
- PC Hello 标签移到人物左上方留白区；在超宽屏下对应用户截图红框位置。
- 手机端头像仍以左下角为缩放固定点，保持 `scale(1.15)`。
- 手机端 Project Mindset 蓝色标签继续隐藏。
- 红色标签双端文字均为 `Hello！`。
- 头像点击、Enter/Space 动效和键盘焦点均通过测试。

最终关键 CSS：

```css
@media (min-width:961px){
  #hero .hero-visual{top:var(--avatar-align-y,0px)}
  #hero .avatar-picture{transform:scale(1.1);transform-origin:right bottom}
  #hero .hero-visual .st1{
    top:clamp(-90px,calc(-221px + 9.1vw),-20px);
    left:clamp(-168px,calc(128px - 13vw),-50px)
  }
}
@media (max-width:600px){
  #hero .hero-visual{width:100%;max-width:190px;margin:18px 0 0;justify-self:end;left:-14px}
  #hero .avatar-picture{transform:scale(1.15);transform-origin:left bottom}
  #hero .hero-visual .st1{top:-6px;left:-16px;z-index:6}
  #hero .hero-visual .st3{display:none!important}
}
```

动态底边对齐依赖透明图片底部的实际空白比例，不要随意删除：

```js
var transparentTail=pictureRect.height*(52/1187);
var visibleBottom=pictureRect.bottom-transparentTail;
var delta=actions.getBoundingClientRect().bottom-visibleBottom;
visual.style.setProperty('--avatar-align-y',delta.toFixed(2)+'px');
```

Edge 实测 1366、1440、1920、2273px 下，人物可见底边与按钮底线误差约 `0.001–0.014px`。

## 本轮对话已经完成的主要工作

### 1. 手机端基础体验

- 四页声明固定浅色模式，避免手机系统深色模式强制改黑：`index.html`、`project-yw.html`、`vibe.html`、`404.html`。
- Unicode 邮箱、箭头等交互符号替换为 `currentColor` SVG，避免手机 Emoji 字体造成图标异常。
- 导航邮箱按钮改为白色主题、黑色线框信封、黑色统一阴影；图标高度参考右侧菜单符号。
- 汉堡菜单的 `=` 与 `×` 已重新居中。
- 全站关闭蓝色 `-webkit-tap-highlight-color`，同时保留 `:focus-visible`。
- 桌面 hover 与触屏反馈分离，避免手机轻点后 hover 状态黏住。
- 普通卡片使用短促点击回弹；滑动超过阈值时不触发点击动效。

### 2. 经历卡片

- 手机端改为阅读线接管逻辑，快速滑动不再依赖精确命中很窄的触发区。
- 一次只展开一张；支持手动展开、折叠以及自动接管。
- 详情使用统一 `.ec-details` 容器，减少多组 `max-height` 动画造成的重排。
- 手机端不启动 Lenis 常驻循环，减少经历区滚动卡顿。
- 时间线进度改用 `scaleY`，滚动更新集中到单个 `requestAnimationFrame`。

### 3. 图片加载和项目标题

- 实际使用图片已生成响应式 WebP，并通过 `<picture>`、`srcset`、`sizes` 分发。
- `images/responsive` 当前有 16 个 WebP，总计约 1.33MB。
- 图片补充真实尺寸、异步解码、预热/懒加载策略和品牌色占位背景。
- 项目页标题拆分为普通行与色块行，解决手机端色块遮挡上一行文字。
- `vibe.html` 主标题固定为两行：“探索 AI”与色块中的“/ AI Explorations”。

### 4. 工具跑马灯与复制按钮

- 跑马灯已改为单一 `requestAnimationFrame` 状态机，统一自动移动、横拖、惯性、循环和展开暂停。
- 横拖可一次滑过多张；纵向手势交还页面滚动。
- 轻点工具卡可展开；点同卡折叠、点另一卡切换、点外部关闭。
- 复制按钮已有默认、处理中、成功、失败状态；成功显示“已复制”，状态不会被手机 hover 覆盖。

工具卡当前共 9 种，并在 DOM 中复制一遍实现无缝循环：PS、CAD、SU、LUMION、WORD、EXCEL、PPT、CODEX、CLAUDE CODE。用户提供的新文案已经写入。

### 5. 手机端 MANIFESTO

- 手机端采用进入锁定、四幕逐句切换、最后释放到联系方式板块的交互。
- 黑色画布占满屏幕后才进入第一幕。
- 用户继续手动滑动才切换下一句话；进入时会平滑截断上一段惯性。
- 中文为竖排且四句字号统一；旁边有较小英文翻译。
- 每句之间使用淡出/淡入与位移过渡。
- 背景包含低对比网格、光晕和场景编号；编号已避免贴右侧。
- `prefers-reduced-motion` 下会恢复静态阅读。

相关 CSS/JS 主要在 `index.html` 的 `#manifesto`、`.mani-stage`、`.mani-scene-*`、`is-entering`、`is-locked`、`is-releasing` 规则与脚本中。

### 6. 文字调整

当前已经写入的主要文字：

- 经历引导中文：`这是我的来时路......`
- 项目中文：`这是我去年的项目`
- 工具标签：`Tools — 吃饭的家伙，可以滑动点开哦`
- 经验标签：`Experience — 经验也是能力的一部分！`
- 跑马灯九张卡片的新名称、副标题与详情文案。

注意：用户曾要求英文跟随中文字义改变，但当前项目标题仍是：

```html
这是我去年的项目 / One of My Projects
```

`One of My Projects` 没有同步表达“去年的项目”。这不是当前 hover 任务的一部分，但新 Agent 如果收到文字一致性指令，应优先核对这一处。`WHERE I CAME FROM` 与“这是我的来时路”语义基本一致。

### 7. 新头像资产

头像源文件来自：

```text
E:\Desktop\个人网站设计\衬衫版本头像.png
```

网站实际使用的透明裁切资产：

```text
images/jj-shirt-avatar-cutout.png
images/responsive/jj-shirt-avatar-cutout-720.webp
images/responsive/jj-shirt-avatar-cutout-1200.webp
```

旧黄色背景、黑色圆角框及无关附属元素已移除；保留红色 Hello 标签和蓝色 Project Mindset 标签。头像自身的烘焙阴影已去除，交互阴影由 CSS `drop-shadow` 提供。

## 关键文件

- `index.html`：主页全部样式、结构和主要交互脚本，目前约 2600 行，存在多层历史 CSS 覆盖。
- `project-yw.html`：义乌项目详情页。
- `vibe.html`：AI 作品页。
- `404.html`：404 页面。
- `scripts/verify-site.ps1`：静态回归校验，当前约 291 行。
- `images/responsive/`：响应式 WebP。
- `docs/superpowers/specs/`：已确认设计说明。
- `docs/superpowers/plans/`：历次实施计划。

最新头像相关文档：

```text
docs/superpowers/specs/2026-08-24-hero-shirt-avatar-cutout-design.md
docs/superpowers/specs/2026-08-24-hero-avatar-alignment-refinement-design.md
docs/superpowers/specs/2026-08-24-pc-avatar-hard-edge-label-position-design.md
docs/superpowers/plans/2026-08-24-hero-shirt-avatar-cutout.md
docs/superpowers/plans/2026-08-24-hero-avatar-alignment-refinement.md
docs/superpowers/plans/2026-08-24-pc-avatar-hard-edge-label-position.md
```

## 容易踩坑的地方

### CSS 覆盖层很多

`index.html` 中同一选择器经常定义多次。修改前必须搜索所有命中，尤其注意文件后半部分的最终覆盖。只改早期规则可能完全不生效。

Hero 标签当前至少受这些层影响：

- 通用 `.hero-visual .sticker:hover`
- `.st1:hover` / `.st3:hover`
- 两套重复定义的 `@keyframes wobble` 与 `@keyframes bounce`；后定义者生效
- 粗指针覆盖中的 `:hover:not(.anim-*)`
- `.anim-wobble` / `.anim-bounce` 点击类

处理最新 hover 任务时，应把桌面 hover 限定在 `(hover:hover) and (pointer:fine)`，并明确静止姿态，避免再次出现缩放残留；不要破坏手机点击类。

### 不要误删其他 mask

头像 PC 渐隐已经删除，但页面其他区域仍合法使用 `mask-image` 做背景网格渐隐，例如 Career 与 MANIFESTO。只检查或删除 `#hero .avatar-picture` 上的 mask，不要全局删除。

### 头像图片有透明尾部

人物可见底边不是图片 DOM 框的底边。对齐算法使用 `52/1187` 的透明尾部比例。如果改图片文件、裁切尺寸或透明范围，必须重新测量这个比例。

### Windows PowerShell 编码

不要使用旧版 `powershell.exe -File` 直接执行带 UTF-8 中文的校验脚本；它曾把中文按系统编码读坏并报解析错误。请在当前 PowerShell 运行：

```powershell
& .\scripts\verify-site.ps1 -SiteRoot (Get-Location).Path
```

### `rg` 在当前机器可能无法启动

`rg.exe` 的 WinGet 链接曾报“没有应用程序与此操作关联”。如果再次发生，直接使用 PowerShell `Select-String`，不要在这件事上浪费时间。

### 本地 file URL 与缓存

浏览器常开的是 `file:///.../index.html`，但响应式图片、缓存刷新和真实交互测试更适合本地 HTTP。修改后用查询参数强制刷新，例如：

```text
http://127.0.0.1:8765/index.html?check=2
```

### 测试浏览器限定

本项目要求使用本机 Microsoft Edge，不要用 Chrome。测试后恢复浏览器视口，并停止本地 HTTP 服务。

## 推荐验证流程

### 1. 静态校验

在版本六目录运行：

```powershell
& .\scripts\verify-site.ps1 -SiteRoot (Get-Location).Path
```

当前基线输出：

```text
Static site verification passed.
```

### 2. 本地 HTTP 服务

```powershell
C:\Users\14434\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe -m http.server 8765 --bind 127.0.0.1
```

### 3. Edge 视口

- 手机：320、390、430、768px
- 桌面：1366、1440、1920px
- 超宽屏头像位置复核：2273px

### 4. 最新 hover 任务的验收标准

- 鼠标进入红色和蓝色标签后播放已确认的摇摆/弹跳动画。
- 动画结束且鼠标仍停留时，标签尺寸必须为 1，不保持 `scale(1.08)`。
- 鼠标离开后平滑回到原始旋转角度、位置、尺寸与阴影。
- 红色 Hello 和蓝色 Project Mindset 的既有位置不变。
- 手机端不产生 hover 黏滞；点击动效仍可播放。
- `prefers-reduced-motion` 下不强制播放动画。

## 当前基线结论

- 静态校验：通过。
- 最新 PC 头像底边和 Hello 位置：已完成。
- 最新红蓝标签 hover 取消放大：未开始编码。
- 新对话 Agent 可以从“确认蓝色标签继续 bounce 还是统一 wobble”开始，然后只修改相关 CSS 和回归校验。
