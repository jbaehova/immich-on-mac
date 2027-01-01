# "immich-on-mac check": what is easy to miss when a Mac is used as a NAS. It only reads; a command that would change
# something is printed, never run.
# Sourced by bin/immich-on-mac, which has t(), setting(), address(), lan_ip(), loaded() and the variables.

c_head() { printf '\n\033[1m%s\033[0m\n' "$(t "$1")"; }
c_ok() { printf '  \033[32m+\033[0m %s\n' "$*"; }
c_warn() { printf '  \033[33m!\033[0m %s\n' "$*"; }
c_fix() { printf '      %s: %s\n' "$(t c_fix)" "$*"; }

pmset_value() { pmset -g 2>/dev/null | awk -v k="$1" '$1 == k {print $2; exit}'; }
disk_free() { df -h "$1" 2>/dev/null | awk 'NR == 2 {print $4}'; }
disk_total() { df -h "$1" 2>/dev/null | awk 'NR == 2 {print $2}'; }
disk_low() { [ "$(df -k "$1" 2>/dev/null | awk 'NR == 2 {print $4}')" -lt 10485760 ] 2>/dev/null; }

check_services() {
  local part what
  c_head c_services
  for part in $parts; do
    what="$(launchctl print "$domain/$(label "$part")" 2>/dev/null | awk '/^\tstate = /{print $3}')" || true
    if [ "$what" = running ]; then c_ok "$part  $what"; else c_warn "$part  ${what:-$(t c_not_loaded)}"; fi
  done
  if curl -sf -m 5 "$(address)/api/server/ping" >/dev/null 2>&1; then
    c_ok "$(t c_web)  $(address)  $(t c_answers)"
  else
    c_warn "$(t c_web)  $(address)  $(t c_silent)"
    c_fix "immich-on-mac start"
  fi
}

check_sleep() {
  local value
  c_head c_sleep
  value="$(pmset_value sleep)"
  if [ "${value:-0}" = 0 ]; then
    c_ok "$(t c_sleep_ok)"
  else
    c_warn "$(t c_sleep_bad "$value")"
    c_fix "sudo pmset -a sleep 0"
  fi
  value="$(pmset_value disksleep)"
  if [ "${value:-0}" = 0 ]; then
    c_ok "$(t c_disksleep_ok)"
  else
    c_warn "$(t c_disksleep_bad "$value")"
    c_fix "sudo pmset -a disksleep 0"
  fi

  c_head c_power
  if [ "$(pmset_value autorestart)" = 1 ] || [ "$(pmset_value autorestartatconnect)" = 1 ]; then
    c_ok "$(t c_power_ok)"
  else
    c_warn "$(t c_power_bad)"
    c_fix "sudo pmset -a autorestart 1"
  fi
}

check_filevault() {
  c_head c_filevault
  if fdesetup status 2>/dev/null | grep -q 'FileVault is On'; then
    if [ -n "$boot" ]; then c_warn "$(t c_fv_on)"; else c_ok "$(t c_fv_on)"; fi
  else
    c_ok "$(t c_fv_off)"
  fi
}

check_photos() {
  local folder trouble
  c_head c_photos
  if [ ! -s "$root/photo-folders" ]; then
    c_warn "$(t c_photos_none)"
    return
  fi
  while IFS= read -r folder; do
    [ -n "$folder" ] || continue
    if ls "$folder" >/dev/null 2>&1; then
      c_ok "$folder  $(t c_photos_ok)"
    else
      c_warn "$folder  $(t c_photos_bad)"
    fi
    case "$folder" in /Volumes/*)
      if [ -n "$boot" ]; then c_warn "$folder  $(t c_photos_ext)"; fi
      ;;
    esac
  done <"$root/photo-folders"
  # What Immich itself said about the last scan, if this account may read the log
  trouble="$(grep -h 'Library scan stopped' "$root/logs/server.log" 2>/dev/null | tail -1 | sed 's/.*Library scan stopped[,:] *//' || true)"
  [ -n "$trouble" ] && c_warn "$(t c_scan_error "$trouble")"
  return 0
}

check_space() {
  local folder
  c_head c_space
  while IFS= read -r folder; do
    [ -n "$folder" ] || continue
    if [ ! -d "$folder" ]; then
      c_warn "$folder  $(t c_photos_bad)"
    elif disk_low "$folder"; then
      c_warn "$folder  $(t c_space_line "$(disk_free "$folder")" "$(disk_total "$folder")")  $(t c_space_low)"
    else
      c_ok "$folder  $(t c_space_line "$(disk_free "$folder")" "$(disk_total "$folder")")"
    fi
  done <<<"$root
$(cat "$root/upload-folder" 2>/dev/null || true)"
}

check_version() {
  local here want branch behind
  c_head c_version
  here="$(basename "$(readlink "$root/current" 2>/dev/null || echo none)")"
  want="$(cat "$repo/IMMICH_VERSION")"
  if [ "$here" = none ]; then
    c_warn "$(t not_installed)"
  elif [ "$here" = "$want" ]; then
    c_ok "$(t c_version_same "$here")"
  else
    c_warn "$(t c_version_new "$here" "$want")"
    c_fix "immich-on-mac update"
  fi
  if [ -d "$repo/.git" ] && branch="$(git -C "$repo" rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null)"; then
    GIT_HTTP_LOW_SPEED_LIMIT=1000 GIT_HTTP_LOW_SPEED_TIME=10 git -C "$repo" fetch -q --no-tags 2>/dev/null || true
    behind="$(git -C "$repo" rev-list --count "HEAD..$branch" 2>/dev/null || echo 0)"
    if [ "${behind:-0}" -gt 0 ]; then
      c_warn "$(t c_repo_new)"
      c_fix "immich-on-mac update"
    fi
  fi
}

check_address() {
  c_head c_address
  if [ "$(setting IMMICH_HOST)" = 0.0.0.0 ] && [ -n "$(lan_ip)" ]; then
    c_ok "$(address "$(lan_ip)")"
  else
    c_warn "$(t c_address_local)"
  fi
}

check() {
  printf '\033[1m%s\033[0m  (%s)\n' "$(t check_t)" "$root"
  check_services
  check_sleep
  check_filevault
  check_photos
  check_space
  check_version
  check_address
}
