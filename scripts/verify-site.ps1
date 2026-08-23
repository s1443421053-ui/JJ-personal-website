param(
  [Parameter(Mandatory = $true)] [string] $SiteRoot,
  [string] $SiteUrl = ''
)

$ErrorActionPreference = 'Stop'
$failures = [System.Collections.Generic.List[string]]::new()
$requiredFiles = @('index.html','project-yw.html','vibe.html','404.html','robots.txt','sitemap.xml','favicon.svg','images/jj-shirt-avatar-cutout.png')

foreach ($relativePath in $requiredFiles) {
  if (-not (Test-Path -LiteralPath (Join-Path $SiteRoot $relativePath))) {
    $failures.Add("Missing required file: $relativePath")
  }
}

$index = Get-Content -Raw -LiteralPath (Join-Path $SiteRoot 'index.html')
foreach ($requiredFragment in @('images/jj-shirt-avatar-cutout.png','探索 AI','更多可能','prefers-reduced-motion','meta name="description"','og:title')) {
  if ($index -notlike "*$requiredFragment*") {
    $failures.Add("Homepage missing: $requiredFragment")
  }
}

foreach ($forbiddenFragment in @('Landscape Designer','Vibe Coder</span>','jj-portrait-normalized','JJ — From Experience to Possibility','<div class="frame">')) {
  if ($index -like "*$forbiddenFragment*") {
    $failures.Add("Homepage retains restricted positioning copy: $forbiddenFragment")
  }
}

foreach ($requiredFragment in @(
  'class="avatar-figure"',
  'aria-label="播放头像动效"',
  'class="responsive-picture avatar-picture"',
  'images/responsive/jj-shirt-avatar-cutout-720.webp',
  'images/responsive/jj-shirt-avatar-cutout-1200.webp',
  'filter:drop-shadow(',
  'anim-avatar-pop',
  'Math.hypot(e.clientX-avatarGesture.x,e.clientY-avatarGesture.y)>8'
)) {
  if ($index -notlike "*$requiredFragment*") {
    $failures.Add("Homepage missing shirt-avatar implementation: $requiredFragment")
  }
}
if ($index -notlike '*#hero .hero-visual .st3{display:none!important}*') {
  $failures.Add('Homepage does not keep the Project Mindset sticker hidden on phones')
}
foreach ($requiredFragment in @(
  '>Hello！</span>',
  'transform:scale(1.15)',
  'transform-origin:left bottom',
  'justify-self:end;left:-14px',
  'transform:scale(1.1)',
  'transform-origin:right bottom',
  'top:clamp(-90px,calc(-221px + 9.1vw),-20px)',
  'left:clamp(-78px,calc(218px - 13vw),-10px)',
  '--avatar-align-y',
  'top:var(--avatar-align-y,0px)',
  'function alignHeroAvatarToActions()',
  'pictureRect.height*(52/1187)',
  'document.fonts.ready.then(scheduleHeroAvatarAlignment)'
)) {
  if ($index -notlike "*$requiredFragment*") {
    $failures.Add("Homepage missing avatar alignment refinement: $requiredFragment")
  }
}
if ($index -like '*#hero .avatar-picture{transform:scale(1.1);transform-origin:right bottom;-webkit-mask-image:*' -or
    $index -like '*#hero .avatar-picture{transform:scale(1.1);transform-origin:right bottom;mask-image:*') {
  $failures.Add('Homepage still fades the desktop avatar bottom edge')
}
if ($index -like '*>ENTJ</span>*') {
  $failures.Add('Homepage still displays the obsolete ENTJ portrait sticker copy')
}
foreach ($requiredFragment in @(
  '.hero-visual .st1:hover{transform:rotate(-8deg);animation:wobble .6s ease}',
  '.hero-visual .st3:hover{transform:rotate(-4deg);animation:wobble .6s ease}',
  '.hero-visual .st3.anim-wobble{animation:wobble .6s ease}',
  "document.querySelector('.st3').addEventListener('click',function(e){e.preventDefault();e.stopPropagation();replayElementAnimation(this,'anim-wobble')})"
)) {
  if ($index -notlike "*$requiredFragment*") {
    $failures.Add("Homepage missing unified Hero sticker wobble behavior: $requiredFragment")
  }
}
if ($index -like '*.hero-visual .sticker:hover{transform:translateY(-6px) rotate(-2deg) scale(1.08)*') {
  $failures.Add('Homepage still scales Hero stickers after hover')
}

foreach ($page in @('index.html','project-yw.html','vibe.html','404.html')) {
  $pagePath = Join-Path $SiteRoot $page
  if (-not (Test-Path -LiteralPath $pagePath)) { continue }
  $html = Get-Content -Raw -LiteralPath $pagePath
  if ($html -notmatch '<meta name="description"') {
    $failures.Add("$page has no description metadata")
  }
  if ($html -notmatch 'href="favicon.svg"') {
    $failures.Add("$page has no favicon reference")
  }
  foreach ($requiredFragment in @('meta name="color-scheme" content="light"','color-scheme:only light','-webkit-tap-highlight-color:transparent')) {
    if ($html -notlike "*$requiredFragment*") {
      $failures.Add("$page missing fixed-light or touch-highlight protection: $requiredFragment")
    }
  }
}

