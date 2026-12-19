param(
    [Parameter(Mandatory = $true)]
    [string]$Repo,          # e.g., "owner/repo"

    [string]$Release = "latest",  # "latest" or a specific tag like "v1.2.0"

    [Parameter(Mandatory = $true)]
    [string]$AssetName,     # e.g., "x.zip"

    [Parameter(Mandatory = $true)]
    [string]$DestinationPath,

    [switch]$IncludePrerelease
)

$ErrorActionPreference = "Stop"

# Resolve the newest published release tag (including prereleases) when -IncludePrerelease is set
if ($Release -eq "latest" -and $IncludePrerelease) {
    $resolvedTag = (gh release list `
        --repo $Repo `
        --exclude-drafts `
        --limit 1 `
        --json tagName `
        --jq ".[0].tagName").Trim()

    if ($LASTEXITCODE -ne 0 -or -not $resolvedTag) {
        throw "No published releases or prereleases found in '$Repo'."
    }
    $Release = $resolvedTag
}

$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("gh-release-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path $tempDir | Out-Null

try {
    $ghArgs = @("release", "download")
    if ($Release -ne "latest") {
        $ghArgs += $Release
    }
    $ghArgs += @(
        "--repo", $Repo,
        "--pattern", $AssetName,
        "--dir", $tempDir
    )

    Write-Host "Downloading '$AssetName' ($Release) from '$Repo'..."
    & gh @ghArgs
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to download '$AssetName' from '$Repo' (release: $Release)."
    }

    $downloadedFile = Get-ChildItem -Path $tempDir -Filter $AssetName | Select-Object -First 1
    if (-not $downloadedFile) {
        throw "Asset '$AssetName' was not found after download."
    }

    New-Item -ItemType Directory -Force -Path $DestinationPath | Out-Null

    Write-Host "Extracting '$($downloadedFile.Name)' to '$DestinationPath'..."
    Expand-Archive -Path $downloadedFile.FullName -DestinationPath $DestinationPath -Force

    Write-Host "Deploy complete."
}
finally {
    if (Test-Path $tempDir) {
        Remove-Item -Path $tempDir -Recurse -Force
    }
}
