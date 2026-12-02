#!/usr/bin/env bash
# UDITO todo en un PC (sin cerebro Docker)
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
# shellcheck source=/dev/null
if [[ -f .env ]]; then set -a; source .env; set +a; fi
export UDITO_KNOWLEDGE_CORE="${UDITO_KNOWLEDGE_CORE:-$ROOT/04_KNOWLEDGE_CORE}"
export HF_HOME="${HF_HOME:-$ROOT/data/huggingface}"
export UDITO_RAG_CONFIG="${UDITO_RAG_CONFIG:-$ROOT/01_SERVICES/rag-engine/config/rag_config.jetson.json}"
export CUDA_VISIBLE_DEVICES="${CUDA_VISIBLE_DEVICES:-}"
exec .venv/bin/python -u 01_SERVICES/voice-face-engine/udito_standalone.py
