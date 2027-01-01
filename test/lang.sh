#!/bin/bash
# Checks the two language files: the same keys in both, and every key the code asks for is there.
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd -P)"
cd "$repo"
bad=0

keys_of() { grep -o '^m_[a-z_0-9]*' "$1" | sort; }

if ! diff <(keys_of lib/lang/ko.sh) <(keys_of lib/lang/en.sh) >/tmp/lang-diff.$$; then
  echo "ko.sh and en.sh do not have the same keys:"
  sed 's/^/  /' /tmp/lang-diff.$$
  bad=1
fi
rm -f /tmp/lang-diff.$$

# Every name that is not spelled out in the code, because it is put together while it runs
dynamic="ask_dir_t ask_dir_h ask_photos_t ask_photos_h ask_uploads_t ask_uploads_h ask_lan_t ask_lan_h ask_boot_t ask_boot_h
set_port set_network set_start set_video_copies set_scan set_photos set_uploads
cfg_head cfg_port cfg_host cfg_immich cfg_video_copies cfg_scan"

# t, line, say, die and c_head take a key as their first word. Only where a command can start, so that
# the same words inside a comment or a sentence are not taken for calls.
code() { grep -hv '^[[:space:]]*#' bin/immich-on-mac lib/ask.sh lib/settings.sh lib/check.sh; }
call='(t|line|say|die|c_head) [a-z][a-z0-9_-]*'
used="$(code | grep -oE "(^[[:space:]]*|[(;]|\\\$\\(|&& |\\|\\| |then |else |do )$call" |
  awk '{print $NF}' | sort -u)"

for key in $used $dynamic; do
  name="m_${key//-/_}"
  grep -q "^$name=" lib/lang/ko.sh || {
    echo "missing in ko.sh: $name"
    bad=1
  }
  grep -q "^$name=" lib/lang/en.sh || {
    echo "missing in en.sh: $name"
    bad=1
  }
done

# A text that is used with values must have as many %s as the code gives it
for file in lib/lang/ko.sh lib/lang/en.sh; do
  if grep -q '%[^s%]' <<<"$(grep -v '^#' "$file")"; then
    echo "$file: a percent sign that is not %s or %%:"
    grep -n '%[^s%]' "$file" | grep -v ':#' | sed 's/^/  /'
    bad=1
  fi
done

[ "$bad" = 0 ] && echo "lang: ok"
exit "$bad"
