# Hero Avatar Alignment Refinement Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Enlarge and reposition the Hero portrait on phones and desktops, replace the red sticker copy with `Hello！`, align the desktop portrait bottom to the button baseline, and soften the desktop portrait's flat lower edge.

**Architecture:** Keep the existing transparent image assets unchanged. Apply responsive scaling and the desktop alpha mask to `.avatar-picture`, preserve `.avatar-figure` for its existing click animation, and apply a measured `--avatar-align-y` offset to `.hero-visual` so alignment does not compete with animation transforms.

**Tech Stack:** Static HTML, CSS, vanilla JavaScript, PowerShell verification, Microsoft Edge/Playwright regression testing.

## Global Constraints

- Modify only the version 6 homepage Hero avatar presentation and its static verification.
- Do not regenerate or edit `images/jj-shirt-avatar-cutout.png` or its WebP derivatives.
- Preserve the existing Hero copy, buttons, navigation, blue `Project Mindset` visibility rules, click animation, keyboard activation, and swipe suppression.
- Use the exact red-label text `Hello！` on PC and mobile.
- Phone scale is approximately 15% with the left-bottom corner fixed; desktop scale is approximately 10% with the bottom fixed.
- Desktop visible portrait bottom must align to the bottom edge of `.hero-actions` within 1px.
- Add no external dependency, scroll listener, animation loop, or public JavaScript API.
- The current directory is not a Git repository, so no commit steps are included.

---

### Task 1: Add failing static requirements for the refined avatar

**Files:**
- Modify: `scripts/verify-site.ps1`
- Test: `scripts/verify-site.ps1`

**Interfaces:**
- Consumes: the approved exact copy and CSS/JavaScript internal names.
- Produces: static checks for `Hello！`, responsive scale origins, desktop mask, and `alignHeroAvatarToActions()`.

- [ ] **Step 1: Add the new required fragments**

Require these exact implementation fragments in `index.html`:

```powershell
foreach ($requiredFragment in @(
  '>Hello！</span>',
  'transform:scale(1.15)',
  'transform-origin:left bottom',
  'transform:scale(1.1)',
  'transform-origin:right bottom',
  '-webkit-mask-image:linear-gradient(',
  '--avatar-align-y',
  'function alignHeroAvatarToActions()',
  'document.fonts.ready.then(scheduleHeroAvatarAlignment)'
)) {
  if ($index -notlike "*$requiredFragment*") {
    $failures.Add("Homepage missing avatar alignment refinement: $requiredFragment")
  }
}
```

- [ ] **Step 2: Add the obsolete-label guard**

```powershell
if ($index -like '*>ENTJ</span>*') {
  $failures.Add('Homepage still displays the obsolete ENTJ portrait sticker copy')
}
```

- [ ] **Step 3: Run verification and confirm it fails**

Run:

```powershell
& '.\scripts\verify-site.ps1' -SiteRoot (Get-Location).Path
```

Expected: failure messages identify the missing avatar alignment refinement fragments.

### Task 2: Implement the responsive scale, mask, and Hello label

**Files:**
- Modify: `index.html:1335-1357`
- Modify: `index.html:1403-1412`

**Interfaces:**
- Consumes: existing `.hero-visual`, `.avatar-figure`, `.avatar-picture`, `.st1`, and `.st3` elements.
- Produces: the exact `Hello！` label and responsive picture-layer geometry consumed by the alignment code.

- [ ] **Step 1: Replace the sticker copy**

Change only the red sticker text:

```html
<span class="sticker st1">Hello！</span>
```

- [ ] **Step 2: Add desktop scaling and lower-edge mask**

Inside a final `@media (min-width:961px)` rule, apply:

```css
#hero .hero-visual{top:var(--avatar-align-y,0px)}
#hero .avatar-picture{transform:scale(1.1);transform-origin:right bottom;-webkit-mask-image:linear-gradient(to bottom,#000 0,#000 calc(100% - 72px),transparent calc(100% - 26px));mask-image:linear-gradient(to bottom,#000 0,#000 calc(100% - 72px),transparent calc(100% - 26px))}
#hero .hero-visual .st1{top:6%;left:14%}
```

Expected: the person grows upward/leftward, the flat image edge fades out, and the red label sits near the hair without changing its visual language.

- [ ] **Step 3: Add phone scaling from the left-bottom corner**

