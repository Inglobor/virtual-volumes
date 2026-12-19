#!/usr/bin/env bash
set -euo pipefail

REPO=""
RELEASE="latest"
ASSET_NAME=""
DEST_PATH=""
INCLUDE_PRERELEASE=false

usage() {
    cat <<EOF
Usage: $(basename "$0") --repo <owner/repo> --asset <name.zip> --dest <path> [--release <tag|latest>] [--include-prerelease]
EOF
    exit 1
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --repo)
            REPO="$2"
            shift 2
            ;;
        --release)
            RELEASE="$2"
            shift 2
            ;;
        --asset)
            ASSET_NAME="$2"
            shift 2
            ;;
        --dest)
            DEST_PATH="$2"
            shift 2
            ;;
        --include-prerelease)
            INCLUDE_PRERELEASE=true
            shift
            ;;
        -h|--help)
            usage
            ;;
        *)
            echo "Unknown option: $1" >&2
            usage
            ;;
    esac
done

if [[ -z "$REPO" || -z "$ASSET_NAME" || -z "$DEST_PATH" ]]; then
    echo "Error: --repo, --asset, and --dest are required." >&2
    usage
fi

if ! command -v gh >/dev/null 2>&1; then
    echo "Error: 'gh' CLI is not installed." >&2
    exit 1
fi

if ! command -v unzip >/dev/null 2>&1; then
    echo "Error: 'unzip' is not installed." >&2
    exit 1
fi

# Resolve newest published release (including prereleases) when requested
if [[ "$RELEASE" == "latest" && "$INCLUDE_PRERELEASE" == true ]]; then
    RESOLVED_TAG=$(gh release list \
        --repo "$REPO" \
        --exclude-drafts \
        --limit 1 \
        --json tagName \
        --jq '.[0].tagName')

    if [[ -z "$RESOLVED_TAG" ]]; then
        echo "Error: No published releases or prereleases found in '$REPO'." >&2
        exit 1
    fi
    RELEASE="$RESOLVED_TAG"
fi

# Create isolated temp directory (portable across Linux & macOS) and clean up on exit
TEMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/gh-release.XXXXXX")
trap 'rm -rf "$TEMP_DIR"' EXIT

GH_ARGS=(release download)
if [[ "$RELEASE" != "latest" ]]; then
    GH_ARGS+=("$RELEASE")
fi
GH_ARGS+=(
    --repo "$REPO"
    --pattern "$ASSET_NAME"
    --dir "$TEMP_DIR"
)

echo "Downloading '$ASSET_NAME' ($RELEASE) from '$REPO'..."
gh "${GH_ARGS[@]}"

DOWNLOADED_FILE=$(find "$TEMP_DIR" -maxdepth 1 -type f -name "$ASSET_NAME" | head -n 1)
if [[ -z "$DOWNLOADED_FILE" ]]; then
    echo "Error: Asset '$ASSET_NAME' was not found after download." >&2
    exit 1
fi

mkdir -p "$DEST_PATH"

echo "Extracting '$(basename "$DOWNLOADED_FILE")' to '$DEST_PATH'..."
unzip -o -q "$DOWNLOADED_FILE" -d "$DEST_PATH"

echo "Deploy complete."
