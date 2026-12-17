#!/bin/sh
# Startskript des Home-Assistant-Add-ons.
# - Persistenz: /app/config zeigt auf /config (addon_config, im File-Editor
#   unter /addon_configs/<slug>/ sichtbar), /app/data auf das Volume /data.
# - Neustart: Die Bridge beendet sich bei "Save & Restart" mit Exit-Code 0 und
#   erwartet einen Neustart durch Docker; hier übernimmt das die Schleife.
set -u

CONFIG_DIR=/config
LEGACY_CONFIG_DIR=/data/config
DATA_DIR=/data/data

mkdir -p "$CONFIG_DIR" "$DATA_DIR"

# Bis 0.3.0 lag die Konfiguration im internen Volume unter /data/config.
# Einmalig nach /config übernehmen, das alte Verzeichnis bleibt als Sicherung.
if [ -d "$LEGACY_CONFIG_DIR" ] && [ ! -e "$CONFIG_DIR/config.ini" ]; then
    echo "[addon] Übernehme Konfiguration aus $LEGACY_CONFIG_DIR nach $CONFIG_DIR ..."
    cp -an "$LEGACY_CONFIG_DIR/." "$CONFIG_DIR/" \
        && mv "$LEGACY_CONFIG_DIR" "$LEGACY_CONFIG_DIR.migrated"
fi

mkdir -p "$CONFIG_DIR/plugins"

# Verzeichnis aus dem Image durch einen Symlink auf das Volume ersetzen.
# Mitgelieferte Dateien (config.ini.example) werden übernommen, ohne
# vorhandene Dateien zu überschreiben.
link_dir() {
    src="$1"
    target="$2"
    if [ -d "$src" ] && [ ! -L "$src" ]; then
        cp -an "$src/." "$target/"
        rm -rf "$src"
    fi
    ln -sfn "$target" "$src"
}

link_dir /app/config "$CONFIG_DIR"
link_dir /app/data "$DATA_DIR"

export KX_DATA_DIR="$DATA_DIR"

HOST_IP="$(python -c 'import json; print(json.load(open("/data/options.json")).get("bridge_host_ip") or "")' 2>/dev/null)"
if [ -n "$HOST_IP" ]; then
    export BRIDGE_HOST_IP="$HOST_IP"
fi

cd /app || exit 1

# Ingress-Proxy für die Home-Assistant-Seitenleiste (Port 8099).
nginx -c /opt/kx-ingress/nginx.conf -g 'daemon off;' &
nginx_pid=$!

child=""
stop() {
    kill -TERM "$nginx_pid" 2>/dev/null
    if [ -n "$child" ]; then
        kill -TERM "$child" 2>/dev/null
        wait "$child" 2>/dev/null
    fi
    exit 0
}
trap stop TERM INT

while :; do
    python kobrax_moonraker_bridge.py "$@" &
    child=$!
    wait "$child"
    rc=$?
    if [ "$rc" -ne 0 ]; then
        echo "[addon] KX-Bridge mit Exit-Code $rc beendet." >&2
        kill -TERM "$nginx_pid" 2>/dev/null
        exit "$rc"
    fi
    echo "[addon] KX-Bridge hat einen Neustart angefordert – starte neu ..."
    sleep 1
done
