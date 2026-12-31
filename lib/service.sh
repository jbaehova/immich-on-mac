#!/bin/bash
# Runs one part of Immich: service.sh <postgres|valkey|ml|server>. launchd starts each part with this.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd -P)"
set -a
# shellcheck source=/dev/null
. "$root/config.env"
set +a
brew="${HOMEBREW_PREFIX:-/opt/homebrew}"
app="$root/current"
data="$root/data"
pg="$brew/opt/postgresql@19/bin"
# CFFIXED_USER_HOME: Core ML keeps what it compiles in the caches of the home folder, and does not look at HOME
export TMPDIR="$data/tmp" HOME="$data/tmp" CFFIXED_USER_HOME="$data/tmp" LC_ALL=en_US.UTF-8
export PATH="$app/ffmpeg:$app/ml/.venv/bin:$pg:$brew/bin:/usr/bin:/bin:/usr/sbin:/sbin"

# The cage: no connection to anything but the four parts themselves, no look into the homes of people, no write outside of here.
cage() {
  local name="$1" profile="$data/tmp/$1.sb" folder
  shift
  {
    echo '(version 1)(allow default)'
    echo '(deny network-outbound)'
    for port in "$IMMICH_PORT" "$DB_PORT" "$REDIS_PORT" "$ML_PORT"; do
      echo "(allow network-outbound (remote ip \"localhost:$port\"))"
    done
    echo '(deny file-read-data (subpath "/Users") (subpath "/Volumes"))'
    echo '(deny file-write* (subpath "/"))'
    echo '(allow file-write* (subpath "/dev"))'
    echo "(allow file-read-data file-write* (subpath \"$data\"))"
    echo "(allow file-read-data (subpath \"$root\"))"
    if [ "$name" = ml ]; then # Core ML compiles its models in the temporary folder that macOS gives each account
      for folder in "$(getconf DARWIN_USER_TEMP_DIR)" "$(getconf DARWIN_USER_CACHE_DIR)"; do
        echo "(allow file-write* (subpath \"$(cd "$folder" && pwd -P)\"))"
      done
    fi
    while IFS= read -r folder; do
      [ -n "$folder" ] && echo "(allow file-read-data (subpath \"$folder\"))"
    done <<<"${PHOTO_FOLDERS:-}"
  } >"$profile"
  exec /usr/bin/sandbox-exec -f "$profile" "$@"
}

log="$data/logs/${1:-}.log"
if [ -f "$log" ] && [ "$(stat -f %z "$log")" -gt 50000000 ]; then : >"$log"; fi

case "${1:-}" in
postgres)
  cage postgres "$pg/postgres" -D "$data/postgres" -p "$DB_PORT" -c listen_addresses=127.0.0.1 -c unix_socket_directories= \
    -c shared_buffers=512MB -c work_mem=16MB -c max_wal_size=5GB -c wal_compression=on -c random_page_cost=1.2 \
    -c hnsw.ef_search=1000 -c hnsw.iterative_scan=strict_order -c autovacuum_vacuum_scale_factor=0.1 -c autovacuum_analyze_scale_factor=0.05
  ;;
valkey)
  cage valkey "$brew/opt/valkey/bin/valkey-server" "$data/valkey.conf"
  ;;
ml)
  export IMMICH_HOST=127.0.0.1 MACHINE_LEARNING_CACHE_FOLDER="$data/models" HF_HUB_OFFLINE=1 NO_COLOR=1
  cd "$app/ml"
  cage ml env IMMICH_PORT="$ML_PORT" python -m immich_ml
  ;;
server)
  export NODE_ENV=production IMMICH_BUILD_DATA="$app/build" IMMICH_MEDIA_LOCATION="$data/media" IMMICH_ON_MAC_PG_BIN="$pg"
  export IMMICH_CONFIG_MACHINE_LEARNING_URLS="http://127.0.0.1:$ML_PORT" IMMICH_HOST="${IMMICH_HOST:-127.0.0.1}"
  export DB_HOSTNAME=127.0.0.1 REDIS_HOSTNAME=127.0.0.1
  UV_THREADPOOL_SIZE="$(/usr/sbin/sysctl -n hw.ncpu)"
  export UV_THREADPOOL_SIZE
  cd "$app/server"
  cage server "$brew/opt/node/bin/node" dist/main.js
  ;;
*)
  echo "usage: $0 <postgres|valkey|ml|server>" >&2
  exit 2
  ;;
esac
