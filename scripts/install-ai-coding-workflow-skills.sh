#!/usr/bin/env bash
set -euo pipefail
exec npx skills@latest add olibartfast/ai-engineering-skills \
  --skill select-project-skill-stack \
  --skill orchestrate-ai-coding-workflows \
  --skill launch-subagents \
  --skill adapt-ai-assisted-teamwork \
  --skill choose-agent-workflow \
  --skill apply-spec-driven-development \
  --skill select-development-methodologies \
  --skill manage-gitflow-workflow \
  --skill manage-trunk-based-development \
  --skill generate-changelog \
  --skill cleanup-merged-git-branches \
  --skill cleanup-brev-job-instances \
  --yes "$@"
