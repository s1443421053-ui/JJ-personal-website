# Mobile MANIFESTO Scroll Scenes Implementation Plan

> **For agentic workers:** Implement task-by-task in the current session; this directory is not a Git repository, so no commit steps are included.

**Goal:** 修复手机端 MANIFESTO 的固定失效与超长空白画布，并实现短滑切换的四幕文字叙事。

**Architecture:** 用一个固定高度的黑色 section 承担进入、固定和退出；脚本在 section 顶边到达视口后添加 `is-pinned`，末端添加 `is-past`，避开根滚动容器对 CSS sticky 的影响。滚动脚本按像素距离映射当前幕，只写入场景属性和状态类，背景与动画由 CSS 响应。

**Tech Stack:** HTML、CSS、原生 JavaScript、PowerShell 静态校验、Microsoft Edge。

## Global Constraints

- 仅修改手机端 MANIFESTO；桌面端和其他板块不变。
- 不新增外部依赖。
- 四句中文必须保持单行。
- 第四幕才显示英文引语。
- `prefers-reduced-motion` 必须保留静态可读内容。

---

### Task 1: 建立可固定的手机端舞台与背景层

**Files:**
- Modify: `index.html`

**Interfaces:**
- Produces: `#manifesto[data-scene]`、`.mani-scene-label`、`.mani-scene-number`。

- [x] 将手机端 section 改为 `height:calc(100svh + 420px)` 和 `overflow:visible`。
- [x] 使用 `is-pinned` 将 `.mani-text-wrap` 固定在视口，使用 `is-past` 在末端恢复为 section 底部绝对定位。
- [ ] 在 `.mani-stage` 内加入以下装饰节点：

```html
<span class="mani-scene-label" aria-hidden="true">MANIFESTO — SCENE 01</span>
<span class="mani-scene-number" aria-hidden="true">01</span>
```

- [ ] 用伪元素生成低透明度网格和品牌色柔光；通过 `data-scene="1"` 至 `data-scene="4"` 切换色彩。
- [ ] 运行静态校验，预期在脚本更新前因缺少新检查而保持通过。

### Task 2: 用像素距离重写四幕状态映射

**Files:**
- Modify: `index.html`

**Interfaces:**
- Consumes: `#manifesto[data-scene]` 和四个 `.mani-line`。
- Produces: `setManifestoScene(index)`，其中 `index` 为 `-1 | 0 | 1 | 2 | 3`。

- [ ] 删除旧的 `setTimeout` 场景切换和按 section 比例计算的 `progress*4`。
- [ ] 根据 section 顶边计算滚动距离：

```js
var distance=-section.getBoundingClientRect().top;
var index=distance<0?-1:Math.min(3,Math.floor(distance/100));
```

- [ ] `index === -1` 时隐藏全部主句；`0–3` 时同步更新 `data-scene`、标签、序号及各行的 `is-before / is-current / is-after` 状态。
- [x] 第四幕通过 section 剩余的约 `120px` 距离停留，随后固定舞台自动释放。
- [ ] 保持单个被动 scroll listener 和单个 `requestAnimationFrame` 调度。

### Task 3: 完成动画、第四幕引语与静态降级

**Files:**
- Modify: `index.html`

**Interfaces:**
- Consumes: `.is-before`、`.is-current`、`.is-after` 和 `data-scene="4"`。

- [ ] 为当前句设置约 `200ms` 淡入归位，为离场句设置约 `180ms` 淡出上移，并给入场加入约 `110ms` 延迟。
- [ ] 默认隐藏 `.mani-en`，仅在 `data-scene="4"` 时淡入。
- [ ] 在 reduced-motion 媒体查询中恢复四行静态布局，取消场景装饰动画。
- [ ] 在 320、369、390、430px 检查进入、四幕、反向滚动和退出；在 1366px 检查桌面不变。

### Task 4: 更新自动校验

**Files:**
- Modify: `scripts/verify-site.ps1`

**Interfaces:**
- Consumes: 新的 MANIFESTO CSS、DOM 和 JavaScript 标识。

- [ ] 检查 `height:calc(100svh + 420px)`、`overflow:visible`、场景装饰节点和 `data-scene`。
- [ ] 禁止旧的 `height:420svh` 与 `Math.floor(progress*4)`。
- [ ] 运行：

```powershell
& .\scripts\verify-site.ps1 -SiteRoot (Get-Location).Path
```

预期输出：`Static site verification passed.`
