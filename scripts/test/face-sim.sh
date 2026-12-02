#!/usr/bin/env bash
# Ventana que simula la pantalla de ojos de UDITO (lee emociones del pipeline).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
PY="${ROOT}/.venv/bin/python"
ADAPTER="${ROOT}/01_SERVICES/voice-face-engine"

[[ -x "$PY" ]] || { echo "Falta .venv — ejecuta ./scripts/setup/jetson.sh"; exit 1; }

"$PY" -c "import pygame" 2>/dev/null || {
  echo "==> Instalando pygame (solo para simulación de pantalla)..."
  "$PY" -m pip install pygame
}

export DISPLAY="${DISPLAY:-:0}"
export UDITO_SPEECH_EVENT_FILE="${UDITO_SPEECH_EVENT_FILE:-/tmp/udito_speech_out.json}"
export UDITO_WAKEWORD_EVENT_FILE="${UDITO_WAKEWORD_EVENT_FILE:-/tmp/udito_wakeword.json}"
export UDITO_FACE_BACKEND="${UDITO_FACE_BACKEND:-sim}"

MODE=()
[[ "${1:-}" == "--wakeword" ]] && MODE=(--wakeword)

exec "$PY" "$ADAPTER/udito_face.py" "${MODE[@]}"