foreach ($requiredFragment in @('ui-icon-mail','class="ec-details"','bindTapFeedback','careerManualHold','scaleY:1','translate(-50%,-50%) rotate(45deg)')) {
  if ($index -notlike "*$requiredFragment*") {
    $failures.Add("Homepage missing mobile interaction repair: $requiredFragment")
  }
}

foreach ($requiredFragment in @(
  'class="responsive-picture"',
  'images/responsive/project/niaokan-720.webp',
  'decoding="async"',
  'initResponsiveImages',
  'rootMargin:''160% 0px''',
  'marqueeState',
  'Math.exp(-3.2*dt)',
  'aria-expanded',
  'mobile manifesto: vertical gesture-gated scenes',
  'height:calc(100svh + 240px)',
  'overflow:visible',
  'class="mani-scene-label" aria-hidden="true"',
  'class="mani-scene-number" aria-hidden="true"',
  'class="mani-translation" aria-hidden="true">I know how to design.',
  'class="mani-translation" aria-hidden="true">But I want more from my future.',
  'class="mani-translation" aria-hidden="true">More than design alone.',
  'class="mani-translation" aria-hidden="true">Let me explore what comes next.',
  'writing-mode:vertical-rl',
  '--mani-font-size',
  '--mani-content-offset:30px',
  'top:calc(50% + var(--mani-content-offset))',
  'clamp(13px,3.6vw,15px)',
  'class="mani-horizontal-punct">！</span>',
  '.mani-horizontal-punct{display:inline-block;transform:rotate(90deg)',
  'env(safe-area-inset-right)',
  'background:var(--ink)',
  'setManifestoScene',
  'settleManifestoEntry',
  'advanceManifesto',
  'releaseManifesto',
  'gestureThreshold=42',
  'wheelIdleDelay=180',
  'easeOutCubic',
  'is-entering',
  'is-locked',
  'is-releasing',
  'data-scene="4"',
  'class="copy-label"',
  'aria-busy'
)) {
  if ($index -notlike "*$requiredFragment*") {
    $failures.Add("Homepage missing second-round mobile repair: $requiredFragment")
  }
}
if (([regex]::Matches($index, 'class="mani-scene-copy"')).Count -ne 4) {
  $failures.Add('Homepage MANIFESTO does not contain exactly four bilingual scene wrappers')
}
foreach ($forbiddenManifestoFragment in @('height:420svh','Math.floor(progress*4)','Math.floor(distance/sceneStep)','sceneStep=','setManifestoPin')) {
  if ($index -like "*$forbiddenManifestoFragment*") {
    $failures.Add("Homepage retains obsolete MANIFESTO logic: $forbiddenManifestoFragment")
  }
}
if ($index -match '@keyframes\s+marquee' -or $index -match "animation\s*:\s*marquee") {
  $failures.Add('Homepage still contains the old CSS marquee animation')
}
if ($index -notmatch '(?s)\.fan \.responsive-picture img\{[^}]*width:100%;[^}]*height:auto;[^}]*aspect-ratio:1400/921') {
  $failures.Add('Homepage AI fan images do not preserve their natural landscape ratio')
}
if ($index -match '#works \.vibe-entry:hover \.fan img:nth-child') {
  $failures.Add('Homepage still targets fan image children instead of picture wrappers')
}
if ($index -notmatch '(?s)\.copy\.done\{[^}]*background:var\(--blue\);[^}]*color:#fff;[^}]*border-color:var\(--ink\)') {
  $failures.Add('Homepage copy success state does not retain the black border')
}

if ($index -notmatch '(?s)\.nav-mail\{[^}]*background:#fff;[^}]*color:var\(--ink\);[^}]*box-shadow:var\(--sh-sm\)') {
  $failures.Add('Homepage contact control does not use the approved white body and black hard shadow')
}
if ($index -notmatch '\.nav-mail \.ui-icon-mail\{width:18px;height:13px;stroke-width:2\.5\}') {
  $failures.Add('Homepage contact envelope does not match the menu mark visual bounds and line weight')
}
if ($index -notlike '*viewBox="0 0 18 13"*<rect x="1.4" y="1.4" width="15.2" height="10.2" rx="2.2"></rect>*') {
  $failures.Add('Homepage contact control is missing the approved rounded-envelope SVG geometry')
}
if ($index -match '(?s)\.nav-mail(?:\:hover)?\{[^}]*box-shadow:[^}]*var\(--yellow\)') {
  $failures.Add('Homepage contact control still uses a yellow shadow')
}

foreach ($page in @('index.html','project-yw.html','vibe.html')) {
  $html = Get-Content -Raw -LiteralPath (Join-Path $SiteRoot $page)
  foreach ($requiredFragment in @('prefers-reduced-motion', ':focus-visible', 'property="og:title"')) {
    if ($html -notlike "*$requiredFragment*") {
      $failures.Add("$page missing accessibility or social metadata: $requiredFragment")
    }
  }
}

