# Mobile MANIFESTO Visual Refinements Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Remove the mobile MANIFESTO title collision, make the English side annotation readable, and render the fourth-scene exclamation mark horizontally.

**Architecture:** Keep the existing gesture state machine unchanged. Add one shared mobile content offset for the Chinese line and English translation, increase the translation type scale, and wrap only the final full-width exclamation mark in a dedicated presentation class. Extend the static verifier and validate geometric separation in Microsoft Edge.

**Tech Stack:** Static HTML, CSS, PowerShell verification, Microsoft Edge responsive testing.

## Global Constraints

- Modify only the mobile MANIFESTO presentation and its static verifier.
- Keep all Chinese and English copy unchanged.
- Keep desktop MANIFESTO and the gesture state machine unchanged.
- Preserve equal Chinese font sizing across all four scenes.
- The workspace is not a Git repository, so no commit steps are included.

---

### Task 1: Add failing visual-contract checks

**Files:**
- Modify: `scripts/verify-site.ps1`

**Interfaces:**
- Consumes: `index.html` source text.
- Produces: Static assertions for `--mani-content-offset`, the `13–15px` English scale, and `.mani-horizontal-punct`.

- [ ] **Step 1: Require the new visual contract**

Add required fragments for `--mani-content-offset:30px`, `clamp(13px,3.6vw,15px)`, `class="mani-horizontal-punct"`, and `rotate(90deg)` on the punctuation rule.

- [ ] **Step 2: Run the verifier and confirm failure**

Run: `pwsh -NoProfile -File scripts/verify-site.ps1 -SiteRoot .`

Expected: FAIL because the offset, larger annotation, and punctuation wrapper do not exist.

### Task 2: Implement the mobile typography refinements

**Files:**
- Modify: `index.html:1307-1334`
- Modify: `index.html:1676`

**Interfaces:**
- Consumes: Existing `.mani-line`, `.mani-translation`, `.mani-scene-label`, and `--mani-font-size` styles.
- Produces: Shared `--mani-content-offset`, readable translation sizing, and `.mani-horizontal-punct`.

- [ ] **Step 1: Reserve the title safety zone**

Set `--mani-content-offset:30px` on the mobile MANIFESTO and use `top:calc(50% + var(--mani-content-offset))` for both `.mani-line` and `.mani-translation` so the four scenes stay aligned.

- [ ] **Step 2: Increase English annotation readability**

Change the translation font to `700 clamp(13px,3.6vw,15px)/1.05 var(--sans-en)`, reduce letter spacing to `.1em`, and retain the existing rotated side-note placement.

- [ ] **Step 3: Rotate only the final punctuation**

Wrap the final `！` in `<span class="mani-horizontal-punct">！</span>` and apply an inline-block `rotate(90deg)` transformation inside the mobile vertical line. Reset the transformation in reduced-motion static horizontal layout.

- [ ] **Step 4: Run the verifier**

Run: `pwsh -NoProfile -File scripts/verify-site.ps1 -SiteRoot .`

Expected: `Static site verification passed.`

### Task 3: Validate geometry in Microsoft Edge

**Files:**
- Test: `index.html`

**Interfaces:**
- Consumes: Completed mobile CSS and markup.
- Produces: Browser evidence for non-overlap, readable English, horizontal punctuation, and desktop preservation.

- [ ] **Step 1: Test mobile widths**

At `320×568`, `390×844`, and `430×932`, confirm the scene label and current Chinese line bounding rectangles do not intersect and the page has no horizontal overflow.

- [ ] **Step 2: Inspect the fourth scene**

Confirm the English annotation computes to at least `13px` and the punctuation node has a 90-degree transform without changing the rest of the Chinese line.

- [ ] **Step 3: Regress desktop and interactions**

At `1366×768`, confirm `.mani-horizontal-punct` has no desktop transform, the original desktop quote remains visible, and scene navigation still follows the existing gesture state machine.
