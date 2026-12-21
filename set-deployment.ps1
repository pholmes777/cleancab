$ErrorActionPreference = 'Stop'

$manifestPath = Join-Path $PSScriptRoot 'manifest.json'
$indexPath = Join-Path $PSScriptRoot 'index.html'
$releaseDir = Join-Path $PSScriptRoot 'release'
$indexHtml = Get-Content -Raw -LiteralPath $indexPath
if ($indexHtml -notmatch 'Cleancab App Version:\s*([0-9]+\.[0-9]+)') {
    throw 'Could not find the CleanCab app version in index.html.'
}
$versionNumber = $Matches[1].Replace('.', '')
$archivePath = Join-Path $releaseDir "cleancab-$versionNumber.zip"

function Set-SiteManifest {
    param([Parameter(Mandatory = $true)][ValidateSet('Github', 'Scott')][string]$Site)

    $manifestText = Get-Content -Raw -LiteralPath $manifestPath
    if ($Site -eq 'Github') {
        $id = '/cleancab/'
        $startUrl = '/cleancab/index.html'
        $scope = '/cleancab/'
    } else {
        $id = '/'
        $startUrl = '/index.html'
        $scope = '/'
    }

    $manifestText = $manifestText -replace '"id"\s*:\s*"[^"]*"', ('"id": "' + $id + '"')
    $manifestText = $manifestText -replace '"start_url"\s*:\s*"[^"]*"', ('"start_url": "' + $startUrl + '"')
    $manifestText = $manifestText -replace '"scope"\s*:\s*"[^"]*"', ('"scope": "' + $scope + '"')
    Set-Content -LiteralPath $manifestPath -Value $manifestText -Encoding ascii -NoNewline
}
$packageItems = @(
    'serviceworker.js',
    'styleph.css',
    'app-images',
    'chart.umd.min.js',
    'cleancab.png',
    'fallback.html',
    'index.html',
    'manifest.json'
) | ForEach-Object { Join-Path $PSScriptRoot $_ }

try {
    Set-SiteManifest -Site 'Scott'
    New-Item -ItemType Directory -Path $releaseDir -Force | Out-Null
    Compress-Archive -LiteralPath $packageItems -DestinationPath $archivePath -Force
    Write-Host "Created Scott release package: $archivePath"
}
finally {
    Set-SiteManifest -Site 'Github'
    Write-Host 'Restored manifest.json to GitHub Pages settings.'
}

