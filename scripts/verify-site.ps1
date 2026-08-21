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
  foreach ($requiredFragment in @('role="dialog"', 'aria-modal="true"', 'lb-close')) {
    if ($html -notlike "*$requiredFragment*") {
      $failures.Add("$page missing accessible image preview: $requiredFragment")
    }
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
