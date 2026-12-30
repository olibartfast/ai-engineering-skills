# Engineering Workflow Skills

Portable agent skills for agent orchestration, spec-driven development, team practices,
development methodology selection, Git workflows, and job/branch cleanup. Each package contains
a `SKILL.md` and can be installed independently in compatible coding agents.

Related repositories:

- [olibartfast/ai-engineering-skills](https://github.com/olibartfast/ai-engineering-skills)
  for AI system design, agent platform auditing, model selection, and model porting
- [olibartfast/cpp-engineering-skills](https://github.com/olibartfast/cpp-engineering-skills)
  for C++ architecture, CMake, dependencies, testing, and hardening
- [olibartfast/performance-engineering-skills](https://github.com/olibartfast/performance-engineering-skills)
  for CPU and CUDA profiling and optimization

## Install with `npx`

Install every skill in this repository for every agent supported by the
[`skills`](https://github.com/vercel-labs/skills) CLI:

```bash
npx skills@latest add olibartfast/engineering-workflow-skills --all
```

List the available skills without installing them:

```bash
npx skills@latest add olibartfast/engineering-workflow-skills --list
```

Install one skill for all supported agents:

```bash
npx skills@latest add olibartfast/engineering-workflow-skills \
  --skill launch-subagents \
  --agent '*' \
  --yes
```

Install all skills for a specific agent:

```bash
npx skills@latest add olibartfast/engineering-workflow-skills \
  --skill '*' \
  --agent codex \
  --yes
```

Project installation is the default. Add `--global` to make the selected skills available to the
selected agents across all projects.

### Install all engineering workflow skills with the bundled script

```bash
./scripts/install-engineering-workflow-skills.sh
```

The script installs non-interactively into the current project without hardcoding an agent.
Pass additional supported `skills add` options after the script name; for example:

```bash
./scripts/install-engineering-workflow-skills.sh --global
./scripts/install-engineering-workflow-skills.sh --agent codex
./scripts/install-engineering-workflow-skills.sh --agent '*'
```

## Skill Catalog

### Agent Orchestration and Team Practices

| Skill | Purpose |
| --- | --- |
| [`orchestrate-ai-coding-workflows`](orchestrate-ai-coding-workflows/) | Design and execute model-replaceable coding workflows with explicit permissions, handoffs, and measurement |
| [`launch-subagents`](launch-subagents/) | Scope, isolate, launch, coordinate, and verify subagents during active coding sessions across harnesses |
| [`adapt-ai-assisted-teamwork`](adapt-ai-assisted-teamwork/) | Diagnose AI-era bottlenecks and redesign team composition, workflows, decision ownership, AI delegation, and review harnesses |
| [`choose-agent-workflow`](choose-agent-workflow/) | Recommend a coordination setup and its trade-offs without executing the workflow |
| [`select-development-methodologies`](select-development-methodologies/) | Select and layer demonstration-, behavior-, prompt-, test-, spec-, acceptance-, and eval-driven practices by risk and artifact type |

For an explanation of multi-tier pyramids and their alternatives, read the
[agent coordination workflow guide](choose-agent-workflow/README.md).

### Spec-Driven Development

| Skill | Purpose |
| --- | --- |
| [`apply-spec-driven-development`](apply-spec-driven-development/) | Develop features from living project and feature specs with thin phases and validation defined before implementation |

### Git Workflows and Cleanup

| Skill | Purpose |
| --- | --- |
| [`manage-gitflow-workflow`](manage-gitflow-workflow/) | Manage Gitflow features, releases, and hotfixes with safe integration, tagging, and back-merges |
| [`manage-trunk-based-development`](manage-trunk-based-development/) | Integrate small changes into a releasable trunk with short-lived branches, feature flags, and trunk-first release fixes |
| [`generate-changelog`](generate-changelog/) | Draft Keep a Changelog release notes from git history with semver guidance |
| [`cleanup-merged-git-branches`](cleanup-merged-git-branches/) | Verify branches are merged into develop, then delete them locally and remotely |
| [`cleanup-brev-job-instances`](cleanup-brev-job-instances/) | Preserve completed job results, then delete and verify removal of the NVIDIA Brev instance |

## Manual installation

If `npx` is unavailable, copy one complete skill directory into the skills directory recognized
by your agent:

```bash
cp -r launch-subagents ~/.codex/skills/
cp -r manage-gitflow-workflow ~/.codex/skills/
```

Keep the complete package together, including `SKILL.md`, `agents/`, and any `references/`,
`scripts/`, or `assets/` directories.

## Sources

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
[launch-subagents/references/sources.md](launch-subagents/references/sources.md).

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
[adapt-ai-assisted-teamwork/references/sources.md](adapt-ai-assisted-teamwork/references/sources.md).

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
[select-development-methodologies/references/sources.md](select-development-methodologies/references/sources.md).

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
