#!/bin/bash
# Installs Immich in a folder, checks that it works, and removes it again.
#
#   test/install.sh <folder> [port]
#
# GitHub Actions runs this on a clean macOS. By hand it needs a port that nothing else uses; everything it makes
# is inside <folder>, which must not exist yet, and it is all deleted at the end.
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd -P)"
dir="${1:?usage: test/install.sh <folder> [port]}"
port="${2:-2283}"
immich="$repo/bin/immich-on-mac"
photos="$repo/test/photos"

step() { printf '\n=== %s\n' "$*"; }
fail() {
  printf '\nFAILED: %s\n' "$*" >&2
  printf '\n--- the last lines of the logs ---\n' >&2
  tail -40 "$dir"/logs/*.log 2>/dev/null >&2 || true
  exit 1
}

[ -e "$dir" ] && fail "$dir is there already"
# test/api.py makes one file with a split-apart name under test/photos and removes it again; this is the safety net,
# so that a failed run does not leave the repository dirty. No file that belongs here starts with "cafe".
clean_up() {
  printf '\n=== cleaning up\n'
  "$immich" uninstall --delete-data --dir "$dir" >/dev/null 2>&1 || true
  rm -f "$photos"/*/cafe*.png
}
trap clean_up EXIT

step "a folder that is not there stops the install before anything is made"
for option in --photos --uploads; do
  "$immich" install --dir "$dir" --port "$port" --yes "$option" "$dir-not-there" && fail "$option took a folder that is not there"
  [ -e "$dir" ] && fail "$option with a wrong folder made $dir"
done

step "install into $dir on port $port"
"$immich" install --dir "$dir" --photos "$photos" --port "$port" --yes

step "status"
"$immich" status --dir "$dir"
for part in postgres valkey ml server; do
  grep -q "^$part  *running" <<<"$("$immich" status --dir "$dir")" || fail "$part does not run"
done

step "the settings that were written"
grep -q '^IMMICH_PORT=' "$dir/config.env" || fail "config.env has no port"
grep -q '^IMMICH_CONFIG_FFMPEG_TRANSCODE="disabled"$' "$dir/config.env" || fail "config.env has no video setting"
grep -q '^IMMICH_CONFIG_LIBRARY_SCAN_CRON_EXPRESSION="0 \* \* \* \*"$' "$dir/config.env" || fail "config.env has no scan setting"
grep -q 'video-copies' <<<"$("$immich" settings --dir "$dir")" || fail "settings does not show video-copies"

step "immich-admin"
"$immich" admin version --dir "$dir"
"$immich" admin schema-check --dir "$dir"
"$immich" admin list-users --dir "$dir"

step "the API, the library scan and an upload"
python3 "$repo/test/api.py" "http://127.0.0.1:$port" "$photos"

step "check"
"$immich" check --dir "$dir"

step "set a value and see it reach Immich"
"$immich" set scan daily --dir "$dir"
grep -q '^IMMICH_CONFIG_LIBRARY_SCAN_CRON_EXPRESSION="0 0 \* \* \*"$' "$dir/config.env" || fail "set did not write config.env"
python3 - "http://127.0.0.1:$port" <<'PY'
import json, sys, urllib.request
base = sys.argv[1] + "/api"
body = json.dumps({"email": "test@example.invalid", "password": "immich-on-mac-test-1234"}).encode()
request = urllib.request.Request(base + "/auth/login", data=body, headers={"Content-Type": "application/json"})
token = json.load(urllib.request.urlopen(request, timeout=60))["accessToken"]
request = urllib.request.Request(base + "/admin/config/fields", headers={"Authorization": "Bearer " + token})
fields = {item["key"]: item["value"] for item in json.load(urllib.request.urlopen(request, timeout=60))}
got = fields["library.scan.cronExpression"]
assert got == "0 0 * * *", f"Immich still has {got!r} after set scan daily"
print("  Immich now scans with", got)
PY

step "add and remove a photo folder"
extra="$dir-extra-photos"
mkdir -p "$extra"
"$immich" add-photos "$extra" --dir "$dir"
grep -qxF "$extra" "$dir/photo-folders" || fail "add-photos did not write photo-folders"
"$immich" remove-photos "$extra" --dir "$dir"
grep -qxF "$extra" "$dir/photo-folders" && fail "remove-photos did not remove it"
rmdir "$extra"

step "change the port"
"$immich" set port "$((port + 4))" --dir "$dir"
curl -sf -m 10 "http://127.0.0.1:$((port + 4))/api/server/ping" >/dev/null || fail "no answer on the new port"
"$immich" set port "$port" --dir "$dir"
curl -sf -m 10 "http://127.0.0.1:$port/api/server/ping" >/dev/null || fail "no answer on the old port"

step "stop and start"
"$immich" stop --dir "$dir"
grep -q 'not loaded' <<<"$("$immich" status --dir "$dir")" || fail "something still runs after stop"
"$immich" start --dir "$dir"

step "update with the version that is there"
IMMICH_ON_MAC_PULLED=1 "$immich" update --dir "$dir"
curl -sf -m 10 "http://127.0.0.1:$port/api/server/ping" >/dev/null || fail "no answer after the update"

step "uninstall"
trap - EXIT
rm -f "$photos"/*/cafe*.png
"$immich" uninstall --delete-data --dir "$dir"
[ -e "$dir" ] && fail "$dir is still there after uninstall --delete-data"
for part in postgres valkey ml server; do
  launchctl print "gui/$(id -u)/immich-on-mac.$port.$part" >/dev/null 2>&1 && fail "the service $part is still loaded"
done
[ "$(find "$photos" -type f | wc -l | tr -d ' ')" = 3 ] || fail "the photos that are only read were changed"

printf '\nEverything passed.\n'
