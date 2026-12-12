#!/bin/bash
# PetScape one-line installer for macOS 14+.
#
#   curl -fsSL https://raw.githubusercontent.com/danielcbdev/petscape/main/scripts/install.sh | bash
#
# Downloads the latest (or a chosen) GitHub release ZIP, verifies its SHA-256 against the
# release's SHA256SUMS and the app's ad-hoc code signature, installs PetScape.app and opens it.
# It never uses sudo, never changes system security settings and never removes or edits
# extended attributes. Files fetched by curl are not marked as browser downloads, so macOS does
# not show its first-open notarization prompt: running this script means you trust this
# project's GitHub releases.

usage() {
    cat <<'EOF'
Usage: install.sh [options]
  (piped:  curl -fsSL https://raw.githubusercontent.com/danielcbdev/petscape/main/scripts/install.sh | bash -s -- [options])

  --version X.Y.Z   install a specific release instead of the latest
  --dir PATH        install into PATH (default: an existing install, else /Applications if
                    writable, else ~/Applications)
  --no-launch       do not open PetScape after installing
  --uninstall       quit and remove PetScape.app (settings and installed packs are kept)
  -h, --help        show this help
EOF
}

# Everything runs inside main so a partially downloaded script never executes.
main() {
    set -euo pipefail

    local releases_url="${PETSCAPE_RELEASES_URL:-https://github.com/danielcbdev/petscape/releases}"
    local bundle_id="io.github.danielcbdev.petscape"
    local app_name="PetScape.app"
    local version="" install_dir="" launch=1 action="install"

    while [ $# -gt 0 ]; do
        case "$1" in
            --version) [ $# -ge 2 ] || die "--version needs a value"; version="${2#v}"; shift 2 ;;
            --dir) [ $# -ge 2 ] || die "--dir needs a value"; install_dir="$2"; shift 2 ;;
            --no-launch) launch=0; shift ;;
            --uninstall) action="uninstall"; shift ;;
            -h|--help) usage; return 0 ;;
            *) die "unknown option: $1 (see --help)" ;;
        esac
    done

    [ "$(uname -s)" = "Darwin" ] || die "PetScape runs on macOS only."
    local os_version os_major
    os_version="$(sw_vers -productVersion)"
    os_major="${os_version%%.*}"
    [ "$os_major" -ge 14 ] 2>/dev/null || die "PetScape needs macOS 14 or later (found $os_version)."

    case "$releases_url" in
        https://*) ;;
        *) die "release URL must use https: $releases_url" ;;
    esac

    if [ -z "$install_dir" ]; then
        if [ -d "/Applications/$app_name" ]; then
            install_dir="/Applications"
        elif [ -d "$HOME/Applications/$app_name" ]; then
            install_dir="$HOME/Applications"
        elif [ -w /Applications ]; then
            install_dir="/Applications"
        else
            install_dir="$HOME/Applications"
        fi
    fi
    local target="$install_dir/$app_name"

    if [ "$action" = "uninstall" ]; then
        uninstall "$target" "$bundle_id"
        return 0
    fi

    if [ -z "$version" ]; then
        say "Finding the latest PetScape release..."
        local latest
        latest="$(fetch_effective_url "$releases_url/latest")"
        version="${latest##*/tag/v}"
        [ "$version" != "$latest" ] || die "could not determine the latest release from $latest"
    fi
    printf '%s' "$version" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' || die "invalid version: $version"

    local work
    work="$(mktemp -d "${TMPDIR:-/tmp}/petscape-install.XXXXXX")"
    # shellcheck disable=SC2064  # expand now: $work is local to main
    trap "rm -rf '$work'" EXIT

    local base="$releases_url/download/v$version"
    say "Downloading PetScape $version..."
    fetch "$base/SHA256SUMS" "$work/SHA256SUMS"
    local zip_line zip_name
    zip_line="$(grep -E "^[0-9a-f]{64}  PetScape-$version-[0-9]+-universal\.zip$" "$work/SHA256SUMS" | head -n 1 || true)"
    [ -n "$zip_line" ] || die "release v$version has no universal ZIP in SHA256SUMS"
    zip_name="${zip_line#*  }"
    fetch "$base/$zip_name" "$work/$zip_name"

    say "Verifying checksum..."
    (cd "$work" && printf '%s\n' "$zip_line" | shasum -a 256 -c - >/dev/null 2>&1) \
        || die "checksum mismatch for $zip_name; nothing was installed"

    say "Verifying app signature..."
    mkdir "$work/unpacked"
    ditto -x -k "$work/$zip_name" "$work/unpacked" || die "could not extract $zip_name"
    local new_app
    new_app="$(find "$work/unpacked" -maxdepth 2 -name "$app_name" -type d | head -n 1)"
    [ -n "$new_app" ] || die "$app_name not found in $zip_name"
    local found_id
    found_id="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$new_app/Contents/Info.plist" 2>/dev/null || true)"
    [ "$found_id" = "$bundle_id" ] || die "unexpected bundle identifier: ${found_id:-missing}"
    codesign --verify --deep --strict "$new_app" 2>/dev/null \
        || die "code signature check failed; nothing was installed"

    mkdir -p "$install_dir" 2>/dev/null || true
    [ -d "$install_dir" ] && [ -w "$install_dir" ] \
        || die "cannot write to $install_dir (try: --dir \"\$HOME/Applications\")"
    quit_running

    local backup=""
    if [ -e "$target" ]; then
        backup="$work/previous-$app_name"
        mv "$target" "$backup" || die "could not replace $target"
    fi
    if ! ditto "$new_app" "$target"; then
        rm -rf "$target"
        [ -z "$backup" ] || mv "$backup" "$target"
        die "could not copy $app_name into $install_dir; the previous version was kept"
    fi

    say "Installed PetScape $version in $install_dir."
    if [ "$launch" -eq 1 ]; then
        open "$target"
        say "PetScape is running: look for the paw icon in the menu bar (there is no Dock icon)."
    fi
}

uninstall() {
    local target="$1" bundle_id="$2"
    [ -d "$target" ] || die "PetScape is not installed at $target (use --dir to point elsewhere)"
    quit_running
    rm -rf "$target"
    say "Removed $target."
    say "Your settings and installed character packs were kept. To delete them too, run:"
    say "  defaults delete $bundle_id"
    say "  rm -rf \"\$HOME/Library/Application Support/PetScape\""
}

quit_running() {
    pgrep -x PetScape >/dev/null || return 0
    say "Quitting the running PetScape..."
    pkill -x PetScape || true
    local i
    for i in 1 2 3 4 5 6 7 8 9 10; do
        pgrep -x PetScape >/dev/null || return 0
        sleep 0.5
    done
    die "PetScape is still running; quit it from the menu bar paw and run this again"
}

fetch() {
    curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
        --retry 2 --output "$2" "$1" || die "download failed: $1"
}

fetch_effective_url() {
    curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
        --retry 2 --head --output /dev/null --write-out '%{url_effective}' "$1" \
        || die "could not reach $1"
}

say() { printf '%s\n' "$*"; }
die() { printf 'PetScape installer: %s\n' "$*" >&2; exit 1; }

main "$@"
