# Mobile MANIFESTO Gesture Scenes Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the mobile MANIFESTO stop smoothly on entry, advance exactly one vertical bilingual sentence per fresh gesture, and release only after a final gesture from scene four.

**Architecture:** Replace scroll-distance scene derivation with a private mobile gesture state machine inside `index.html`. The existing full-screen stage remains the visual shell, while pointer/touch/wheel input controls scene transitions and a short eased scroll settlement controls entry and exit. CSS owns the vertical bilingual layout and safe-area-aware number placement; the verifier locks down the required structure and removes the obsolete distance-based implementation.

**Tech Stack:** Static HTML, CSS, vanilla JavaScript, PowerShell static verification, Microsoft Edge mobile emulation.

## Global Constraints

- Modify only the mobile MANIFESTO behavior and its static verifier; do not change desktop MANIFESTO or other sections.
- Do not add dependencies, routes, or public JavaScript APIs.
- One fresh gesture advances or reverses at most one scene.
- Chinese is vertical and equal-sized across all four scenes; English is a smaller rotated side annotation.
- `prefers-reduced-motion:reduce` remains readable without trapping or animated motion.
- The workspace is not a Git repository, so no commit steps are included.

---

### Task 1: Lock the mobile bilingual scene structure

**Files:**
- Modify: `index.html:1658-1668`
- Modify: `scripts/verify-site.ps1`

**Interfaces:**
- Consumes: Existing `.mani-line`, `.mani-stage`, `.mani-scene-label`, and `.mani-scene-number` nodes.
- Produces: Four `.mani-scene-copy` wrappers, each containing one `.mani-line` and one `.mani-translation` for CSS and state-machine targeting.

- [ ] **Step 1: Add failing static assertions**

Require all four approved English translations, four `.mani-scene-copy` wrappers, and the `aria-hidden="true"` treatment on decorative translations.

- [ ] **Step 2: Run the verifier and confirm failure**

Run: `powershell -ExecutionPolicy Bypass -File scripts/verify-site.ps1 -SiteRoot .`

Expected: FAIL because the bilingual scene wrappers do not yet exist.

- [ ] **Step 3: Replace the MANIFESTO text markup**

Wrap each Chinese sentence and its matching translation in a scene node without changing the Chinese copy or the section's aggregate `aria-label`.

- [ ] **Step 4: Run the verifier for the markup checks**

Run: `powershell -ExecutionPolicy Bypass -File scripts/verify-site.ps1 -SiteRoot .`

Expected: Remaining failures are limited to the not-yet-implemented CSS/JavaScript requirements.

### Task 2: Implement the vertical equal-size mobile composition

**Files:**
- Modify: `index.html:1302-1336`
- Modify: `scripts/verify-site.ps1`

**Interfaces:**
- Consumes: `.mani-scene-copy`, `.mani-line`, `.mani-translation`, `data-scene`, and the existing accent variables.
- Produces: `--mani-font-size`, vertical Chinese composition, rotated English annotations, and safe number insets.

- [ ] **Step 1: Add failing CSS assertions**

Require `writing-mode:vertical-rl`, `.mani-translation`, shared `--mani-font-size`, safe-area-aware number positioning, and the new entering/locked/leaving state classes.

- [ ] **Step 2: Run the verifier and confirm failure**

Run: `powershell -ExecutionPolicy Bypass -File scripts/verify-site.ps1 -SiteRoot .`

Expected: FAIL on the new vertical-layout fragments.

- [ ] **Step 3: Replace the mobile scene CSS**

Use one shared CSS custom property for all four Chinese lines, rotate each English sentence as a whole, keep the established grid/glow accents, move the background number inward, and preserve a static reduced-motion presentation.

- [ ] **Step 4: Run the verifier for the CSS checks**

Run: `powershell -ExecutionPolicy Bypass -File scripts/verify-site.ps1 -SiteRoot .`

Expected: JavaScript assertions remain; CSS and markup assertions pass.

### Task 3: Replace distance mapping with a gesture-gated state machine

**Files:**
- Modify: `index.html:2143-2216`
- Modify: `scripts/verify-site.ps1`

**Interfaces:**
- Consumes: `setManifestoScene(index)`, the mobile media query, reduced-motion preference, pointer/touch/wheel input, and section/contact offsets.
- Produces: `settleManifestoEntry()`, `advanceManifesto(direction)`, `releaseManifesto(direction)`, `fitManifestoScenes()`, and private `phase`, `armed`, `transitioning`, and gesture state.

- [ ] **Step 1: Add failing state-machine assertions**

Require the fresh-gesture gate, approximately `42px` touch threshold, wheel idle aggregation, eased entry settlement, scene-four release, and prohibit `Math.floor(distance/sceneStep)` and `sceneStep`.

- [ ] **Step 2: Run the verifier and confirm failure**

Run: `powershell -ExecutionPolicy Bypass -File scripts/verify-site.ps1 -SiteRoot .`

Expected: FAIL because the old distance-derived implementation is still present.

- [ ] **Step 3: Implement the state machine**

Detect when the black canvas reaches full-screen entry, settle to its anchor with a bounded easing animation, arm only after the active gesture ends, consume one qualifying gesture per scene, support reverse traversal, and release toward the contact section only from scene four on a later gesture.

- [ ] **Step 4: Keep non-mobile and reduced-motion paths untrapped**

Remove all locking classes and listeners' active effects when the media query no longer matches or reduced motion is enabled.

- [ ] **Step 5: Run the complete static verifier**

Run: `powershell -ExecutionPolicy Bypass -File scripts/verify-site.ps1 -SiteRoot .`

Expected: `Static site verification passed.`

### Task 4: Validate mobile behavior in Microsoft Edge

**Files:**
- Test: `index.html`

**Interfaces:**
- Consumes: The completed mobile state machine and CSS composition.
- Produces: Evidence that entry, one-gesture-per-scene, reverse traversal, exit, vertical layout, and safe numbering work at target widths.

- [ ] **Step 1: Serve the site locally**

Run a local HTTP server from the version-six directory and open `index.html` in Microsoft Edge.

- [ ] **Step 2: Test the iPhone 14 Pro-sized viewport**

At `393×852`, perform a long flick from the tools section. Confirm that the page eases to scene one, does not skip, and requires three further independent gestures for scenes two through four plus one final gesture to reach contact.

- [ ] **Step 3: Test boundaries and reverse gestures**

Confirm a sub-threshold movement does not switch scenes, a long gesture switches only once, and downward gestures walk back one scene at a time before releasing to the tools section.

- [ ] **Step 4: Test responsive composition**

At `320×568`, `390×844`, and `430×932`, verify equal Chinese font sizes, no vertical clipping, readable English side annotations, complete scene numbers, and no horizontal overflow.

- [ ] **Step 5: Regression-check desktop and reduced motion**

At `1366×768`, confirm the original horizontal desktop MANIFESTO remains unchanged. Emulate reduced motion and confirm all four lines remain readable without gesture capture.
