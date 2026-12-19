SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Get the server itself
"$SCRIPT_DIR/deploy-release.sh" --repo "Inglobor/virtual-volumes-core" --asset "WW.VV.Hosting.Server.zip" --dest "/opt/WW.VirtualVolumes" --include-prerelease

# Get FUSE adapter
"$SCRIPT_DIR/deploy-release.sh" --repo "Inglobor/virtual-volumes-FUSE" --asset "WW.VV.Adapters.FUSE.zip" --dest "/opt/WW.VirtualVolumes/Plugins/Adapters/WW.VV.Adapters.FUSE" --include-prerelease
