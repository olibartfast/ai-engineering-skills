# AI Engineering Skills

Portable agent skills in two domains: AI systems and AI coding workflows. Each skill can be installed independently with the skills CLI.

## Install globally for Codex

Run this command from any directory to make every skill in this repository available
to Codex across your projects. You need Node.js and `npx`.

```bash
npx --yes skills@latest add olibartfast/ai-engineering-skills --global --agent codex --skill '*' --yes
```

Open Codex in another project and type `$` to find the installed skills.
To install just one skill, replace `'*'` with its name. Omit `--global` only if you
want to install into the current project.

## Install

Install all skills with `npx skills@latest add olibartfast/ai-engineering-skills --all`.

Install a specific skill with `npx skills@latest add olibartfast/ai-engineering-skills --skill design-ai-systems --agent codex --yes`.

Install one complete domain with `./scripts/install-ai-systems-skills.sh` or `./scripts/install-ai-coding-workflow-skills.sh`. Pass `--global --agent codex` after either script name for a global Codex install. The legacy `./scripts/install-ai-engineering-skills.sh` entry point still installs the original five AI systems skills.

## Skill Catalog

### AI Systems

| Skill | Purpose |
| --- | --- |
| [`design-ai-systems`](ai-systems/design-ai-systems/) | Design, review, and evolve production AI systems around measurable business outcomes |
| [`audit-agent-platform`](ai-systems/audit-agent-platform/) | Audit persistent and multi-agent platforms across bursty compute, delegated auth, sandbox blast radius, and kill switches |
| [`select-opencode-free-models`](ai-systems/select-opencode-free-models/) | Verify free-model privacy, region, availability, limits, and deprecations before assigning agent roles |
| [`select-local-llm-models`](ai-systems/select-local-llm-models/) | Size and verify local GGUF, EXL3, FP8, and NVFP4 models against GPU VRAM or Mac unified memory using agentic benchmarks |
| [`port-model-to-cpp`](ai-systems/port-model-to-cpp/) | Port PyTorch or Python vision models to native C++ with frozen contracts, reproducible fixtures, and parity gates |

### AI Coding Workflows

| Skill | Purpose |
| --- | --- |
| [`select-project-skill-stack`](ai-coding-workflows/select-project-skill-stack/) | Recommend which skills to combine for a greenfield or brownfield project, in what order, and which to skip |
| [`choose-agent-workflow`](ai-coding-workflows/choose-agent-workflow/) | Recommend a coordination setup and its trade-offs without executing the workflow |
| [`orchestrate-ai-coding-workflows`](ai-coding-workflows/orchestrate-ai-coding-workflows/) | Design and execute model-replaceable coding workflows with explicit permissions, handoffs, and measurement |
| [`launch-subagents`](ai-coding-workflows/launch-subagents/) | Scope, isolate, launch, coordinate, and verify subagents during active coding sessions across harnesses |
| [`adapt-ai-assisted-teamwork`](ai-coding-workflows/adapt-ai-assisted-teamwork/) | Diagnose AI-era bottlenecks and redesign team composition, workflows, decision ownership, AI delegation, and review harnesses |
| [`select-development-methodologies`](ai-coding-workflows/select-development-methodologies/) | Select and layer demonstration-, behavior-, prompt-, test-, spec-, acceptance-, and eval-driven practices by risk and artifact type |
| [`apply-spec-driven-development`](ai-coding-workflows/apply-spec-driven-development/) | Develop features from living project and feature specs with thin phases and validation defined before implementation |
| [`manage-gitflow-workflow`](ai-coding-workflows/manage-gitflow-workflow/) | Manage Gitflow features, releases, and hotfixes with safe integration, tagging, and back-merges |
| [`manage-trunk-based-development`](ai-coding-workflows/manage-trunk-based-development/) | Integrate small changes into a releasable trunk with short-lived branches, feature flags, and trunk-first release fixes |
| [`generate-changelog`](ai-coding-workflows/generate-changelog/) | Draft Keep a Changelog release notes from git history with semver guidance |
| [`cleanup-merged-git-branches`](ai-coding-workflows/cleanup-merged-git-branches/) | Verify branches are merged into develop, then delete them locally and remotely |
| [`cleanup-brev-job-instances`](ai-coding-workflows/cleanup-brev-job-instances/) | Preserve completed job results, then delete and verify removal of the NVIDIA Brev instance |

## Manual Installation

Copy a complete skill directory into the skills directory used by your agent. Keep its references, scripts, and assets alongside `SKILL.md`.

```bash
cp -r ai-systems/design-ai-systems ~/.codex/skills/
cp -r ai-coding-workflows/launch-subagents ~/.codex/skills/
```

For the agent coordination guide, see [Choose Agent Workflow](ai-coding-workflows/choose-agent-workflow/README.md).

