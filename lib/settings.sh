# "immich-on-mac settings", "set", "add-photos" and "remove-photos".
# Sourced by bin/immich-on-mac, which has t(), line(), say(), die(), setting(), stop(), start() and the variables.

setting_names="port network start video-copies scan photos uploads"

# What somebody reading the table sees as the value now
value_now() {
  case "$1" in
  port) setting IMMICH_PORT ;;
  network)
    if [ "$(setting IMMICH_HOST)" = 0.0.0.0 ]; then t v_home; else t v_mac; fi
    ;;
  start)
    if [ -z "$boot" ]; then
      t v_login
    elif [ "$account" = "$(id -un)" ]; then
      t v_boot
    else
      t v_boot_user "$account"
    fi
    ;;
  video-copies)
    case "$(setting IMMICH_CONFIG_FFMPEG_TRANSCODE)" in
    disabled) t v_copies_off ;;
    all) t v_copies_all ;;
    required) t v_copies_on ;;
    "") t v_immich "$(t v_copies_on)" ;;
    *) setting IMMICH_CONFIG_FFMPEG_TRANSCODE ;;
    esac
    ;;
  scan)
    case "$(setting IMMICH_CONFIG_LIBRARY_SCAN_CRON_EXPRESSION)" in
    "0 * * * *") t v_hourly ;;
    "0 0 * * *") t v_daily ;;
    "") t v_immich "$(t v_daily)" ;;
    *) setting IMMICH_CONFIG_LIBRARY_SCAN_CRON_EXPRESSION ;;
    esac
    ;;
  photos)
    if [ -s "$root/photo-folders" ]; then head -1 "$root/photo-folders"; else t v_none; fi
    ;;
  uploads)
    if [ -s "$root/upload-folder" ]; then tail -1 "$root/upload-folder"; else t v_in_dir; fi
    ;;
  esac
}

# What it is when nothing was changed. For the two settings of Immich itself this is what this install writes,
# which is not the same as the Immich default; the text of the setting says both.
value_default() {
  case "$1" in
  port) printf '2283' ;;
  network) t v_mac ;;
  start) t v_login ;;
  video-copies) t v_copies_off ;;
  scan) t v_hourly ;;
  photos) t v_none ;;
  uploads) t v_in_dir ;;
  esac
}

