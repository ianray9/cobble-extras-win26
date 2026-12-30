#!/usr/bin/env bash
cd "$(dirname "$0")/.."
root=$PWD
work=$(mktemp -d)
mkdir -p "$work/tools" "$work/out" dist

base=https://github.com/packwiz
curl -fsSL -o "$work/tools/bootstrap.jar" \
  $base/packwiz-installer-bootstrap/releases/latest/download/packwiz-installer-bootstrap.jar
curl -fsSL -o "$work/tools/installer.jar" \
  $base/packwiz-installer/releases/latest/download/packwiz-installer.jar

python3 -m http.server 8765 --bind 127.0.0.1 --directory "$root/pack" >/dev/null 2>&1 &
server=$!
trap 'kill $server; rm -rf "$work"' EXIT
sleep 1

cd "$work/out"
java -jar ../tools/bootstrap.jar -g -s client \
  --bootstrap-no-update --bootstrap-main-jar ../tools/installer.jar \
  http://127.0.0.1:8765/pack.toml
rm -f packwiz.json

for f in mods/*.jar; do
  [ -e "$f" ] || continue
  mv "$f" "mods/extra-$(basename "$f")"
done

if [ -z "$(find . -type f)" ]; then
  echo "No client files in the pack yet." >&2
  exit 1
fi
rm -f "$root/dist/cobble-extras.zip"
zip -qr "$root/dist/cobble-extras.zip" .
