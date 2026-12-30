# AI Engineering Skills

Portable skills for building AI systems and using AI to build software. Each package can be installed independently with the skills CLI.

## Install

Install every skill:

```bash
npx skills@latest add olibartfast/ai-engineering-skills --all
```

Install by domain with the bundled scripts:

```bash
./scripts/install-ai-systems-skills.sh
./scripts/install-ai-coding-workflow-skills.sh
```

Pass CLI options such as `--global` or `--agent codex` after either script name.

## AI Systems

Design and audit AI systems, choose hosted or local models, and port models to C++ with output parity.

- `ai-systems/design-ai-systems`
- `ai-systems/audit-agent-platform`
- `ai-systems/select-opencode-free-models`
- `ai-systems/select-local-llm-models`
- `ai-systems/port-model-to-cpp`

## AI Coding Workflows

Choose development methods, coordinate coding agents and teams, use living specs, and manage delivery.

- `ai-coding-workflows/choose-agent-workflow`
- `ai-coding-workflows/orchestrate-ai-coding-workflows`
- `ai-coding-workflows/launch-subagents`
- `ai-coding-workflows/adapt-ai-assisted-teamwork`
- `ai-coding-workflows/select-development-methodologies`
- `ai-coding-workflows/apply-spec-driven-development`
- `ai-coding-workflows/manage-gitflow-workflow`
- `ai-coding-workflows/manage-trunk-based-development`
- `ai-coding-workflows/generate-changelog`
- `ai-coding-workflows/cleanup-merged-git-branches`
- `ai-coding-workflows/cleanup-brev-job-instances`

For C++ build, architecture and testing see [cpp-engineering-skills](https://github.com/olibartfast/cpp-engineering-skills). For profiling and CPU/CUDA tuning see [performance-engineering-skills](https://github.com/olibartfast/performance-engineering-skills).

## Sources

The skills adapt the sources documented in each package. Model parity guidance is informed by the original C++ inference work. The workflow skills cite the source material in their references and retain the original installation and verification guidance.