Inside the final `@media (max-width:600px)` rule, apply:

```css
#hero .avatar-picture{transform:scale(1.15);transform-origin:left bottom}
#hero .hero-visual .st1{top:-6px;left:-16px}
```

Keep the existing `Project Mindset` phone hide rule unchanged.

Expected: the character grows right/up by 15%, while the left-bottom anchor remains fixed and no horizontal overflow appears.

- [ ] **Step 4: Preserve reduced-motion behavior**

Do not disable the static scale, mask, or alignment under `prefers-reduced-motion`; only the existing bounce and transition suppression remains motion-reduced.

### Task 3: Align the desktop portrait to the button baseline

**Files:**
- Modify: `index.html` near the existing avatar interaction script.

**Interfaces:**
- Consumes: `.hero-actions`, `.hero-visual`, `.avatar-picture`, and the `(min-width:961px)` media query.
- Produces: `alignHeroAvatarToActions(): void` and `scheduleHeroAvatarAlignment(): void`; CSS consumes `--avatar-align-y`.

- [ ] **Step 1: Implement alignment scheduling**

Add one coalesced animation-frame scheduler:

```javascript
var heroAvatarAlignFrame=0;
function scheduleHeroAvatarAlignment(){
  if(heroAvatarAlignFrame)cancelAnimationFrame(heroAvatarAlignFrame);
  heroAvatarAlignFrame=requestAnimationFrame(function(){
    heroAvatarAlignFrame=0;
    alignHeroAvatarToActions();
  });
}
```

- [ ] **Step 2: Implement the desktop geometry calculation**

```javascript
function alignHeroAvatarToActions(){
  var visual=document.querySelector('#hero .hero-visual');
  var picture=document.querySelector('#hero .avatar-picture');
  var actions=document.querySelector('#hero .hero-actions');
  if(!visual||!picture||!actions)return;
  visual.style.removeProperty('--avatar-align-y');
  if(!window.matchMedia('(min-width:961px)').matches)return;
  var pictureRect=picture.getBoundingClientRect();
  var transparentTail=pictureRect.height*(52/1187);
  var visibleBottom=pictureRect.bottom-transparentTail;
  var delta=actions.getBoundingClientRect().bottom-visibleBottom;
  visual.style.setProperty('--avatar-align-y',delta.toFixed(2)+'px');
}
```

- [ ] **Step 3: Bind only layout-change triggers**

Run the scheduler once immediately, on window resize, after `document.fonts.ready`, and after `.avatar-image` loads when it is not already complete. Use a `ResizeObserver` for `.hero-actions` only when available. Do not bind scroll.

Expected: desktop alignment updates after responsive layout changes without continuous work.

### Task 4: Verify geometry and interactions in Microsoft Edge

**Files:**
- Test: `index.html`
- Test: `scripts/verify-site.ps1`

**Interfaces:**
- Consumes: all prior tasks.
- Produces: viewport geometry and interaction evidence.

- [ ] **Step 1: Run final static verification**

Run:

```powershell
& '.\scripts\verify-site.ps1' -SiteRoot (Get-Location).Path
```

Expected: `Static site verification passed.` and exit code 0.

- [ ] **Step 2: Verify phone geometry**

In Microsoft Edge at 320×852, 390×852, and 430×932, assert:

```text
Project Mindset computed display = none
documentElement.scrollWidth - documentElement.clientWidth = 0
avatar picture transform matrix scale ≈ 1.15
red sticker text = Hello！
portrait and shadow right edge <= viewport width
```

- [ ] **Step 3: Verify desktop geometry**

In Microsoft Edge at 1366×900, 1440×900, and 1920×1080, assert:

```text
abs(hero-actions.bottom - avatar-picture.bottom) <= 1px
avatar picture transform matrix scale ≈ 1.10
Project Mindset is visible
red sticker text = Hello！
documentElement.scrollWidth - documentElement.clientWidth = 0
```

Visually confirm the horizontal clothing edge is replaced by a subtle fade and the red label is close to the hair.

- [ ] **Step 4: Re-run interaction regression**

Using local Microsoft Edge, confirm click starts `.anim-avatar-pop`, the class clears after approximately 420ms, Enter triggers it, and a vertical drag over 8px does not trigger it.

Expected: visual refinement does not alter the existing interaction contract.
