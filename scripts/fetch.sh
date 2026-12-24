#!/bin/bash
# fetch.sh [FOLDER]: get the programs at their pinned commits, put the patches on as commits (base first, then
# patches), and get the port. Needs git and the internet, no root. Default folder: work/src.
set -euo pipefail
T=$(cd "$(dirname "$0")/.." && pwd); D=${1:-$T/work/src}; . "$T/scripts/sources.env"; mkdir -p "$D"; D=$(cd "$D" && pwd)
at() { # NAME COMMIT URL...: that one commit, from the first address that has it
    local n=$1 c=$2 u; shift 2; [ ! -e "$D/$n" ] || { echo "$D/$n is there already: remove it to start again"; exit 1; }
    git init -q "$D/$n"; git -C "$D/$n" config core.autocrlf false; git -C "$D/$n" config user.name build; git -C "$D/$n" config user.email build@localhost
    for u in "$@"; do git -C "$D/$n" fetch -q --depth 1 "$u" "$c" && { git -C "$D/$n" checkout -q FETCH_HEAD; return; }; done
    echo "$n: commit $c not found"; exit 1; }
patched() { # NAME COMMIT REPOSITORY
    at "$1" "$2" "https://github.com/droidian/$3.git"; local p=() d
    for d in base patches; do [ ! -d "$T/$d/$1" ] || p+=("$T/$d/$1"/*.patch); done
    git -C "$D/$1" am -q "${p[@]}"; echo "$1: ${#p[@]} patches applied"; }
patched phoc "$PHOC_COMMIT" phoc
patched phosh "$PHOSH_COMMIT" phosh
patched keyboard "$KEYBOARD_COMMIT" phosh-osk-stub
patched callaudiod "$CALLAUDIOD_COMMIT" callaudiod
patched qti "$QTI_COMMIT" ofono-binder-plugin-ext-qti
at port "$PORT_COMMIT" $PORT_URLS; echo "port: ${PORT_COMMIT:0:7}"
