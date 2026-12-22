#!/bin/bash
# setup.sh - symlink every file in this repo into $HOME and put ~/bin in PATH.
#
#   <repo>/bin/mkvm               -> ~/bin/mkvm
#   <repo>/etc/mkvm.conf          -> ~/etc/mkvm.conf
#   <repo>/lib/iso/rhel9-ks.cfg   -> ~/lib/iso/rhel9-ks.cfg
#
# Every top-level folder of the repo is mirrored. Folders are created as real
# folders and only files are linked, so each host can keep local-only files
# next to the links (e.g. ~/etc/*.local.conf, private scripts in ~/bin).
#
# Existing files in the way are renamed to <file>.bak.<timestamp>. Links into
# this repo whose file no longer exists are removed.
#
# If TARGET/bin is not already added to PATH by TARGET/.bashrc, a small
# marked block that does it is appended there (Ubuntu's .profile sources
# .bashrc for login shells, RHEL's .bash_profile does too). Open a new shell
# to pick it up. Safe to run again.
#
# Usage: ./setup.sh [-n] [-t TARGET]
#   -n         dry run: show what would be done
#   -t TARGET  link into TARGET instead of $HOME

set -euo pipefail

REPO=$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)
TARGET=$HOME
DRY=false

while getopts ":nt:h" opt; do
    case $opt in
        n) DRY=true ;;
        t) TARGET=$(realpath -m "$OPTARG") ;;
        h) sed -n '2,/^$/s/^# \{0,1\}//p' "$0"; exit 0 ;;
        *) echo "usage: $0 [-n] [-t TARGET]" >&2; exit 1 ;;
    esac
done

# Folders that always exist on every host (ISOs in lib/iso are not in git)
LOCAL_DIRS=(lib/iso)

run() { if $DRY; then echo "  would: $*"; else "$@"; fi; }
STAMP=$(date +%Y%m%d-%H%M%S)
linked=0 ok=0 backed=0 pruned=0

# Top-level folders of the repo, except dot-folders
mapfile -t TOPS < <(find "$REPO" -mindepth 1 -maxdepth 1 -type d ! -name '.*' -printf '%f\n' | sort)

for top in "${TOPS[@]}"; do
    while IFS= read -r -d '' src; do
        rel=${src#"$REPO"/}
        dst=$TARGET/$rel
        dir=$(dirname "$dst")

        if [[ -L $dir ]]; then
            echo "skip $rel: $dir is a symlink (remove it to let setup.sh manage the folder)" >&2
            continue
        fi
        [[ -d $dir ]] || run mkdir -p "$dir"

        if [[ -L $dst && $(readlink "$dst") == "$src" ]]; then
            ok=$((ok + 1)); continue
        fi
        if [[ -e $dst || -L $dst ]]; then
            echo "backup $dst -> $dst.bak.$STAMP"
            run mv "$dst" "$dst.bak.$STAMP"
            backed=$((backed + 1))
        fi
        echo "link   $dst"
        run ln -s "$src" "$dst"
        linked=$((linked + 1))
    done < <(find "$REPO/$top" -name __pycache__ -prune -o \( -type f -o -type l \) -print0 | sort -z)

    # Remove dangling links that point into this repo
    if [[ -d $TARGET/$top ]]; then
        while IFS= read -r -d '' l; do
            t=$(readlink "$l")
            if [[ $t == "$REPO"/* && ! -e $t ]]; then
                echo "prune  $l"
                run rm "$l"
                pruned=$((pruned + 1))
            fi
        done < <(find "$TARGET/$top" -type l -print0)
    fi
done

for d in "${LOCAL_DIRS[@]}"; do
    [[ -d $TARGET/$d ]] || { echo "mkdir  $TARGET/$d"; run mkdir -p "$TARGET/$d"; }
done

# Put TARGET/bin in PATH via TARGET/.bashrc
RC=$TARGET/.bashrc
MARK='# lab: ~/bin in PATH'
if [[ $TARGET == "$HOME" ]]; then BINDIR='$HOME/bin'; else BINDIR=$TARGET/bin; fi
path_note=""
if [[ -f $RC ]] && grep -qE '^# [a-z-]+: ~/bin in PATH$' "$RC"; then
    :
else
    echo "path   add $BINDIR to PATH in $RC"
    if ! $DRY; then
        cat >> "$RC" <<EOF2

$MARK
case ":\$PATH:" in *":$BINDIR:"*) ;; *) export PATH="$BINDIR:\$PATH" ;; esac
EOF2
    fi
    path_note=", PATH added to $RC"
fi

echo "done: $linked linked, $ok already ok, $backed backed up, $pruned pruned$path_note$($DRY && echo ' (dry run)')"

# Hints for things that are per host and not in git
if [[ -f $TARGET/etc/mkvm.conf && ! -f $TARGET/etc/mkvm.local.conf ]]; then
    echo "hint: put password hashes for mkvm in $TARGET/etc/mkvm.local.conf (see etc/mkvm.conf)"
fi
case ":$PATH:" in *":$TARGET/bin:"*) ;; *) echo "hint: open a new shell (or: source $RC) to get $TARGET/bin in PATH";; esac
