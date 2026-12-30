#!/usr/bin/env bash
set -euo pipefail

exec npx skills@latest add olibartfast/ai-engineering-skills \
  --skill design-ai-systems \
  --skill audit-agent-platform \
  --skill select-opencode-free-models \
  --skill select-local-llm-models \
  --skill port-model-to-cpp \
  --yes \
  "$@"
