#!/bin/bash
# Runs one part of Immich: service.sh <postgres|valkey|ml|server>. launchd starts each part with this.
# For bin/immich-on-mac: "dump" writes the database to the output, "models" copies new models into the place of the ml part,
# "move-uploads" puts the uploaded photos into another folder, and "admin" runs a command of immich-admin.
#
# What a caged part may write is only its own folder in data/. This script runs outside of the cage, so it must never write there:
# a part that was broken into could put a link in its folder, and the text would go to any file of the user. That is why logs/ and
# run/ are apart.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd -P)"
set -a
# shellcheck source=/dev/null
. "$root/config.env"
set +a
# shellcheck source=/dev/null
. "$root/secrets.env"
# shellcheck disable=SC2153  # IMMICH_PORT and IMMICH_HOST come from config.env, a few lines up
db_port=$((IMMICH_PORT + 1)) valkey_port=$((IMMICH_PORT + 2)) ml_port=$((IMMICH_PORT + 3))
health_port="" # only for the server: after the restore of a database, Immich tests itself on this port
brew=/opt/homebrew
app="$root/current"
data="$root/data"
pg="$brew/opt/postgresql@19/bin"
export LC_ALL=en_US.UTF-8 PATH="$app/node/bin:$app/ffmpeg:$app/ml/.venv/bin:$pg:$brew/bin:/usr/bin:/bin:/usr/sbin:/sbin"

# shellcheck disable=SC2001  # two characters to escape, one sed is clearer than two replacements
quoted() { printf '"%s"' "$(sed 's/[\\"]/\\&/g' <<<"$1")"; }

# cage <part> <its folder in data/> <command>...
# No connection but to the four parts, no look into the homes and disks of people, no write outside of the two folders of the part.
cage() {
  local part="$1" own="$data/$2" tmp="$data/tmp/$1" profile="$root/run/$1.sb" port folder
  shift 2
  {
    echo '(version 1)(allow default)'
    echo '(deny job-creation)(deny appleevent-send)(deny lsopen)'
    echo '(deny network-outbound)'
    for port in "$IMMICH_PORT" "$db_port" "$valkey_port" "$ml_port" $health_port; do
      echo "(allow network-outbound (remote ip \"localhost:$port\"))"
    done
    echo '(deny file-read-data (subpath "/Users") (subpath "/Volumes"))'
    echo "(allow file-read-data (subpath $(quoted "$root")))"
    while IFS= read -r folder; do
      if [ -n "$folder" ]; then echo "(allow file-read-data (subpath $(quoted "$folder")))"; fi
    done <"$root/photo-folders"
    echo '(deny file-write* (subpath "/"))'
    echo "(allow file-write* (subpath \"/dev\") (subpath $(quoted "$own")) (subpath $(quoted "$tmp")))"
    if [ "$part" = server ]; then # the uploaded photos, if they are on another disk. Two lines only while they move
      while IFS= read -r folder; do
        echo "(allow file-read-data file-write* (subpath $(quoted "$folder/upload")) (subpath $(quoted "$folder/library")))"
      done <"$root/upload-folder"
    fi
    if [ "$part" = ml ]; then # Core ML compiles its models in the temporary folder that macOS gives each account
      for folder in "$(getconf DARWIN_USER_TEMP_DIR)" "$(getconf DARWIN_USER_CACHE_DIR)"; do
        echo "(allow file-write* (subpath $(quoted "$(cd "$folder" && pwd -P)")))"
      done
    fi
  } >"$profile"
  # CFFIXED_USER_HOME: Core ML keeps what it compiles in the caches of the home folder, and does not look at HOME
  export TMPDIR="$tmp" HOME="$tmp" CFFIXED_USER_HOME="$tmp"
  exec /usr/bin/sandbox-exec -f "$profile" "$@"
}

log="$root/logs/${1:-}.log"
if [ -f "$log" ] && [ "$(stat -f %z "$log")" -gt 50000000 ]; then : >"$log" || true; fi

case "${1:-}" in
postgres)
  cage postgres postgres "$pg/postgres" -D "$data/postgres" -p "$db_port" -c listen_addresses=127.0.0.1 -c unix_socket_directories= \
    -c shared_buffers=512MB -c work_mem=16MB -c max_wal_size=5GB -c wal_compression=on -c random_page_cost=1.2 \
    -c hnsw.ef_search=1000 -c hnsw.iterative_scan=strict_order -c autovacuum_vacuum_scale_factor=0.1 -c autovacuum_analyze_scale_factor=0.05
  ;;
valkey)
  (
    umask 077
    printf 'bind 127.0.0.1\nport %s\nrequirepass %s\nsave 60 1\n' "$valkey_port" "$VALKEY_PASSWORD" >"$root/run/valkey.conf"
  )
  cd "$data/valkey"
  cage valkey valkey "$brew/opt/valkey/bin/valkey-server" "$root/run/valkey.conf"
  ;;
ml)
  export IMMICH_HOST=127.0.0.1 MACHINE_LEARNING_CACHE_FOLDER="$data/models" HF_HUB_OFFLINE=1 NO_COLOR=1
  cd "$app/ml"
  cage ml models env IMMICH_PORT="$ml_port" python -m immich_ml
  ;;
server | admin)
  health_port=33001
  export NODE_ENV=production IMMICH_BUILD_DATA="$app/build" IMMICH_MEDIA_LOCATION="$data/media" IMMICH_ON_MAC_PG_BIN="$pg"
  export IMMICH_CONFIG_MACHINE_LEARNING_URLS="http://127.0.0.1:$ml_port"
  export DB_HOSTNAME=127.0.0.1 DB_PORT="$db_port" DB_USERNAME=immich DB_DATABASE_NAME=immich DB_PASSWORD
  export REDIS_HOSTNAME=127.0.0.1 REDIS_PORT="$valkey_port" REDIS_PASSWORD="$VALKEY_PASSWORD"
  UV_THREADPOOL_SIZE="$(/usr/sbin/sysctl -n hw.ncpu)"
  export UV_THREADPOOL_SIZE
  cd "$app/server"
  if [ "$1" = admin ]; then
    shift
    cage server media node --no-warnings dist/main.js immich-admin "$@"
  fi
  cage server media node dist/main.js
  ;;
dump)
  PGPASSWORD="$DB_PASSWORD" exec pg_dump -h 127.0.0.1 -p "$db_port" -U immich --clean --if-exists immich
  ;;
models)
  # shellcheck disable=SC2016
  cage ml models /bin/sh -c 'rm -rf "${1:?}"/* && cp -cR "$2"/ "$1"/' - "$data/models" "$root/cache/models"
  ;;
move-uploads)
  # shellcheck disable=SC2016
  cage server media /bin/bash -c '
    set -euo pipefail
    trap "rm -rf \"\${2:?}/upload\" \"\${2:?}/library\"" EXIT
    for name in upload library; do
      mkdir -p "$1/$name"
      cp -Rp "$1/$name/" "$2/$name/"
      diff -r "$1/$name/" "$2/$name/"
    done
    trap - EXIT
    for name in upload library; do
      old="$(cd "$1/$name" && pwd -P)"
      mv "$1/$name" "$1/$name.old"
      ln -s "$2/$name" "$1/$name"
      if [ -L "$1/$name.old" ]; then rm "$1/$name.old"; else old="$1/$name.old"; fi
      rm -rf "${old:?}"
    done' - "$data/media" "$2"
  ;;
*)
  echo "usage: $0 <postgres|valkey|ml|server>" >&2
  exit 2
  ;;
esac
