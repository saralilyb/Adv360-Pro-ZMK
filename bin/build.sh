#!/bin/sh
set -eu

variant=${1:-no-clique}
case "$variant" in
    no-clique) set -- -- ;;
    clique) set -- -S studio-rpc-usb-uart -- -DCONFIG_ZMK_STUDIO=y ;;
    *) printf 'Unknown firmware variant: %s\n' "$variant" >&2; exit 2 ;;
esac

# In the local container, generate version.dtsi in the disposable copy.
# GitHub Actions already has an isolated checkout.
if [ -n "${CONFIG_INPUT:-}" ]; then
    cp -R "$CONFIG_INPUT/." config/
    commit=${COMMIT:?Missing local commit}
    branch=${BRANCH:?Missing local branch}
else
    commit=$(printf '%.7s' "$GITHUB_SHA")
    branch=$GITHUB_REF_NAME
fi
branch=$(printf '%.4s' "$branch")
prefix="firmware/$(date -u +%Y%m%d%H%M%S)-$commit-$variant"
if [ "$variant" = clique ]; then
    bin/get_version.sh "$branch" "$commit" clique
else
    bin/get_version.sh "$branch" "$commit"
fi

west build -s zmk/app -p -d build/left -b adv360_left "$@" \
    -DZMK_CONFIG="$PWD/config"
# Without the extended report the JIS and language keys silently stop working.
grep -qx 'CONFIG_ZMK_HID_KEYBOARD_NKRO_EXTENDED_REPORT=y' \
    build/left/zephyr/.config || {
    echo "Missing extended NKRO report for JIS keys" >&2
    exit 1
}

if [ "${BUILD_RIGHT:-true}" = true ]; then
    west build -s zmk/app -p -d build/right -b adv360_right -- \
        -DZMK_CONFIG="$PWD/config"
    cp build/right/zephyr/zmk.uf2 "$prefix-right.uf2"
else
    prefix="$prefix-dev"
fi
cp build/left/zephyr/zmk.uf2 "$prefix-left.uf2"
