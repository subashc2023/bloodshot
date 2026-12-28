#!/usr/bin/env bash
# One user command. Preserve the signed application beside the dispatcher.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd -P)
bin=${BLOODSHOT_BIN_DIR:-"$HOME/.local/bin"}
mkdir -p "$bin"
bin=$(cd "$bin" && pwd -P)
exe="$bin/bloodshot"
saved="$bin/.bloodshot-standalone"
alias_path="$bin/bloodshot-film"
marker='# Bloodshot local authoring dispatcher'
managed() {
    [[ -f "$1" && ! -L "$1" ]] && head -c 100 "$1" | grep -aFxq "$marker"
}
case "${1:-install}" in
    --restore)
        if ! managed "$exe"; then echo "No managed launcher at $exe" >&2; exit 1; fi
        if [[ -x "$saved" && ! -L "$saved" ]]; then mv -f "$saved" "$exe"; else unlink "$exe"; fi
        if [[ -L "$alias_path" && $(readlink "$alias_path") == bloodshot ]]; then
            unlink "$alias_path"
            printf '#!/bin/bash\nexec "%s/scripts/bloodshot" "$@"\n' "$root" >"$alias_path"
            chmod 755 "$alias_path"
        fi
        echo "Removed the local authoring dispatcher."
        exit 0 ;;
    install) ;;
    *) echo "Usage: $0 [--restore]" >&2; exit 2 ;;
esac
[[ -x "$root/scripts/bloodshot" ]] || exit 1
tmp=$(mktemp "$bin/.bloodshot-launch.XXXXXXXX")
trap 'if [[ -f "$tmp" ]]; then unlink "$tmp"; fi' EXIT
{
    printf '#!/usr/bin/env bash\n%s\nset -euo pipefail\n' "$marker"
    printf 'root=%q\n' "$root"
    cat <<'LAUNCH'
bin=$(cd "$(dirname "$0")" && pwd -P)
signed="$bin/.bloodshot-standalone"
tool="$root/scripts/bloodshot"
if [[ -x "$signed" && ! -L "$signed" ]]; then
    case "${1:-}" in
        help|--help|-h)
            "$signed" --help
            printf '\nFilm authoring\n  bloodshot preview ./film.blood --at f90\n  bloodshot verify ./film.blood\n  bloodshot frame ./film.blood f90 still.png\n  bloodshot render ./film.blood movie.mp4\n  bloodshot qa --video movie.mp4 --embedded-audio --json\n  bloodshot authoring-help\n'
            exit 0 ;;
        build|preview|verify|params|inspect|frame|scout|proof|strip|beats|golden|render|qa|list|catalog|load|edit|lint|frames|lab|diff|review|flow|state-diff|test|dag|static|check|pictures|setup|warmup|sync|authoring-help|still) ;;
        *)
            if [[ ! -x "$bin/scripts/bloodshot" && -x "$tool" ]]; then export BLOODSHOT_WRAPPER="${BLOODSHOT_WRAPPER:-$tool}"; fi
            exec "$signed" "$@" ;;
    esac
fi
case "${1:-}" in
    authoring-help) shift; set -- help "$@" ;;
    still) shift; set -- frame "$@" ;;
esac
if [[ ! -x "$tool" ]]; then echo "Missing Bloodshot source launcher at $tool" >&2; exit 1; fi
exec "$tool" "$@"
LAUNCH
} >"$tmp"
chmod 755 "$tmp"
if [[ -e "$exe" || -L "$exe" ]] && ! managed "$exe"; then
    if [[ -L "$exe" || ! -f "$exe" || ! -x "$exe" || -e "$saved" || -L "$saved" ]] ||
       ! file -b "$exe" | grep -Eq 'Mach-O|ELF' || [[ $("$exe" --version) != 'bloodshot 0.1.1' ]]; then
        echo "Unrecognized CLI or backup at $bin. No changes made." >&2
        exit 1
    fi
    ln "$exe" "$saved"
fi
mv -f "$tmp" "$exe"
# Convert only the exact previous launcher. An unrelated file is left alone.
if [[ -f "$alias_path" && ! -L "$alias_path" ]] &&
    printf '#!/bin/bash\nexec "%s/scripts/bloodshot" "$@"\n' "$root" | cmp -s - "$alias_path"; then
    ln -sf bloodshot "$alias_path"
fi
echo "Installed $exe from $root"
