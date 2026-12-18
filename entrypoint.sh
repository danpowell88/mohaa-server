#!/bin/sh
# TARGET_GAME: 0 = Allied Assault (main), 1 = Spearhead (mainta), 2 = Breakthrough (maintt)
set -eu
case "$TARGET_GAME" in 0) dir=main ;; 1) dir=mainta ;; 2) dir=maintt ;; *) echo "TARGET_GAME must be 0, 1 or 2" >&2; exit 1 ;; esac
[ -n "$(find /gamedata/main -maxdepth 1 -iname "*.pk3" 2>/dev/null | head -1)" ] || { echo "No pk3 files in /gamedata/main (mount your MOHAA folder at /gamedata)." >&2; exit 1; }
mkdir -p "/mohaa/$dir"
[ -e "/mohaa/$dir/server.cfg" ] || cp /opt/server.cfg "/mohaa/$dir/server.cfg"
BIN=$(find /opt/openmohaa -name 'omohaaded*' -type f | head -1)
exec "$BIN" +set fs_basepath /gamedata +set fs_homepath /mohaa +set com_target_game "$TARGET_GAME" +set dedicated 2 \
  +set net_port "$GAME_PORT" +set net_gamespy_port "$GAMESPY_PORT" +set sv_hostname "$HOSTNAME" \
  +exec server.cfg ${EXTRA_ARGS}
