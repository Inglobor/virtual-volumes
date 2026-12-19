param(
    [Parameter(Mandatory = $true)]
    [string] $Path
)

$ErrorActionPreference = "Stop"

# Get the server itself
$deployParams = @{
    Repo            = "Inglobor/virtual-volumes-core"
    Release         = "latest"
    AssetName       = "WW.VV.Hosting.Server.zip"
    DestinationPath = $Path
	IncludePrerelease = $true
}

& (Join-Path $PSScriptRoot "DowloadFromRelease.ps1") @deployParams

# Get WinFSP adapter
$deployParams = @{
    Repo            = "Inglobor/virtual-volumes-WinFSP"
    Release         = "latest"
    AssetName       = "WW.VV.Adapters.WinFSP.zip"
    DestinationPath = $Path + "\Plugins\Adapters\WW.VV.Adapters.WinFSP"
	IncludePrerelease = $true
}

& (Join-Path $PSScriptRoot "DowloadFromRelease.ps1") @deployParams
