#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "Uso: $0 <pasta_dos_artefatos> [nome_da_pasta_do_servidor]" >&2
    exit 1
fi

artifacts_dir="$(realpath "$1")"
server_dir="${2:-FXServer}"
server_path="$artifacts_dir/$server_dir"

if [[ ! -d "$server_path" ]]; then
    echo "Diretório do servidor não encontrado: $server_path" >&2
    exit 1
fi

config_path="$server_path/server.cfg"
if [[ ! -f "$config_path" ]]; then
    echo "Arquivo server.cfg não localizado em $config_path" >&2
    exit 1
fi

pushd "$server_path" >/dev/null

if [[ -x "run.sh" ]]; then
    echo "Iniciando servidor FiveM (Linux)"
    bash run.sh +exec server.cfg
elif [[ -x "FXServer.exe" ]]; then
    echo "Iniciando servidor FiveM (Windows)"
    wine FXServer.exe +exec server.cfg
else
    echo "Não foi possível localizar o executável do servidor." >&2
    exit 1
fi

popd >/dev/null
