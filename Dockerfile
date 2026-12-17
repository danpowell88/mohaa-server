# Medal of Honor: Allied Assault (+ Spearhead / Breakthrough) dedicated server: OpenMoHAA, built from source
# following upstream's docker/server recipe. No game data is included.
ARG OPENMOHAA_VERSION=v0.82.1

FROM debian:trixie-slim AS build
ARG OPENMOHAA_VERSION
RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates git cmake ninja-build clang flex bison zlib1g-dev libcurl4-openssl-dev && \
    rm -rf /var/lib/apt/lists/*
ENV CC=clang CXX=clang++
RUN git clone --depth 1 --branch "${OPENMOHAA_VERSION}" https://github.com/openmoh/openmohaa.git /src/openmohaa && \
    cmake -S /src/openmohaa -B /src/build -G Ninja -DBUILD_NO_CLIENT=1 -DCMAKE_BUILD_TYPE=Release \
      -DTARGET_LOCAL_SYSTEM=1 -DCMAKE_INSTALL_PREFIX=/opt/openmohaa && \
    cmake --build /src/build && cmake --install /src/build

FROM debian:trixie-slim
LABEL org.opencontainers.image.title="Medal of Honor: Allied Assault server (OpenMoHAA)" \
      org.opencontainers.image.source="https://github.com/danpowell88/mohaa-server"
RUN apt-get update && \
    apt-get install -y --no-install-recommends libcurl4t64 zlib1g ca-certificates && \
    rm -rf /var/lib/apt/lists/* && \
    useradd -r -u 10001 -m -d /home/mohaa -s /usr/sbin/nologin mohaa && mkdir -p /mohaa && chown mohaa:mohaa /mohaa
COPY --from=build /opt/openmohaa /opt/openmohaa
COPY entrypoint.sh server.cfg /opt/
RUN chmod 755 /opt/entrypoint.sh
ENV GAME_PORT=12203 \
    GAMESPY_PORT=12300 \
    TARGET_GAME=0 \
    HOSTNAME="MoH:AA" \
    EXTRA_ARGS=""
# /gamedata: read-only game folder with main/ (and mainta/, maintt/ for the expansions).
# /mohaa: home path (configs, logs, custom pk3s) - persisted.
VOLUME ["/mohaa"]
USER mohaa
EXPOSE 12203/udp 12300/udp
ENTRYPOINT ["/opt/entrypoint.sh"]
