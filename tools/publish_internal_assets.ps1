[CmdletBinding()]
param(
  [Parameter(Position = 0)]
  [string[]] $Path,
  [string] $WorkerBase = $env:GAMEPLANET_WORKER_BASE,
  [string] $PagesProjectName = $env:GAMEPLANET_PAGES_PROJECT,
  [string] $PagesBaseUrl = $env:GAMEPLANET_PAGES_BASE_URL,
  [string] $PagesBranch = $env:GAMEPLANET_PAGES_BRANCH
)

$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($WorkerBase)) {
  $WorkerBase = 'https://gameplanet-agora-token.oussamma6767.workers.dev'
}
if ([string]::IsNullOrWhiteSpace($PagesProjectName)) {
  $PagesProjectName = 'gameplanet-internal-assets'
}
if ([string]::IsNullOrWhiteSpace($PagesBaseUrl)) {
  $PagesBaseUrl = "https://$PagesProjectName.pages.dev"
}
if ([string]::IsNullOrWhiteSpace($PagesBranch)) {
  $PagesBranch = 'production'
}
$WorkerBase = $WorkerBase.TrimEnd('/')
$PagesBaseUrl = $PagesBaseUrl.TrimEnd('/')
$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$AudioRoot = Join-Path $ProjectRoot 'assets\audio'
$PagesRoot = Join-Path $PSScriptRoot '.pages-assets'

if (-not (Test-Path $AudioRoot -PathType Container)) {
  throw 'The assets/audio directory was not found.'
}

$SupportedFiles = @(Get-ChildItem $AudioRoot -File -Recurse | Where-Object {
  $_.Extension.ToLowerInvariant() -in @('.mp3', '.wav', '.ogg', '.m4a', '.png', '.jpg', '.jpeg', '.webp')
})
if ($SupportedFiles.Count -eq 0) {
  throw 'No supported asset files were found.'
}

if ($Path -and $Path.Count -gt 0) {
  foreach ($Item in $Path) {
    $Resolved = Resolve-Path (Join-Path $ProjectRoot $Item) -ErrorAction Stop
    if (-not (Test-Path $Resolved -PathType Leaf)) {
      throw "The selected asset does not exist: $Item"
    }
  }
}

$AdminToken = $env:MAINTENANCE_ADMIN_TOKEN
if ([string]::IsNullOrWhiteSpace($AdminToken)) {
  $AdminToken = [System.Net.NetworkCredential]::new('', (Read-Host 'Enter MAINTENANCE_ADMIN_TOKEN' -AsSecureString)).Password
}
$Headers = @{ Authorization = "Bearer $AdminToken" }

if (Test-Path $PagesRoot) {
  Remove-Item $PagesRoot -Recurse -Force
}
New-Item $PagesRoot -ItemType Directory -Force | Out-Null
# Pages needs a concrete static site root; this file is not included in the asset manifest.
@'
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>GamePlanet Internal Assets</title></head><body>GamePlanet internal assets.</body></html>
'@ | Set-Content (Join-Path $PagesRoot 'index.html') -Encoding utf8
$PagesAssetRoot = Join-Path $PagesRoot 'assets'
$PagesAudioRoot = Join-Path $PagesAssetRoot 'audio'
New-Item $PagesAudioRoot -ItemType Directory -Force | Out-Null
# Preserve the manifest paths: assets/audio/<subfolders>/<file>.
Copy-Item (Join-Path $AudioRoot '*') $PagesAudioRoot -Recurse -Force

$ManifestFiles = @(
  foreach ($File in $SupportedFiles) {
    $RelativePath = $File.FullName.Substring($ProjectRoot.Length).TrimStart('\', '/').Replace('\', '/')
    if (-not $RelativePath.StartsWith('assets/')) {
      throw "The file is outside assets/: $RelativePath"
    }
    $Hash = (Get-FileHash $File.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    $Size = [int64]$File.Length
    [pscustomobject]@{
      path = $RelativePath
      url = "$PagesBaseUrl/$RelativePath"
      sha256 = $Hash
      size = $Size
    }
  }
)

Write-Host "Deploying assets to Pages project $PagesProjectName (branch $PagesBranch) ..."

$WorkerRoot = Join-Path $ProjectRoot 'agora_token_worker'
Push-Location $WorkerRoot
try {
  npx wrangler pages deploy $PagesRoot --project-name $PagesProjectName --branch $PagesBranch
} finally {
  Pop-Location
}

Write-Host 'Validating deployed asset URLs before updating the Worker manifest ...'
$ValidationFailures = @(
  foreach ($File in $ManifestFiles) {
    try {
      $Check = Invoke-WebRequest -Uri $File.url -Method Get -UseBasicParsing -TimeoutSec 30
      if ($Check.StatusCode -ne 200 -or $Check.RawContentLength -ne $File.size) {
        "{0}: HTTP {1}, size {2}, expected {3}" -f $File.path, $Check.StatusCode, $Check.RawContentLength, $File.size
      }
    } catch {
      "{0}: request failed" -f $File.path
    }
  }
)
if ($ValidationFailures.Count -gt 0) {
  Write-Error ('Pages validation failed for {0} file(s). The Worker manifest was not changed.' -f $ValidationFailures.Count)
  $ValidationFailures | Select-Object -First 10 | ForEach-Object { Write-Error $_ }
  exit 1
}

$Current = Invoke-RestMethod `
  -Method Get `
  -Uri "$WorkerBase/v1/app/assets-manifest"
$CurrentFiles = @($Current.files | ForEach-Object {
  "$($_.path)|$($_.url)|$($_.sha256)|$($_.size)"
} | Sort-Object)
$NextFiles = @($ManifestFiles | ForEach-Object {
  "$($_.path)|$($_.url)|$($_.sha256)|$($_.size)"
} | Sort-Object)
if ($CurrentFiles.Count -eq $NextFiles.Count -and
    (($CurrentFiles -join "`n") -eq ($NextFiles -join "`n"))) {
  Remove-Item $PagesRoot -Recurse -Force
  Write-Host "Internal assets are unchanged; manifest remains $($Current.version)." -ForegroundColor Green
  exit 0
}
$CurrentNumber = 0
if ($Current.version -match '^assets-(\d+)$') {
  $CurrentNumber = [int]$Matches[1]
}
$NextVersion = "assets-$($CurrentNumber + 1)"
$Manifest = @{
  version = $NextVersion
  files = @($ManifestFiles)
} | ConvertTo-Json -Depth 8

Write-Host "Sending manifest $NextVersion ..."
Invoke-RestMethod `
  -Method Post `
  -Uri "$WorkerBase/v1/admin/assets" `
  -Headers $Headers `
  -ContentType 'application/json' `
  -Body $Manifest | ConvertTo-Json -Depth 8

Remove-Item $PagesRoot -Recurse -Force
Write-Host "Internal assets published through Pages: $NextVersion" -ForegroundColor Green
