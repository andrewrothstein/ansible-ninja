#!/usr/bin/env sh
set -e
MIRROR=https://github.com/ninja-build/ninja/releases/download

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl()
{
    ver=$1
    os=$2
    url="$MIRROR/$ver/ninja-${os}.zip"
    lfile="$DIR/ninja-${ver}-${os}.zip"

    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"; then
        echo "ERROR: failed to download $url" >&2
        exit 1
    fi
    sum=$(sha256sum "$lfile" | awk '{print $1}')
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "ERROR: invalid sha256 for $url" >&2
        exit 1
    fi

    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$os" "$sum"
}

dl_ver() {
    ver=$1
    printf "  %s:\n" "$ver"
    dl "$ver" linux
    dl "$ver" linux-aarch64
    dl "$ver" mac
    dl "$ver" win
}

for v in "${@:-v1.13.2}"; do
    dl_ver "$v"
done
