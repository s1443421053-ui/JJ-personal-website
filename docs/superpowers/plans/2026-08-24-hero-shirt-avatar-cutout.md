# Hero Shirt Avatar Cutout Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the homepage Hero portrait with a transparent cutout derived from `E:\Desktop\个人网站设计\衬衫版本头像.png`, while retaining only the approved stickers and providing responsive, accessible interaction on desktop and mobile.

**Architecture:** Produce one non-destructive transparent PNG master through the built-in image editing workflow, then derive two transparent WebP delivery assets. Replace only the Hero portrait wrapper in `index.html`, scope all new styling and behavior to `.avatar-figure`, and extend the existing PowerShell verifier so obsolete portrait presentation cannot return unnoticed.

**Tech Stack:** Static HTML, CSS, vanilla JavaScript, transparent PNG/WebP, PowerShell static verification, Microsoft Edge browser testing.

## Global Constraints

- Work directly in `2026-08-22-JJ个人网站（版本号：6）`; do not create version 7.
- Do not overwrite `E:\Desktop\个人网站设计\衬衫版本头像.png`.
- Preserve the illustrated character's face, hair, glasses, clothes, colors, and original linework.
- Remove the yellow background, black rounded frame, gray-white outer canvas, and all baked shadows.
- Remove the existing Hero yellow frame and `JJ — From Experience to Possibility` caption.
- Keep the red `ENTJ` sticker on desktop and mobile; keep the blue `Project Mindset` sticker on desktop and hide it on mobile.
- Do not modify Hero copy, navigation, MANIFESTO, or any other page section.
- Add no runtime dependency and expose no public JavaScript API.
- The current directory is not a Git repository, so the implementation contains no commit steps.

---

### Task 1: Create and validate the transparent portrait assets

**Files:**
- Read: `E:\Desktop\个人网站设计\衬衫版本头像.png`
- Create: `images/jj-shirt-avatar-cutout.png`
- Create: `images/responsive/jj-shirt-avatar-cutout-720.webp`
- Create: `images/responsive/jj-shirt-avatar-cutout-1200.webp`

**Interfaces:**
- Consumes: the user-approved source illustration.
- Produces: a transparent PNG master and two transparent WebP variants referenced by the Hero `<picture>` element.

- [ ] **Step 1: Edit the source into a transparent cutout**

Use the built-in image editing tool with the source image as the edit target and this invariant-focused request:

```text
Use case: background-extraction
Asset type: responsive homepage Hero portrait cutout
Primary request: isolate the illustrated person as a clean transparent-background cutout.
Input image: the supplied 衬衫版本头像.png is the edit target.
Subject: preserve exactly the person with black hair, glasses, face, red shirt, black jacket, hands, and original illustrated linework.
Scene/backdrop: genuinely transparent alpha background.
Constraints: remove only the yellow background, rounded black card frame, gray-white outer canvas, right/bottom offset shadow, and every baked-in shadow; preserve the character's proportions, pose, facial features, clothing colors, and drawing style; leave safe transparent padding around the silhouette; no cropping.
Avoid: no new background, frame, glow, shadow, text, sticker, object, color shift, redrawing, extra limbs, or edge halos.
```

Expected: one transparent PNG whose visible pixels contain only the illustrated character.

- [ ] **Step 2: Copy the selected built-in output into the website**

Copy the selected generated image to `images/jj-shirt-avatar-cutout.png` without changing the original source file.

Expected: the project-bound PNG exists inside the version 6 website directory.

- [ ] **Step 3: Inspect alpha and visual invariants**

Open the project PNG at original detail and verify: all four corners are transparent; there is no yellow field, black card fragment, gray canvas, or pre-rendered shadow; the character is intact and not cropped.

Expected: the asset is accepted only when all listed invariants pass.

- [ ] **Step 4: Derive responsive transparent WebP files**

Use the installed Pillow runtime only for deterministic resizing/encoding of the accepted PNG. Fit inside 720×720 and 1200×1200 bounding boxes, preserve alpha and aspect ratio, and save lossless-alpha WebP quality 82 to the two exact responsive paths.

Expected: both WebP files preserve transparency and have maximum edges of 720 and 1200 pixels respectively.

### Task 2: Replace the Hero portrait structure and presentation

**Files:**
- Modify: `index.html:110-119`
- Modify: `index.html:495-502`
- Modify: `index.html:829-839`
- Modify: `index.html:1394-1399`

**Interfaces:**
- Consumes: the three Task 1 asset paths.
- Produces: `.avatar-figure`, `.avatar-picture`, and `.avatar-image`; later JavaScript and verification depend on these exact class names.

- [ ] **Step 1: Replace the portrait DOM**

Replace the old `.frame` and `.frame-cap` markup with this structure, leaving `.st1` and `.st3` as siblings:

```html
<div class="avatar-figure" role="button" tabindex="0" aria-label="播放头像动效">
  <picture class="responsive-picture avatar-picture">
    <source media="(max-width:600px)" type="image/webp" srcset="images/responsive/jj-shirt-avatar-cutout-720.webp">
    <source type="image/webp" srcset="images/responsive/jj-shirt-avatar-cutout-720.webp 720w, images/responsive/jj-shirt-avatar-cutout-1200.webp 1200w" sizes="(max-width:600px) 200px, (max-width:960px) 440px, 620px">
    <img class="responsive-image avatar-image" src="images/jj-shirt-avatar-cutout.png" alt="苏俊杰 JJ 的衬衫版插画头像" width="1200" height="1200" fetchpriority="high" decoding="async">
  </picture>
</div>
```

