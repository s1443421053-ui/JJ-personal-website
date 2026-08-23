# PC Avatar Hard Edge and Label Position Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Remove the desktop portrait bottom fade, preserve exact button-baseline alignment, and move the Hello sticker into the open space above-left of the portrait.

**Architecture:** Keep the current cutout image, desktop scale, right-bottom transform origin, and JavaScript visible-edge alignment. Make the visual change in the final desktop override only, and update the static verifier so the removed mask becomes forbidden while the new responsive sticker rule is required.

**Tech Stack:** Static HTML, CSS media queries, vanilla JavaScript, PowerShell static verification, Microsoft Edge responsive testing.

## Global Constraints

- Modify only the desktop Hero portrait bottom treatment and desktop Hello sticker position.
- Delete both `-webkit-mask-image` and `mask-image` from the desktop avatar picture.
- Keep `transform:scale(1.1)`, `transform-origin:right bottom`, and the `52/1187` visible-bottom alignment calculation unchanged.
- Keep the visible portrait bottom aligned with the Hero action buttons within 1px.
- Keep the exact copy `Hello！`, its current styling, click animation, and keyboard behavior.
- Place the desktop Hello sticker in the open area above-left of the head with approximately 16–28px visual clearance from the hair.
- Keep all phone layout, content, positioning, and interactions unchanged.
- Do not add dependencies or change unrelated sections.
- The directory is not a Git repository, so there are no commit steps.

---

### Task 1: Update the avatar regression contract

**Files:**
- Modify: `scripts/verify-site.ps1:50-70`

**Interfaces:**
- Consumes: the literal final desktop CSS in `index.html`.
- Produces: static assertions that require the desktop scale/origin/alignment and responsive Hello positioning while rejecting the retired avatar mask.

- [ ] **Step 1: Replace the old mask requirements with the new desktop label requirements**

Remove these required fragments:

```powershell
'-webkit-mask-image:linear-gradient(',
'calc(100% - 72px)',
'transparent calc(100% - 26px)',
```

Add these required fragments to the same list:

```powershell
'top:clamp(-90px,calc(-221px + 9.1vw),-20px)',
'left:clamp(-168px,calc(128px - 13vw),-50px)',
```

Then add a focused forbidden check after the list:

```powershell
if ($index -like '*#hero .avatar-picture{transform:scale(1.1);transform-origin:right bottom;-webkit-mask-image:*' -or
    $index -like '*#hero .avatar-picture{transform:scale(1.1);transform-origin:right bottom;mask-image:*') {
  $failures.Add('Homepage still fades the desktop avatar bottom edge')
}
```

- [ ] **Step 2: Run the verifier and confirm the contract fails before implementation**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\verify-site.ps1
```

Expected: FAIL because the new `clamp()` positioning fragments are absent and the desktop avatar mask is still present.

### Task 2: Remove the desktop fade and reposition Hello

**Files:**
- Modify: `index.html:1353-1357`

**Interfaces:**
- Consumes: `--avatar-align-y` produced by `alignHeroAvatarToActions()`, the existing `.avatar-picture`, and `.st1` elements.
- Produces: an unmasked desktop portrait and viewport-responsive label placement without changing the DOM or JavaScript APIs.

- [ ] **Step 1: Replace the final desktop override with the minimal approved CSS**

Replace:

```css
@media (min-width:961px){
  #hero .hero-visual{top:var(--avatar-align-y,0px)}
  #hero .avatar-picture{transform:scale(1.1);transform-origin:right bottom;-webkit-mask-image:linear-gradient(to bottom,#000 0,#000 calc(100% - 72px),transparent calc(100% - 26px));mask-image:linear-gradient(to bottom,#000 0,#000 calc(100% - 72px),transparent calc(100% - 26px))}
  #hero .hero-visual .st1{top:6%;left:14%}
}
```

with:

```css
@media (min-width:961px){
  #hero .hero-visual{top:var(--avatar-align-y,0px)}
  #hero .avatar-picture{transform:scale(1.1);transform-origin:right bottom}
  #hero .hero-visual .st1{top:clamp(-90px,calc(-221px + 9.1vw),-20px);left:clamp(-168px,calc(128px - 13vw),-50px)}
}
```

- [ ] **Step 2: Run static verification**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\verify-site.ps1
```

Expected: PASS with no failures.

### Task 3: Verify layout and interaction in Microsoft Edge

**Files:**
- Test: `index.html`

**Interfaces:**
- Consumes: the final CSS, existing portrait alignment script, and existing avatar/sticker interaction handlers.
- Produces: viewport evidence for desktop placement, mobile non-regression, and interaction continuity.

- [ ] **Step 1: Serve the site over local HTTP**

Run from the version-six directory:

```powershell
C:\Users\14434\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe -m http.server 8765 --bind 127.0.0.1
```

Expected: server listens at `http://127.0.0.1:8765/`.

- [ ] **Step 2: Inspect desktop geometry at 1366, 1440, 1920, and 2273 widths**

For each viewport in local Microsoft Edge, inspect:

```javascript
var visual=document.querySelector('#hero .hero-visual').getBoundingClientRect();
var picture=document.querySelector('#hero .avatar-picture').getBoundingClientRect();
var actions=document.querySelector('#hero .hero-actions').getBoundingClientRect();
var hello=document.querySelector('#hero .hero-visual .st1').getBoundingClientRect();
var style=getComputedStyle(document.querySelector('#hero .avatar-picture'));
({visual,picture,actions,hello,mask:style.maskImage,webkitMask:style.webkitMaskImage});
```

Expected:

- Both mask values are `none`.
- The visible portrait bottom, computed as `picture.bottom - picture.height * (52/1187)`, differs from `actions.bottom` by no more than 1px.
- Hello sits above-left of the head, does not touch the hair, does not cover the Hero heading, and remains fully within the viewport.
- At wide desktop sizes, the label moves farther left into the screenshot-indicated open area.

- [ ] **Step 3: Check mobile non-regression at 320, 390, and 430 widths**

Expected:

- The avatar keeps `scale(1.15)` with `transform-origin:left bottom`.
- The mobile Hello position remains `top:-6px;left:-16px`.
- Project Mindset remains hidden and no horizontal overflow appears.

- [ ] **Step 4: Exercise interactions and restore the browser**

Expected:

- Clicking or pressing Enter/Space on the portrait still runs the avatar pop animation.
- Clicking Hello still runs its existing sticker animation.
- Keyboard focus remains visible.
- Reset the Edge viewport after testing and stop the local HTTP server.