foreach ($page in @('project-yw.html','vibe.html')) {
  $html = Get-Content -Raw -LiteralPath (Join-Path $SiteRoot $page)
  foreach ($requiredFragment in @('role="dialog"', 'aria-modal="true"', 'lb-close', 'class="ui-icon"', 'bindTapFeedback')) {
    if ($html -notlike "*$requiredFragment*") {
      $failures.Add("$page missing accessible image preview: $requiredFragment")
    }
  }
  if ($html -match '>\s*←') {
    $failures.Add("$page still uses a font-dependent back-arrow glyph")
  }
}

$project = Get-Content -Raw -LiteralPath (Join-Path $SiteRoot 'project-yw.html')
foreach ($anchor in @('id="role"','id="problem"','id="strategy"','id="outcome"')) {
  if ($project -notlike "*$anchor*") {
    $failures.Add("Project page missing case-study anchor: $anchor")
  }
}
foreach ($requiredFragment in @(
  'class="b title-highlight-line">景观设计方案',
  '<span class="title-line">产业与生活</span>',
  '<span class="title-line">快节奏人群</span>',
  'images/responsive/project/cover-720.webp',
  'data-full-src="images/responsive/project/cover-1200.webp"',
  'rootMargin:''160% 0px'''
)) {
  if ($project -notlike "*$requiredFragment*") {
    $failures.Add("Project page missing responsive media or title repair: $requiredFragment")
  }
}

$vibe = Get-Content -Raw -LiteralPath (Join-Path $SiteRoot 'vibe.html')
foreach ($requiredFragment in @('探索实验','不是职业标签','Vibe Coding 只是其中一个案例')) {
  if ($vibe -notlike "*$requiredFragment*") {
    $failures.Add("Exploration page missing: $requiredFragment")
  }
}
foreach ($requiredFragment in @(
  '<span class="title-line">探索 AI</span><mark class="hl-pink title-highlight-line">/ AI Explorations</mark>',
  'images/responsive/vibe-05-720.webp',
  'data-full-src="images/responsive/vibe-05-1200.webp"',
  'rootMargin:''160% 0px'''
)) {
  if ($vibe -notlike "*$requiredFragment*") {
    $failures.Add("AI gallery missing responsive media or title repair: $requiredFragment")
  }
}

$responsiveAssets = @(
  'images/responsive/jj-shirt-avatar-cutout-720.webp',
  'images/responsive/jj-shirt-avatar-cutout-1200.webp',
  'images/responsive/project/niaokan-720.webp',
  'images/responsive/project/cover-720.webp',
  'images/responsive/vibe-05-720.webp'
)
foreach ($asset in $responsiveAssets) {
  if (-not (Test-Path -LiteralPath (Join-Path $SiteRoot $asset))) {
    $failures.Add("Missing responsive WebP asset: $asset")
  }
}

$notFound = Get-Content -Raw -LiteralPath (Join-Path $SiteRoot '404.html')
if ($notFound -notlike '*class="ui-icon"*') {
  $failures.Add('404 page still lacks the shared SVG back icon')
}

$robots = Get-Content -Raw -LiteralPath (Join-Path $SiteRoot 'robots.txt')
if ($robots -notmatch '(?m)^User-agent: \*') {
  $failures.Add('robots.txt has no global user-agent rule')
}

foreach ($page in @('index.html','project-yw.html','vibe.html','404.html')) {
  $html = Get-Content -Raw -LiteralPath (Join-Path $SiteRoot $page)
  $references = [regex]::Matches($html, '(?:src|href|data-full-src)="([^"]+)"')
  foreach ($match in $references) {
    $reference = $match.Groups[1].Value
    if ($reference -match '^(https?:|#|mailto:|tel:|data:)') { continue }
    $referencePath = ($reference -split '#')[0]
    if (-not $referencePath) { continue }
    $target = Join-Path $SiteRoot $referencePath
    if (-not (Test-Path -LiteralPath $target)) {
      $failures.Add("$page has missing local reference: $reference")
    }
  }
  $srcSets = [regex]::Matches($html, 'srcset="([^"]+)"')
  foreach ($srcSet in $srcSets) {
    foreach ($candidate in ($srcSet.Groups[1].Value -split ',')) {
      $reference = (($candidate.Trim()) -split '\s+')[0]
      if (-not $reference -or $reference -match '^(https?:|data:)') { continue }
      if (-not (Test-Path -LiteralPath (Join-Path $SiteRoot $reference))) {
        $failures.Add("$page has missing srcset candidate: $reference")
      }
    }
  }
}

if ($SiteUrl) {
  $siteMap = Get-Content -Raw -LiteralPath (Join-Path $SiteRoot 'sitemap.xml')
  if ($siteMap -notlike "*$SiteUrl*") {
    $failures.Add('Sitemap does not contain the confirmed production URL')
  }
}

if ($failures.Count) {
  throw ($failures -join [Environment]::NewLine)
}

Write-Output 'Static site verification passed.'