Use the actual PNG pixel dimensions for `width` and `height` if the generated master is not 1200×1200.

Expected: `index.html` has no Hero `.frame`, no `.frame-cap`, and no old portrait reference.

- [ ] **Step 2: Add isolated desktop portrait styling**

Add scoped CSS with these properties and preserve sticker z-index ordering:

```css
#hero .avatar-figure{position:relative;width:100%;margin:0;cursor:pointer;outline:none;transform:translateZ(0);transition:transform .28s cubic-bezier(.2,.8,.2,1),filter .28s cubic-bezier(.2,.8,.2,1);filter:drop-shadow(10px 10px 0 var(--ink));will-change:transform,filter}
#hero .avatar-picture,#hero .avatar-image{display:block;width:100%;height:auto}
#hero .avatar-image{object-fit:contain}
#hero .avatar-figure:focus-visible{outline:4px solid var(--blue);outline-offset:8px;border-radius:12px}
@media (hover:hover) and (pointer:fine){#hero .avatar-figure:hover{transform:translateY(-4px);filter:drop-shadow(14px 14px 0 var(--ink))}}
```

Expected: the shadow follows the transparent character silhouette and never creates a rectangular card.

- [ ] **Step 3: Replace old mobile frame overrides**

Keep the existing Hero order, but target `.avatar-figure` instead of `.frame`, keep the portrait inside `width:min(62vw,220px)`, and retain:

```css
#hero .hero-visual .st3{display:none!important}
```

Remove all Hero-specific `.frame` and `.frame-cap` mobile declarations.

Expected: mobile shows the full character and red sticker without the blue sticker, old card, caption, or horizontal overflow.

- [ ] **Step 4: Add `prefers-reduced-motion` behavior**

Inside the existing reduced-motion treatment, ensure `.avatar-figure` has no movement animation or transition and does not move on hover.

Expected: keyboard and pointer activation remain available without bounce or translation.

### Task 3: Preserve click feedback without scroll misfires

**Files:**
- Modify: `index.html:440-444`
- Modify: `index.html:2110-2116`

**Interfaces:**
- Consumes: `.avatar-figure` from Task 2 and existing `replayElementAnimation(element,className)`.
- Produces: `.anim-avatar-pop` and `@keyframes avatarPop`.

- [ ] **Step 1: Add the silhouette-shadow press animation**

Add a 420ms animation that starts at the default transform and drop shadow, compresses to `translate(3px,3px) scale(.97)` with a 4px shadow, overshoots slightly upward with a 12px shadow, and returns to rest. Do not animate dimensions or layout properties.

Expected: the image rebounds smoothly without moving surrounding Hero content.

- [ ] **Step 2: Replace the old frame listener**

Replace `document.querySelector('.frame')` with a guarded `.avatar-figure` binding. Track pointer-down coordinates, cancel activation when total displacement exceeds 8px or on `pointercancel`, and trigger `replayElementAnimation(avatar,'anim-avatar-pop')` only on a valid click. Add Enter/Space keyboard activation and prevent Space from scrolling when focused.

Expected: a tap animates once, a vertical swipe does not animate, and keyboard activation works.

- [ ] **Step 3: Keep sticker interactions isolated**

Retain `stopPropagation()` on `.st1` and `.st3` so tapping a sticker triggers only its existing animation, never the portrait animation.

Expected: both desktop stickers remain independently interactive; the hidden mobile blue sticker cannot receive input.

### Task 4: Update automated checks and run regression tests

**Files:**
- Modify: `scripts/verify-site.ps1:8-24`
- Modify: `scripts/verify-site.ps1:188-198`
- Test: `index.html`

**Interfaces:**
- Consumes: Task 1 asset names and Task 2/3 class names.
- Produces: static failures for missing new assets, obsolete portrait references, caption regression, missing responsive delivery, missing accessibility, or missing shadow/interaction behavior.

- [ ] **Step 1: Update required asset and fragment checks**

Require `images/jj-shirt-avatar-cutout.png`, both responsive WebP files, `class="avatar-figure"`, `aria-label="播放头像动效"`, `drop-shadow(`, and `anim-avatar-pop`. Remove the old portrait from required lists.

Expected: the verifier describes only the new Hero portrait implementation.

- [ ] **Step 2: Add obsolete-markup guards**

Fail when `index.html` still contains `jj-portrait-normalized`, `JJ — From Experience to Possibility`, or `<div class="frame">` inside the Hero visual block.

Expected: reintroducing the removed frame presentation causes a clear failure.

- [ ] **Step 3: Run static verification**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\verify-site.ps1
```

Expected: exit code 0 and the script's success message with no failures.

- [ ] **Step 4: Test in local Microsoft Edge**

Serve the version 6 directory over local HTTP and inspect 320, 390, 430, 768, 1366, and 1440px viewports. For each size, confirm no horizontal overflow, no clipping, and no old frame/caption. At mobile widths confirm only `ENTJ`; at desktop widths confirm both stickers. Activate the portrait by tap/click and keyboard, then perform a vertical swipe over it and confirm the swipe does not trigger the bounce.

Expected: every viewport and interaction satisfies the approved design spec.

- [ ] **Step 5: Inspect the final transparent asset in place**

Open `images/jj-shirt-avatar-cutout.png` at original resolution once more after conversion and browser testing.

Expected: project delivery still contains the accepted character-only alpha asset and no website-visible baked shadow.
