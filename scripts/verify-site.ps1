param(
  [Parameter(Mandatory = $true)] [string] $SiteRoot,
  [string] $SiteUrl = ''
)

$ErrorActionPreference = 'Stop'
$failures = [System.Collections.Generic.List[string]]::new()
$requiredFiles = @('index.html','project-yw.html','vibe.html','404.html','robots.txt','sitemap.xml','favicon.svg','images/jj-portrait-normalized.jpg')

foreach ($relativePath in $requiredFiles) {
  if (-not (Test-Path -LiteralPath (Join-Path $SiteRoot $relativePath))) {
    $failures.Add("Missing required file: $relativePath")
  }
}

$index = Get-Content -Raw -LiteralPath (Join-Path $SiteRoot 'index.html')
foreach ($requiredFragment in @('images/jj-portrait-normalized.jpg','探索 AI','更多可能','prefers-reduced-motion','meta name="description"','og:title')) {
  if ($index -notlike "*$requiredFragment*") {
    $failures.Add("Homepage missing: $requiredFragment")
  }
}

foreach ($forbiddenFragment in @('Landscape Designer','Vibe Coder</span>')) {
  if ($index -like "*$forbiddenFragment*") {
    $failures.Add("Homepage retains restricted positioning copy: $forbiddenFragment")
  }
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

$vibe = Get-Content -Raw -LiteralPath (Join-Path $SiteRoot 'vibe.html')
foreach ($requiredFragment in @('探索实验','不是职业标签','Vibe Coding 只是其中一个案例')) {
  if ($vibe -notlike "*$requiredFragment*") {
    $failures.Add("Exploration page missing: $requiredFragment")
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
  $references = [regex]::Matches($html, '(?:src|href)="([^"]+)"')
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
