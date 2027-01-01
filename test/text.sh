#!/bin/bash
# Checks lib/text.sh: every name the code asks for is there, and the printf formats are sound.
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd -P)"
cd "$repo"
bad=0

# Every name that is not spelled out in the code, because it is put together while it runs
dynamic="ask_dir_t ask_dir_h ask_photos_t ask_photos_h ask_uploads_t ask_uploads_h ask_lan_t ask_lan_h ask_boot_t ask_boot_h
set_port set_network set_start set_video_copies set_scan set_photos set_uploads
cfg_head cfg_port cfg_host cfg_immich cfg_video_copies cfg_scan"

# t, line, say, die and c_head take a name as their first word. Only where a command can start, so that
# the same words inside a comment or a sentence are not taken for calls.
code() { grep -hv '^[[:space:]]*#' bin/immich-on-mac lib/ask.sh lib/settings.sh lib/check.sh; }
call='(t|line|say|die|c_head|sum_line) [a-z][a-z0-9_-]*'
used="$(code | grep -oE "(^[[:space:]]*|[(;)] *|\\\$\\(|&& |\\|\\| |then |else |do )$call" |
  awk '{print $NF}' | sort -u)"

for name in $used $dynamic; do
  grep -q "^m_${name//-/_}=" lib/text.sh || {
    echo "missing in lib/text.sh: m_${name//-/_}"
    bad=1
  }
done

# A text that is put together with values may only hold %s and %%
if grep -q '%[^s%]' <<<"$(grep -v '^#' lib/text.sh)"; then
  echo "lib/text.sh: a percent sign that is not %s or %%:"
  grep -n '%[^s%]' lib/text.sh | grep -v ':#' | sed 's/^/  /'
  bad=1
fi

# A text that nothing asks for is dead weight
# shellcheck disable=SC2086  # the names are one word each, and they have to become one line
asked=" $(echo $used $dynamic | tr '-' '_') "
# shellcheck disable=SC2013  # one name a line, and a name never has a space
for name in $(grep -o '^m_[a-z_0-9]*' lib/text.sh | sed 's/^m_//'); do
  case "$asked" in
  *" $name "*) ;;
  *)
    echo "nothing asks for m_$name"
    bad=1
    ;;
  esac
done

[ "$bad" = 0 ] && echo "text: ok"
exit "$bad"
