#!/usr/bin/env bash
# Builds the app on Linux or macOS into dist/. `./build.sh run` starts it, `./build.sh test` tests it,
# `./build.sh shots DIR` saves screenshots from dev/shots.blood without opening a window.
# Blood 0.0.22 couldn't compile its own UI package on Linux when it's fetched as a dependency
# (it turns off the inline asm that package uses), so this builds against a pinned checkout.
set -euo pipefail
cd "$(dirname "$0")"
VER=0.0.26
export PATH="$PATH:$HOME/.blood/bin"
command -v blood >/dev/null || { echo "Install Blood $VER first: https://blood-lang.org" >&2; exit 1; }
have=$(blood --version | awk '{ print $2 }')
[ "$have" = "$VER" ] || { echo "This needs Blood $VER, but $(command -v blood) is $have. Run: blood update" >&2; exit 1; }
root=$PWD; src=$root/.build/blood-$VER
[ -d "$src" ] || git clone -q --depth 1 --branch "v$VER" -c advice.detachedHead=false https://github.com/anomalyco/blood "$src"
printf 'Workspace { members: ["std", "pkg/verify", "pkg/abi", "pkg/color", "pkg/gpu", "pkg/motion", "pkg/ui", "pkg/ui/tokens", "pkg/ui/authority", "pkg/ui/doc", "pkg/ui/handoff", "pkg/ui/render_plan", "pkg/septa"] }\n' > "$src/workspace.blood"
rm -rf "$src/pkg/septa"; mkdir -p "$src/pkg/septa"
cp -R app theme dev "$src/pkg/septa/"
sed -E 's/source: \.Blood, //; s/, allow_callbacks: \[[^]]*\]//' package.blood > "$src/pkg/septa/package.blood"
export BLOOD_STD_STORE=0
cd "$src"
if [ "${1:-}" = test ]; then exec blood test pkg/septa; fi
if [ "${1:-}" = shots ]; then
    out=${2:-$root/dist/shots}; mkdir -p "$out"; out=$(cd "$out" && pwd)
    blood build septa.shots.main -o "$root/.build/shots"
    cd "$root"; exec "$root/.build/shots" "$out"
fi
if [ "${1:-}" = schedule ]; then
    from=$(cd "$root" && cd "$2" && pwd); mkdir -p "$root/data"
    blood build septa.schedule.main -o "$root/.build/schedule"
    exec "$root/.build/schedule" "$from" "$root/data/rail.txt"
fi
mkdir -p "$root/dist"
blood build septa.main -o "$root/dist/septa"
rm -rf "$root/dist/fonts"; cp -R "$root/fonts" "$root/dist/fonts"; mkdir -p "$root/dist/data"; cp "$root/data/rail.txt" "$root/dist/data/"
if [ "${1:-}" = run ]; then exec "$root/dist/septa"; fi