show_settings() {
  local name now default folder count
  printf '\033[1m%s\033[0m  (%s)\n' "$(t settings_t)" "$root"
  for name in $setting_names; do
    now="$(value_now "$name")"
    default="$(value_default "$name")"
    printf '\n\033[1m%s\033[0m\n' "$name"
    if [ "$now" = "$default" ]; then
      printf '  %s  %s\n' "$(t now)" "$now"
    else
      printf '  %s  %s  (%s)\n' "$(t now)" "$now" "$(t not_default)"
    fi
    if [ "$name" = photos ] && [ -s "$root/photo-folders" ]; then
      count=0
      while IFS= read -r folder; do
        count=$((count + 1))
        [ "$count" = 1 ] || printf '        %s\n' "$folder"
      done <"$root/photo-folders"
    fi
    printf '  %s  %s\n' "$(t default)" "$default"
    printf '%s\n' "$(t "set_${name//-/_}")" | sed 's/^/  /'
  done
  printf '\n%s\n' "$(t settings_foot)"
}

# Writes NAME="VALUE" into config.env. <comment key> is used when the line is not there yet (an older install).
put_config() {
  local name="$1" value="$2" key="$3" file="$root/config.env"
  case "$value" in *[!A-Za-z0-9\ ,./*:_-]*) die set_bad_value "$name" "$value" ;; esac
  if grep -q "^$name=" "$file"; then
    awk -v n="$name" -v v="$value" 'index($0, n "=") == 1 { print n "=\"" v "\""; next } { print }' "$file" >"$file.new"
  else
    {
      cat "$file"
      printf '\n# %s\n%s="%s"\n' "$(t "cfg_$key")" "$name" "$value"
    } >"$file.new"
  fi
  mv "$file.new" "$file"
}

restart() {
  say set_restart
  stop
  start
}

# The port is part of the names of the services, so the old services have to go before the new ones come.
change_port() {
  local value="$1" p
  case "$value" in *[!0-9]* | "") die set_bad_value port "$value" ;; esac
  if [ "$value" = "$(setting IMMICH_PORT)" ]; then
    line set_same "$value"
    return
  fi
  changed=1
  say set_restart
  stop
  for p in "$value" $((value + 1)) $((value + 2)) $((value + 3)); do
    if nc -z 127.0.0.1 "$p" 2>/dev/null; then
      start
      die port_in_use "$p"
    fi
  done
  for p in $parts; do $admin rm -f "$(plist_path "$p")"; done
  echo "$value" >"$mark"
  put_config IMMICH_PORT "$value" port
  start
}

# login or boot. The services move between the session of the user and macOS itself.
change_start() {
  local value="$1" part was="$account"
  case "$value" in
  boot)
    if [ -n "$boot" ]; then
      line set_same "$(value_now start)"
      return
    fi
    changed=1
    say set_restart
    stop
    for part in $parts; do rm -f "$(plist_path "$part")"; done
    id -un >"$root/boot"
    boot=1 account="$(id -un)"
    set_domain
    start
    ;;
  login)
    if [ -z "$boot" ]; then
      line set_same "$(value_now start)"
      return
    fi
    changed=1
    say set_restart
    stop
    for part in $parts; do $admin rm -f "$(plist_path "$part")"; done
    sudo rm -f "$root/boot"
    boot="" account="$(id -un)"
    set_domain
    if [ "$was" != "$account" ]; then
      sudo chown -R "$account" "$root/data" "$root/logs" "$root/run" "$root/secrets.env"
    fi
    start
    ;;
  *) die set_bad_value start "$value" ;;
  esac
}

change_setting() {
  local name="${1:-}" value="${2:-}"
  changed=""
  [ -n "$name" ] && [ -n "$value" ] || die set_need_value
  case " $setting_names " in *" $name "*) ;; *) die set_unknown "$name" "$setting_names" ;; esac
  [ -e "$root/current" ] || die not_installed
  case "$name" in
  photos) die set_readonly photos "immich-on-mac add-photos / remove-photos" ;;
  uploads) die set_readonly uploads "immich-on-mac move-uploads" ;;
  port) change_port "$value" ;;
  start) change_start "$value" ;;
  network)
    case "$value" in
    home | lan | 0.0.0.0) value=0.0.0.0 ;;
    mac | local | 127.0.0.1) value=127.0.0.1 ;;
    *) die set_bad_value network "$value" ;;
    esac
    if [ "$value" = "$(setting IMMICH_HOST)" ]; then
      line set_same "$(value_now network)"
      return
    fi
    changed=1
    put_config IMMICH_HOST "$value" host
    restart
    ;;
  video-copies)
    case "$value" in
    off | no | disabled) value=disabled ;;
    on | yes | required) value=required ;;
    all) value=all ;;
    optimal | bitrate) ;;
    *) die set_bad_value video-copies "$value" ;;
    esac
    if [ "$(setting IMMICH_CONFIG_FFMPEG_TRANSCODE)" = "$value" ]; then
      line set_same "$(value_now video-copies)"
      return
    fi
    changed=1
    put_config IMMICH_CONFIG_FFMPEG_TRANSCODE "$value" video_copies
    restart
    ;;
  scan)
    case "$value" in
    hourly) value="0 * * * *" ;;
    daily) value="0 0 * * *" ;;
    *)
      case "$value" in *[!0-9\ ,/*-]*) die set_bad_value scan "$value" ;; esac
      [ "$(printf '%s\n' "$value" | awk '{print NF}')" = 5 ] || die set_cron_bad
      ;;
    esac
    if [ "$(setting IMMICH_CONFIG_LIBRARY_SCAN_CRON_EXPRESSION)" = "$value" ]; then
      line set_same "$(value_now scan)"
      return
    fi
    changed=1
    put_config IMMICH_CONFIG_LIBRARY_SCAN_CRON_EXPRESSION "$value" scan
    restart
    ;;
  esac
  [ -z "$changed" ] || line set_done "$name" "$(value_now "$name")"
}

add_photos() {
  local folder
  [ $# -ge 1 ] || die photos_need add-photos
  folder="$(real_dir "$1")"
  [ -e "$root/current" ] || die not_installed
  if grep -qxF "$folder" "$root/photo-folders"; then
    line photos_have "$folder"
    return
  fi
  echo "$folder" >>"$root/photo-folders"
  restart
  line photos_added "$folder"
}

remove_photos() {
  local folder
  [ $# -ge 1 ] || die photos_need remove-photos
  folder="$(abs_dir "$1")"
  [ -e "$root/current" ] || die not_installed
  if ! grep -qxF "$folder" "$root/photo-folders"; then
    printf 'immich-on-mac: %s\n%s\n' "$(t photos_missing "$folder")" "$(t photos_list)" >&2
    cat "$root/photo-folders" >&2
    exit 1
  fi
  grep -vxF "$folder" "$root/photo-folders" >"$root/photo-folders.new" || true
  mv "$root/photo-folders.new" "$root/photo-folders"
  restart
  line photos_removed "$folder"
}
