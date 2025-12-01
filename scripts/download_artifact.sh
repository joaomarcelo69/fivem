#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 ]]; then
    echo "Uso: $0 <linux|windows> <destino> [build]" >&2
    exit 1
fi

platform="$1"
destination="$2"
build="${3:-recommended}"

case "$platform" in
    linux)
        base_url="https://runtime.fivem.net/artifacts/fivem/build_proot_linux/master"
        archive_prefix="fx.tar.xz"
        ;;
    windows)
        base_url="https://runtime.fivem.net/artifacts/fivem/build_server_windows/master"
        archive_prefix="server.zip"
        ;;
    *)
        echo "Plataforma inválida: $platform" >&2
        exit 1
        ;;
esac

if [[ "$build" == "recommended" ]]; then
    build=$(curl -fsSL "https://changelogs-live.fivem.net/api/changelog/versions/${platform}/server" \
        | grep -o 'recommended.*"version" *: *"[^"]*"' \
        | head -n1 \
        | sed -E 's/.*"version" *: *"([^"]*)"/\1/')
    if [[ -z "$build" ]]; then
        echo "Não foi possível determinar a build recomendada." >&2
        exit 1
    fi
fi

artifact_url="${base_url}/${build}/${archive_prefix}"

echo "Baixando artefato ${artifact_url}"
mkdir -p "$destination"
cd "$destination"

if [[ "$platform" == "linux" ]]; then
    curl -#fSL "$artifact_url" -o fx.tar.xz
    tar xf fx.tar.xz
    rm fx.tar.xz
else
    curl -#fSL "$artifact_url" -o server.zip
    unzip -oq server.zip
    rm server.zip
fi

echo "Artefatos extraídos em $destination"
