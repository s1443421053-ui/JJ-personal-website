# Navigation Mail Button Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Redesign the homepage contact control as a white, black-outlined envelope button that is visually aligned with the adjacent menu button.

**Architecture:** Keep the existing semantic anchor and shared SVG icon system. Change only the homepage navigation component CSS and SVG geometry, then protect the agreed visual contract with the existing PowerShell static verifier.

**Tech Stack:** Static HTML, CSS, inline SVG, PowerShell verification, Microsoft Edge.

## Global Constraints

- Modify files only inside `E:\Desktop\个人网站设计\2026-08-22-JJ个人网站（版本号：6）`.
- Do not add dependencies, change page copy, anchors, routes, or public JavaScript APIs.
- The contact button uses a white body, black icon, 3px black border, and the same 4px black hard shadow as the menu button.
- The envelope visible bounds are approximately 18px wide by 13px high, matching the adjacent `=` menu mark's 18px width and approximately 12.5px total height.
- Preserve `aria-label="联系我"`, `aria-hidden="true"`, and `focusable="false"`.
- The directory is not a Git repository, so there is no commit step.

---

### Task 1: Align the contact control with the menu control

**Files:**
- Modify: `scripts/verify-site.ps1`
- Modify: `index.html`

**Interfaces:**
- Consumes: Existing `.nav-mail`, `.ui-icon`, `#burger`, `--bd`, and `--sh-sm` CSS contracts.
- Produces: A white `.nav-mail` component with black hard shadow and an 18px by 13px rounded-envelope SVG.

- [x] **Step 1: Add failing static assertions**

Add regex checks requiring a white `.nav-mail`, black foreground, shared black shadow, rounded SVG envelope geometry, and no yellow contact-button shadow.

- [x] **Step 2: Run the verifier and confirm it fails**

Run:

```powershell
pwsh -File .\scripts\verify-site.ps1 -SiteRoot .
```

Expected: failure reporting the old black body, yellow shadow, or missing rounded-envelope geometry.

- [x] **Step 3: Implement the approved component design**

Update `.nav-mail` to `background:#fff`, `color:var(--ink)`, and `box-shadow:var(--sh-sm)`. Give the mail SVG explicit `18px` by `13px` visual geometry with `2.5px` rounded black strokes, and replace the square path with a rounded rectangle plus flap. Align hover and active shadow compression with the adjacent menu control while keeping coarse-pointer hover non-sticky.

- [x] **Step 4: Run static verification**

Run:

```powershell
pwsh -File .\scripts\verify-site.ps1 -SiteRoot .
```

Expected: `Static site verification passed.`

- [ ] **Step 5: Validate in Microsoft Edge**

Open `index.html` at 369px and 1366px viewport widths. Confirm that the envelope and `=` marks have matching visible width, nearly matching visible height, matching black line weight, matching border/radius/shadow language, no clipped strokes, and a visible keyboard focus indicator.

Execution note: automated Edge control could identify the user's open local tab, but Edge's browser security policy blocked attaching to or opening the `file:///` page. Final visible acceptance therefore requires a normal refresh in the already-open Edge tab; no alternate browser or policy workaround was used.