For C++ build and testing, see [C++ Engineering Skills](https://github.com/olibartfast/cpp-engineering-skills). For profiling and CPU/CUDA tuning, see [Performance Engineering Skills](https://github.com/olibartfast/performance-engineering-skills).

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


The AI coding workflow skill is based on
[AI Coding Workflows: From Cloud to Local](https://olibartfast.ninja/blog/ai-coding-workflows-cloud-to-local.html),
adapted into an agent skill rather than reproduced. It is based on and informed by the
DeepLearning.AI short course
[AI Coding Workflows: From Cloud to Local](https://www.deeplearning.ai/short-courses/ai-coding-workflows-from-cloud-to-local/)
and its [companion repository](https://github.com/https-deeplearning-ai/sc-ai-coding-workflows-files).

The subagent launch skill reconciles official subagent documentation for
[OpenCode V2](https://opencode.ai/docs/agents/),
[Claude Code](https://code.claude.com/docs/en/sub-agents), and
[OpenAI Codex](https://developers.openai.com/codex/agent-configuration/subagents.md) with
dependency-ordered wave execution and consensus-review patterns (such as
[`am-will/swarms`](https://github.com/am-will/swarms)), adapting them with single-writer git/file
isolation, parent-owned verification gates, and cross-harness caveats recorded in
[ai-coding-workflows/launch-subagents/references/sources.md](ai-coding-workflows/launch-subagents/references/sources.md).

The AI-assisted teamwork skill is based on the DeepLearning.AI short course
[Adapting Teamwork for AI-Assisted Software Development](https://www.deeplearning.ai/courses/adapting-teamwork-for-ai-assisted-software-development),
built in partnership with Microsoft and taught by Adrián González Sánchez. It adapts the
course's six-factor evaluation framework, team patterns, decision-ownership models, and
bottleneck interventions into a review workflow rather than reproducing the course. It is
further informed by Andrew Ng's [The Batch, Issue 349](https://www.deeplearning.ai/the-batch/issue-349),
[WSJ reporting on human-AI pods](https://www.wsj.com/cio-journal/your-work-team-is-now-a-pod-and-your-co-workers-are-ai-agents-f51994f5),
[Forbes Technology Council's pod commentary](https://www.forbes.com/councils/forbestechcouncil/2025/12/30/how-ai-first-pod-structures-are-reshaping-traditional-hierarchies),
[GeekWire's report on Nadella's "managers of infinite minds"](https://www.geekwire.com/2026/satya-nadellas-new-metaphor-for-the-ai-age-we-are-becoming-managers-of-infinite-minds),
[Agentic Engineering's AI harness article](https://newsletter.agentengineering.co/p/ai-harness-for-software-engineering),
the [Claude Code team's code-review practice](https://claude.dev/blog/solving-code-review-at-anthropic),
and a practitioner guide to layering [TDD, BDD, ADD, SDD, and EDD](https://dev.to/iamyuvaraj/tdd-bdd-add-sdd-edd-which-do-you-actually-need-a-practical-guide-for-the-ai-era-3n45).
The book [Managing AI Projects](https://www.oreilly.com/library/view/managing-ai-projects/9798341641006)
by Malini Jain Runtasewee and Adrián González Sánchez is included as further reading. Links,
usage notes, and evidence caveats are recorded in
[ai-coding-workflows/adapt-ai-assisted-teamwork/references/sources.md](ai-coding-workflows/adapt-ai-assisted-teamwork/references/sources.md).

The spec-driven development skill is based on
[AI Spec-Driven Development Workflow](https://olibartfast.ninja/blog/ai-spec-driven-development-workflow.html),
adapted into an agent skill rather than reproduced. It is also informed by the
DeepLearning.AI short course [Spec-Driven Development with Coding Agents](https://www.deeplearning.ai/short-courses/spec-driven-development-with-coding-agents/)
and its
[companion repository](https://github.com/https-deeplearning-ai/sc-spec-driven-development-files).

The development-methodology selection skill synthesizes a comparison of Demonstration-Driven,
Behavior-Driven, Prompt-Driven, Test-Driven, and Specification-Driven Development with
Yuvaraj's practitioner guide
[TDD, BDD, ADD, SDD, EDD: Which Do You Actually Need? A Practical Guide for the AI Era](https://dev.to/iamyuvaraj/tdd-bdd-add-sdd-edd-which-do-you-actually-need-a-practical-guide-for-the-ai-era-3n45)
(DEV Community, October 29, 2026), which adds Acceptance-Driven (ADD/ATDD) and Eval-Driven
Development. It treats the practices as complementary layers and records acronym and evidence
caveats in
[ai-coding-workflows/select-development-methodologies/references/sources.md](ai-coding-workflows/select-development-methodologies/references/sources.md).

The project skill stack selection skill is a routing synthesis over the catalog's own skills
and boundary notes. It selects, orders, and prunes greenfield and brownfield bundles rather
than adapting an external source; when the catalog changes, its skill names should be verified
against the tables above and the owning skills' boundary sections.

The Gitflow workflow skill is based on
[Atlassian's Gitflow Workflow tutorial](https://www.atlassian.com/git/tutorials/comparing-workflows/gitflow-workflow),
adapted into operational guidance with explicit safety and verification gates. It retains
the tutorial's warning that Gitflow is a legacy workflow rather than a default for modern CI/CD.

The trunk-based development skill is based on
[Atlassian's Trunk-based development guide](https://www.atlassian.com/continuous-delivery/continuous-integration/trunk-based-development)
and the [Trunk Based Development site](https://trunkbaseddevelopment.com/) by Paul Hammant
and contributors, including its guidance on short-lived change branches, branch for release,
and release from trunk. It also draws on Toptal's
[Trunk-based Development vs. Git Flow](https://www.toptal.com/developers/software/trunk-based-development-git-flow)
for decision trade-offs and the GitHub Flow comparison. It adds authorization boundaries,
trunk-first backport rules, and explicit local/remote/deployed verification steps.
