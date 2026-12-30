# AI Engineering Skills

Portable agent skills for AI system design, model selection, model porting, and agent platform
auditing. Each package contains a `SKILL.md` and can be installed independently in compatible
coding agents.

`port-model-to-cpp` lives in this repository because model parity is its primary goal. The C++
repository links here for parity-first model ports, while
[olibartfast/cpp-engineering-skills](https://github.com/olibartfast/cpp-engineering-skills)
provides the complementary build, layout, dependency, testing, and hardening skills.
[olibartfast/performance-engineering-skills](https://github.com/olibartfast/performance-engineering-skills)
provides optimization and profiling once parity is proven.

## Install with `npx`

Install every skill in this repository for every agent supported by the
[`skills`](https://github.com/vercel-labs/skills) CLI:

```bash
npx skills@latest add olibartfast/ai-engineering-skills --all
```

List the available skills without installing them:

```bash
npx skills@latest add olibartfast/ai-engineering-skills --list
```

Install model porting for all supported agents:

```bash
npx skills@latest add olibartfast/ai-engineering-skills \
  --skill port-model-to-cpp \
  --agent '*' \
  --yes
```

Install all skills for a specific agent:

```bash
npx skills@latest add olibartfast/ai-engineering-skills \
  --skill '*' \
  --agent codex \
  --yes
```

Project installation is the default. Add `--global` to make the selected skills available to the
selected agents across all projects.

### Install all AI engineering skills with the bundled script

```bash
./scripts/install-ai-engineering-skills.sh
```

The script installs non-interactively into the current project without hardcoding an agent.
Pass additional supported `skills add` options after the script name; for example:

```bash
./scripts/install-ai-engineering-skills.sh --global
./scripts/install-ai-engineering-skills.sh --agent codex
./scripts/install-ai-engineering-skills.sh --agent '*'
```

## Skill Catalog

### AI System Design and Agent Platforms

| Skill | Purpose |
| --- | --- |
| [`design-ai-systems`](design-ai-systems/) | Design, review, and evolve production AI systems around measurable business outcomes |
| [`audit-agent-platform`](audit-agent-platform/) | Audit persistent and multi-agent platforms across bursty compute, delegated auth, sandbox blast radius, and kill switches |

### Model Selection

| Skill | Purpose |
| --- | --- |
| [`select-opencode-free-models`](select-opencode-free-models/) | Verify free-model privacy, region, availability, limits, and deprecations before assigning agent roles |
| [`select-local-llm-models`](select-local-llm-models/) | Size and verify local GGUF, EXL3, FP8, and NVFP4 models against GPU VRAM or Mac unified memory using agentic benchmarks |

### Model Porting

| Skill | Purpose |
| --- | --- |
| [`port-model-to-cpp`](port-model-to-cpp/) | Port PyTorch or Python vision models to native C++ with frozen contracts, reproducible fixtures, and parity gates |

## Manual installation

If `npx` is unavailable, copy one complete skill directory into the skills directory recognized
by your agent:

```bash
cp -r design-ai-systems ~/.codex/skills/
cp -r port-model-to-cpp ~/.codex/skills/
```

Keep the complete package together, including `SKILL.md`, `agents/`, and any `references/`,
`scripts/`, or `assets/` directories.

## Sources

The agent platform audit skill operationalizes Katelyn Lesse's
[The new set of problems for engineers to solve](https://www.katelynlesse.com/blog/new-problems-for-engineers-to-solve)
into a review and hardening checklist, adapted rather than reproduced. It covers
bursty stateful infrastructure, delegated authorization, sandbox blast radius,
and observability with kill switches for persistent multi-agent systems.

The OpenCode free-model skill is based on
[OpenCode Console models](https://opencode.ai/docs/console/models/) and live
reachability probes. Free-model terms, regional availability, and the catalog
change frequently, so the skill records a dated snapshot and requires
re-verification rather than pinning a permanent recommendation.

The local-model selection skill is based on the
[OpenEvals Local LLM Leaderboard](https://huggingface.co/spaces/OpenEvals/local-llm-leaderboard),
its methodology, and [`NielsRogge/harbor-hf-jobs`](https://github.com/NielsRogge/harbor-hf-jobs).
The leaderboard benchmarks specific quants, engines, and hardware configurations
on DeepSWE and Terminal-Bench, and its index is a preview that updates
frequently; the skill records a dated snapshot and requires live re-verification
rather than pinning a permanent recommendation.
