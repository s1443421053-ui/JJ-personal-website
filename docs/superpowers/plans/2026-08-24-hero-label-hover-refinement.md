# Hero 标签悬停与 Hello 间距微调 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 让 Hero 红色 `Hello！` 标签更贴近头像，并使红、蓝两张标签在桌面鼠标悬停或点击时只播放摇摆动画、不保留放大状态。

**Architecture:** 在 `index.html` 最后的 Hero 覆盖层集中定义桌面精细指针的标签动画和静止姿态，避免被前序通用 hover 规则影响。同步调整验证脚本的精确片段断言，防止后续修改重新引入缩放或蓝色弹跳行为。

**Tech Stack:** 静态 HTML、CSS、原生 JavaScript、PowerShell 静态校验、Microsoft Edge。

## Global Constraints

- 仅修改首页 Hero 标签及对应静态校验；不修改其他页面、头像资产、头像缩放或底边对齐脚本。
- PC 规则仅适用 `(hover:hover) and (pointer:fine)`；在 `max-width:600px` 下保持蓝色 `Project Mindset` 标签隐藏、红色标签位置和轻点反馈不变。
- 红色与蓝色标签均使用 `wobble`；动画结束、悬停停留和离开时均为原始旋转与 `scale(1)`。
- 当前目录不是 Git 仓库，不执行提交。
- 交互视觉检查只使用本机 Microsoft Edge。

---

### Task 1: 调整 Hero 标签位置和交互

**Files:**
- Modify: `E:\Desktop\个人网站设计\2026-08-22-JJ个人网站（版本号：6）\index.html:546-550, 1278-1281, 1350-1353, 2194-2195`
- Test: `E:\Desktop\个人网站设计\2026-08-22-JJ个人网站（版本号：6）\scripts\verify-site.ps1`

**Interfaces:**
- Consumes: 现有 `.st1`、`.st3` 标签、`wobble` 关键帧和 `replayElementAnimation(element, className)`。
- Produces: 精细鼠标的无缩放悬停动画；两张标签使用 `.anim-wobble` 点击类；PC 红色标签的新 `clamp()` 左侧定位。

- [ ] **Step 1: 确认当前验证尚未覆盖新行为**

Run:

```powershell
Select-String -LiteralPath 'E:\Desktop\个人网站设计\2026-08-22-JJ个人网站（版本号：6）\scripts\verify-site.ps1' -Pattern 'scale\(1\.08\)|st3\.anim-bounce|st3.*wobble'
```

Expected: 不存在关于 Hero 标签禁用 `scale(1.08)`、蓝色标签统一 wobble 的专用断言。

- [ ] **Step 2: 写入最小 CSS 与点击处理修改**

在 `index.html` 中：

```css
@media (hover:hover) and (pointer:fine){
  .hero-visual .sticker:hover{transform:none;box-shadow:inherit}
  .hero-visual .st1:hover,.hero-visual .st3:hover{animation:wobble .6s ease}
  .hero-visual .st1:hover:not(.anim-wobble){transform:rotate(-8deg)}
  .hero-visual .st3:hover:not(.anim-wobble){transform:rotate(-4deg)}
  .hero-visual .st1.anim-wobble,.hero-visual .st3.anim-wobble{animation:wobble .6s ease}
}
@media (min-width:961px){
  #hero .hero-visual .st1{left:clamp(-78px,calc(218px - 13vw),-10px)}
}
```

并将蓝色标签的点击处理改为：

```js
document.querySelector('.st3').addEventListener('click',function(e){e.preventDefault();e.stopPropagation();replayElementAnimation(this,'anim-wobble')});
```

删除或覆盖旧的 `scale(1.08)`、`anim-bounce` 和蓝色 `bounce` 专用规则，确保后出现的规则为最终生效值。

- [ ] **Step 3: 复核最终 CSS 覆盖顺序**

Run:

```powershell
Select-String -LiteralPath 'E:\Desktop\个人网站设计\2026-08-22-JJ个人网站（版本号：6）\index.html' -Pattern 'hero-visual \\.sticker:hover|st3:hover|st3\\.anim-|document\\.querySelector\\(''\\.st3''\\)' -Context 0,1
```

Expected: 最终精细指针规则不含 `scale(1.08)`；红、蓝标签均引用 `wobble` 和 `anim-wobble`；手机隐藏规则仍存在。

### Task 2: 加固静态回归校验并验证页面

**Files:**
- Modify: `E:\Desktop\个人网站设计\2026-08-22-JJ个人网站（版本号：6）\scripts\verify-site.ps1`
- Test: `E:\Desktop\个人网站设计\2026-08-22-JJ个人网站（版本号：6）\scripts\verify-site.ps1`

**Interfaces:**
- Consumes: `$index` 中的主页源码和 `$failures` 报错集合。
- Produces: 对标签无缩放、统一 wobble、PC `Hello！` 定位和手机隐藏规则的静态回归保护。

- [ ] **Step 1: 为新行为添加精确断言**

在读取 `$index` 后加入：

```powershell
foreach ($requiredFragment in @(
  '.hero-visual .st1:hover,.hero-visual .st3:hover{animation:wobble .6s ease}',
  '.hero-visual .st1.anim-wobble,.hero-visual .st3.anim-wobble{animation:wobble .6s ease}',
  "document.querySelector('.st3').addEventListener('click',function(e){e.preventDefault();e.stopPropagation();replayElementAnimation(this,'anim-wobble')})"
)) {
  if ($index -notlike "*$requiredFragment*") {
    $failures.Add("Homepage missing unified Hero sticker wobble behavior: $requiredFragment")
  }
}
if ($index -like '*.hero-visual .sticker:hover{transform:translateY(-6px) rotate(-2deg) scale(1.08)*') {
  $failures.Add('Homepage still scales Hero stickers after hover')
}
```

- [ ] **Step 2: 运行静态校验**

Run:

```powershell
Set-Location -LiteralPath 'E:\Desktop\个人网站设计\2026-08-22-JJ个人网站（版本号：6）'
& .\scripts\verify-site.ps1 -SiteRoot (Get-Location).Path
```

Expected: `Static site verification passed.`

- [ ] **Step 3: 在 Edge 进行交互回归**

Run:

```powershell
C:\Users\14434\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe -m http.server 8765 --bind 127.0.0.1
```

Open in Microsoft Edge: `http://127.0.0.1:8765/index.html?hero-label-hover=1`。

Expected: 1366px 宽度下红色标签更靠近头像；红、蓝标签分别 hover 和点击时只摇摆，始终不保持放大；390px 宽度下蓝色标签隐藏、红色标签的点击摇摆正常。

- [ ] **Step 4: 停止本地测试服务**

在启动服务的终端按 `Ctrl+C`。

Expected: 端口 8765 被释放，页面文件不再由测试服务占用。
