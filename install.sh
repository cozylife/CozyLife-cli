#!/usr/bin/env bash
# Install the bundled CozyLife executable for Linux or macOS into a user directory.
# Validate the staged executable before replacing an existing installation.
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: bash install.sh [--install-dir DIRECTORY] [--help]

Install the executable bundled beside this script as "cozylife".
The default directory is $HOME/.local/bin. No administrator access is needed.
The script does not initialize an account or edit shell startup files.
EOF
}

fail() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

# Resolve paths from the script so installation also works from another directory.
install_dir=''
while [[ $# -gt 0 ]]; do
    case "$1" in
        --install-dir)
            [[ $# -ge 2 && -n "$2" && "$2" != --* ]] || fail '--install-dir requires a directory.'
            install_dir="$2"
            shift 2
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *) fail "Unknown option: $1 (see --help)." ;;
    esac
done

if [[ -z "$install_dir" ]]; then
    [[ -n "${HOME:-}" ]] || fail 'HOME is not set. Specify --install-dir.'
    install_dir="$HOME/.local/bin"
fi

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
system="$(uname -s)"
machine="$(uname -m)"
case "$system" in
    Linux) platform=linux ;;
    Darwin)
        platform=darwin
        # Rosetta reports x86_64; select the native executable on Apple Silicon.
        if [[ "$machine" == x86_64 ]] && [[ "$(sysctl -in sysctl.proc_translated 2>/dev/null || true)" == 1 ]]; then
            machine=arm64
        fi
        ;;
    *) fail "Unsupported operating system: $system. On Windows, use install.ps1." ;;
esac

case "$platform:$machine" in
    linux:x86_64|linux:amd64|darwin:x86_64) architecture=amd64 ;;
    linux:aarch64|linux:arm64|darwin:arm64) architecture=arm64 ;;
    linux:i386|linux:i486|linux:i586|linux:i686) architecture=386 ;;
    linux:armv7l|linux:armv8l) architecture=arm ;;
    *) fail "Unsupported processor architecture: $system/$machine." ;;
esac

source_file="$script_dir/${platform}-${architecture}_cli"
[[ -f "$source_file" ]] || fail "Missing executable: $source_file. Download it beside install.sh."
mkdir -p -- "$install_dir"
install_dir="$(cd -- "$install_dir" && pwd -P)"
destination="$install_dir/cozylife"
[[ ! -d "$destination" && ! -L "$destination" ]] || fail "Installation target is a directory or symbolic link: $destination"

# A temporary file in the destination directory keeps failed checks from replacing the old program.
temporary_file="$(mktemp "$install_dir/.cozylife.XXXXXX")"
trap 'rm -f -- "$temporary_file"' EXIT
trap 'exit 1' HUP INT TERM
cp -- "$source_file" "$temporary_file"
chmod 755 "$temporary_file"
"$temporary_file" version || fail 'The bundled executable could not run; the existing installation was not replaced.'
mv -f -- "$temporary_file" "$destination"

printf '\nInstalled: %s\n' "$destination"
printf 'Add the directory to PATH for this terminal (and your shell startup file to persist it):\n'
printf "  export PATH=%q:\"\$PATH\"\n" "$install_dir"
printf '\nInitialize your account using the installed executable:\n'
printf "  export CL_AUTH_CODE='your_auth_code'\n"
printf '  %q init\n' "$destination"
printf '  unset CL_AUTH_CODE\n'
