# mohaa-server

Docker image for a Medal of Honor: Allied Assault server using [OpenMoHAA](https://github.com/openmoh/openmohaa) v0.82.1, built from source following upstream's `docker/server` recipe. Spearhead and Breakthrough work too (`TARGET_GAME=1`/`2`). Original game clients can join.

**No game data is included.** Mount your MOHAA install folder read-only at `/gamedata` so that `/gamedata/main/Pak*.pk3` exists (plus `mainta`/`maintt` for the expansions).

- Runs as an unprivileged user and needs no capabilities.
- `/mohaa` is the home path (configs, logs, custom pk3s). `<game>/server.cfg` is created only if missing.
- GitHub Actions builds `ghcr.io/danpowell88/mohaa-server:latest` on every push and weekly.

## Run

```sh
docker run -d --name mohaa -p 12203:12203/udp -p 12300:12300/udp \
  -v "/path/to/MOHAA:/gamedata:ro" -v /path/to/mohaa-data:/mohaa \
  --cap-drop=ALL --security-opt=no-new-privileges:true \
  -e HOSTNAME="My MOHAA server" ghcr.io/danpowell88/mohaa-server:latest
```

| Variable | Default | Purpose |
|---|---|---|
| `GAME_PORT` | `12203` | UDP game port |
| `GAMESPY_PORT` | `12300` | UDP GameSpy query port |
| `TARGET_GAME` | `0` | 0 Allied Assault, 1 Spearhead, 2 Breakthrough |
| `HOSTNAME` | `MoH:AA` | Server name |
| `EXTRA_ARGS` | | Extra `+set`/`+exec` arguments |

## Bots

OpenMoHAA 0.82+ has multiplayer bots. In `server.cfg` (before the `map` line): `set sv_maxbots 12` (slots reserved for bots) and `set sv_minPlayers 6` (bots fill each team up to this many players). Bots navigate poorly around vehicles, so use a lower fill on objective maps. Bots are not listed in `getstatus` replies.

