# The questions of "immich-on-mac install" when nothing was given on the command line.
# Sourced by bin/immich-on-mac, which has t(), line(), say(), die(), clean_dir() and the variables this sets.

# ~/x instead of /Users/someone/x
short_path() {
  case "$1" in
  "$HOME") printf '~' ;;
  "$HOME"/*) printf '~/%s' "${1#"$HOME"/}" ;;
  *) printf '%s' "$1" ;;
  esac
}

ask_head() {
  printf '\n\033[1m[%s/5] %s\033[0m\n' "$1" "$(t "ask_${2}_t")"
  printf '%s\n' "$(t "ask_${2}_h")" | sed 's/^/      /'
}

# ask_text <default shown in brackets>; the answer is in $answer, empty means the default
ask_text() {
  printf '      [%s] ' "$1"
  IFS= read -r answer || answer=""
  answer="$(clean_dir "$answer")"
}

# ask_yn <y|n default>: true for yes
ask_yn() {
  local reply
  while true; do
    printf '      %s [%s] ' "$(t ask_yn)" "$1"
    IFS= read -r reply || reply=""
    [ -n "$reply" ] || reply="$1"
    case "$reply" in
    y | Y | yes | YES | 예 | ㅇ) return 0 ;;
    n | N | no | NO | 아니오 | 아니요 | ㄴ) return 1 ;;
    *) line ask_invalid ;;
    esac
  done
}

# One line of the summary: a label and a value
sum_line() { printf '      %s: %s\n' "$(t "$1")" "$2"; }

ask_install() {
  local answer folder first

  line ask_intro

  ask_head 1 dir
  while true; do
    ask_text "$(short_path "$root")"
    [ -n "$answer" ] || answer="$root"
    if ! parent="$(cd "$(dirname "$answer")" 2>/dev/null && pwd -P)"; then
      line no_folder "$(dirname "$answer")"
      continue
    fi
    root="$parent/$(basename "$answer")"
    mark="$root/.immich-on-mac"
    if [ -e "$root/current" ]; then
      line already_here "$root"
      continue
    fi
    case "$root" in *[\"\&\<\\]*)
      line bad_dir_letters
      continue
      ;;
    esac
    break
  done

  ask_head 2 photos
  while true; do
    ask_text "$(t ask_none)"
    [ -n "$answer" ] || break
    if ! folder="$(cd "$answer" 2>/dev/null && pwd -P)"; then
      line no_folder "$answer"
      continue
    fi
    photos="$photos$folder"$'\n'
    line ask_photos_added "$folder"
  done

  ask_head 3 uploads
  while true; do
    ask_text "$(t ask_uploads_d)"
    [ -n "$answer" ] || break
    if folder="$(cd "$answer" 2>/dev/null && pwd -P)"; then
      uploads="$folder"
    elif parent="$(cd "$(dirname "$answer")" 2>/dev/null && pwd -P)" && mkdir -p "$parent/$(basename "$answer")"; then
      uploads="$parent/$(basename "$answer")"
      line ask_made "$uploads"
    else
      line no_folder "$answer"
      continue
    fi
    break
  done

  port="$(free_port)"

  ask_head 4 lan
  if ask_yn y; then host=0.0.0.0; else host=127.0.0.1; fi

  ask_head 5 boot
  if ask_yn n; then
    boot=1
    account="$(id -un)"
  fi
  set_domain

  printf '\n\033[1m%s\033[0m\n' "$(t summary_t)"
  sum_line s_dir "$root"
  if [ -n "$photos" ]; then
    first=1
    while IFS= read -r folder; do
      [ -n "$folder" ] || continue
      if [ "$first" = 1 ]; then
        sum_line s_photos "$folder"
        first=0
      else
        printf '        %s\n' "$folder"
      fi
    done <<<"$photos"
  else
    sum_line s_photos "$(t ask_none)"
  fi
  sum_line s_uploads "${uploads:-$(t ask_uploads_d)}"
  sum_line s_port "$port"
  [ "$port" = 2283 ] || printf '      %s\n' "$(t ask_port_taken "$port")"
  if [ "$host" = 0.0.0.0 ]; then sum_line s_network "$(t v_home)"; else sum_line s_network "$(t v_mac)"; fi
  if [ -n "$boot" ]; then sum_line s_start "$(t v_boot)"; else sum_line s_start "$(t v_login)"; fi
  if [ -n "$boot" ] && printf '%s\n%s\n' "$photos" "${uploads:-}" | grep -q '^/Volumes/'; then
    printf '\n'
    printf '%s\n' "$(t ask_warn_ext)" | sed 's/^/      /'
  fi

  printf '\n\033[1m%s\033[0m\n' "$(t ask_confirm)"
  if ! ask_yn y; then
    line cancelled
    exit 0
  fi
  printf '\n'
}
