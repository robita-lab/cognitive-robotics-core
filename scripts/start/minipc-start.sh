#!/usr/bin/env bash
# Comando principal UDITO — 100 % offline 
# Uso: ./scripts/start/mini_pc_start.sh   o   ./UDITO   desde $(UDITO_ROOT)

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
mkdir -p logs
chmod u+rwx logs 2>/dev/null || true

export UDITO_MODE=offline
export UDITO_VERBOSE="${UDITO_VERBOSE:-0}"

# Guardar flags de la línea de comandos (source .env no debe pisarlos)
_CLI_SKIP_PREPARE="${UDITO_SKIP_PREPARE:-}"
_CLI_CLEANUP="${UDITO_CLEANUP_PROJECT:-}"

# shellcheck source=/dev/null
if [[ -f "$DEVICE_PATH/.env" ]]; then set -a; source "$DEVICE_PATH/.env"; set +a; fi
[[ -n "$_CLI_SKIP_PREPARE" ]] && export UDITO_SKIP_PREPARE="$_CLI_SKIP_PREPARE"
[[ -n "$_CLI_CLEANUP" ]] && export UDITO_CLEANUP_PROJECT="$_CLI_CLEANUP"

if command -v pactl >/dev/null; then
  _RS_SRC="${UDITO_PULSE_SOURCE:-alsa_input.usb-SEEED_ReSpeaker_4_Mic_Array__UAC1.0_-00.multichannel-input}"
  _RS_SNK="${UDITO_PULSE_SINK:-alsa_output.usb-SEEED_ReSpeaker_4_Mic_Array__UAC1.0_-00.analog-stereo}"
  _IN="${UDITO_AUDIO_INPUT:-}"
  _OUT="${UDITO_AUDIO_OUTPUT:-}"
  if [[ "${_IN,,}" == "respeaker" ]] || [[ "${_IN,,}" == "pulse" && "${_OUT,,}" == "respeaker" ]]; then
    pactl suspend-source "$_RS_SRC" 0 2>/dev/null || true
    pactl set-source-volume "$_RS_SRC" 100% 2>/dev/null || true
    pactl set-default-source "$_RS_SRC" 2>/dev/null || true
    echo "Audio: micrófono Pulse → $_RS_SRC"
  fi
  case "${_OUT,,}" in
    hdmi) SINK="alsa_output.platform-3510000.hda.hdmi-stereo" ;;
    respeaker) SINK="$_RS_SNK" ;;
    platform|placa) SINK="alsa_output.platform-sound.analog-stereo" ;;
    pulse) SINK="" ;;
    *) SINK="${UDITO_PULSE_SINK:-}" ;;
  esac
  if [[ -n "$SINK" ]]; then
    pactl suspend-sink "$SINK" 0 2>/dev/null || true
    pactl set-sink-volume "$SINK" 100% 2>/dev/null || true
    pactl set-default-sink "$SINK" 2>/dev/null || true
    echo "Audio: altavoz Pulse → $SINK"
  fi
fi


LOG="$ROOT/logs/run-standalone.log"
if [[ -e "$LOG" ]] && [[ ! -w "$LOG" ]]; then
  rm -f "$LOG" 2>/dev/null || true
fi
if ! touch "$LOG" 2>/dev/null || [[ ! -w "$LOG" ]]; then
  LOG="/tmp/udito-standalone.log"
  touch "$LOG" 2>/dev/null || true
fi

echo ""
echo "══════════════════════════════════════════════════════"
echo "  Principal UDITO — modo OFFLINE "
echo "  Di «${UDITO_WAKEWORD:-udito}» para activar. Mensajes en esta terminal."
echo "  Log: $LOG"
echo "  Ctrl+C para parar"
echo "══════════════════════════════════════════════════════"
echo ""

if [[ -w "$LOG" ]]; then
  exec > >(tee -a "$LOG") 2>&1
else
  echo "Aviso: no se puede escribir en $LOG — salida solo en esta terminal." >&2
fi
#exec "$ROOT/scripts/start/run-standalone.sh"

#if [[ -f /opt/ros/humble/setup.bash ]]; then
#  source /opt/ros/humble/setup.bash
#else
#  echo "ROS 2 Humble no encontrado. Instálalo con: ./scripts/setup/ros2-humble.sh"; exit 1
#fi
set -eo pipefail

#source /home/udito/src/cogintive-robotics-core/05_ROS2/ros2_ws/install/setup.bash
#source /home/udito/src/cognitive-robotics-core/05_ROS2/ros2_ws/install/setup.bash

ros2 launch central_control udito.launch.py