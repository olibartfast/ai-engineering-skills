---
name: select-project-skill-stack
description: Recommend which skills to combine for a greenfield or brownfield project, in what order, and which to skip. Use when planning a project skill bundle, choosing between specification-first and brownfield-adoption workflows, layering AI systems, git, and release skills conditionally, or checking that selected skills do not overlap or conflict. Use select-development-methodologies for verification-practice selection, choose-agent-workflow for task coordination topology, and adapt-ai-assisted-teamwork for team design.
---

# Select Project Skill Stack

Pick the smallest coherent set of skills for the project's starting state. The catalog is
layered: selectors advise, artifact skills specify and contract, execution skills run, and
domain skills add conditional depth. Installing every skill creates ceremony and overlapping
instructions; the goal is a short ordered bundle with explicit omissions.

## Boundary

- **This skill owns:** selecting, sequencing, and pruning the skill bundle for a greenfield,
  brownfield, or mixed project; naming conditional add-ons and skills to skip.
- **`select-development-methodologies` owns:** choosing TDD, BDD, ADD/ATDD, SDD, EDD, PDD, and
  Demonstration-Driven practices for a unit of work.
- **`apply-spec-driven-development` owns:** creating and maintaining spec artifacts, including
  the brownfield-adoption procedure.
- **`choose-agent-workflow` owns:** advice-only coordination topology for a task.
- **`orchestrate-ai-coding-workflows` owns:** long-lived workflow contracts, model routing,
  handoff packets, permissions, and controlled measurement.
- **`launch-subagents` owns:** operational subagent execution during an active session.
- **`adapt-ai-assisted-teamwork` owns:** team composition, decision ownership, and review
  harness redesign.
- **`design-ai-systems` and `audit-agent-platform` own:** production AI/ML architecture and
  persistent agent-platform safety respectively.
- **`manage-gitflow-workflow` and `manage-trunk-based-development` own:** branch and release
  mechanics.

## Compose by layer

| Layer | Purpose | Skills |
| --- | --- | --- |
| Intent and verification | Choose practices, then write and maintain specs | `select-development-methodologies`, `apply-spec-driven-development` |
| Coordination and execution | Choose topology, define the contract, run and verify work | `choose-agent-workflow`, `orchestrate-ai-coding-workflows`, `launch-subagents` |
| Team harness | Team composition, decision rights, review capacity | `adapt-ai-assisted-teamwork` |
| Version and release | One branch model plus release notes and optional branch cleanup | one of `manage-trunk-based-development` or `manage-gitflow-workflow`; `generate-changelog`; `cleanup-merged-git-branches` only for merged `develop` branches |
| AI systems and models (conditional) | AI architecture, agent-platform safety, model selection, model porting | `design-ai-systems`, `audit-agent-platform`, `select-opencode-free-models`, `select-local-llm-models`, `port-model-to-cpp` |

Selectors do not edit repositories or launch agents. Do not use `select-development-methodologies`
or `choose-agent-workflow` as substitutes for execution skills, and do not run an execution
skill without the authorization the user gave.

## Workflow

### 1. Classify the project and assumptions

Gather only what changes the bundle:

- **Starting state:** greenfield (no working system), brownfield (existing behavior and
  consumers), or mixed (new subsystem or rewrite inside an existing repo). Mixed projects use
  brownfield discipline at the repo boundary and greenfield feature packets for the new area.
- **Product kind:** ordinary software, AI/ML product, persistent or multi-agent platform, or a
  model-porting effort.
- **Coordination need:** solo or team; session-local or multi-session; one agent or independent
  work packages.
- **Existing conventions:** branch model, CI, tests, issue tracker, and release process.
- **Review and ownership:** who approves specs, accepts results, and owns rollback.

State assumptions when facts are missing. Verify recommended skill names against the catalog
before presenting them; do not invent skills.

### 2. Start from the four-skill core

For work executed by coding agents across sessions or handoffs, the default core is:

1. `select-development-methodologies` — choose the primary practice and supporting layers.
2. `apply-spec-driven-development` — create and maintain the artifacts for the selected work.
3. `orchestrate-ai-coding-workflows` — turn an approved phase into roles, permissions,
   handoff packets, acceptance, and measurement.
4. `launch-subagents` — execute bounded delegated work and verify it in the parent.

Add `choose-agent-workflow` only when the topology is uncertain or the user asks for advice on
one agent versus fan-out, pipeline, verification loop, or hierarchy. Skip it when work is
small, sequential, and clearly single-agent.

### 3. Apply the greenfield mode

Specification precedes code:

1. Use `select-development-methodologies` to choose the stack. The usual agent-built greenfield
   stack is **SDD + ADD/BDD + TDD (+ Demonstration-Driven where a concrete reference helps)**.
   Treat PDD as a drafting interface, not the durable source of truth. Add EDD only for
   statistical or AI-quality output.
2. Use `apply-spec-driven-development` to create the project constitution (`specs/mission.md`,
   `specs/tech-stack.md`, `specs/roadmap.md`) and one feature packet (`requirements.md`,
   `plan.md`, `validation.md`) with validation defined before implementation.
3. Hand the approved phase to `orchestrate-ai-coding-workflows` and `launch-subagents`.
4. For an ordinary greenfield repo, start with `manage-trunk-based-development`; add
   `generate-changelog` when the project begins cutting releases. Do not add
   `cleanup-merged-git-branches` unless the repository actually uses a merged `develop` branch.
5. If the product is an AI/ML system, run `design-ai-systems` up front and embed its
   requirements, architecture, evaluation, and phased roadmap into the spec artifacts.

### 4. Apply the brownfield mode

Existing behavior and consumers are primary evidence. Do not write an aspirational spec for
the whole codebase.

1. Use `apply-spec-driven-development` in its brownfield-adoption mode: inventory docs, tests,
   manifests, build config, history, and issues; reconstruct current behavior from evidence;
   label claims evidence, inference, or assumption; capture only stable, soon-to-be-touched
   boundaries; roadmap unfinished work; create feature packets only for active changes. Scale
   packets with the lightweight, standard, and high-assurance tiers.
2. Use `select-development-methodologies` before changing code. For behavior-preserving
   refactors, start with characterization tests; use Demonstration-Driven golden or reference
   checks where examples are clearer than prose; use BDD for domain behavior and ADD/ATDD when
   acceptance is disputed or implicit. SDD applies to the active change, not the entire legacy
   system.
3. Use `orchestrate-ai-coding-workflows` and `launch-subagents` to inspect repo and harness,
   keep the acceptance suite outside writer reach, start from clean known revisions, and isolate
   parallel edits with disjoint paths or worktrees.
4. Keep the repository's existing branch and release convention: use
   `manage-trunk-based-development` or `manage-gitflow-workflow` to operate it safely, never
   both as competing policies. Add `cleanup-merged-git-branches` only when merged branches target
   `develop`, and `generate-changelog` when release notes are needed.
5. If the existing system is a production AI/ML system, use `design-ai-systems` for an
   architecture review or evolution plan. If it is a persistent or multi-agent platform, use
   `audit-agent-platform` to audit and harden lifecycle, identity, blast radius, and kill
   switches before scaling.

### 5. Add conditional layers only when their trigger is true

| Trigger | Add | Do not add merely because |
| --- | --- | --- |
| AI/ML product, new or existing | `design-ai-systems` | The project uses AI coding agents; that is `orchestrate-ai-coding-workflows` |
| Persistent or multi-agent production platform | `audit-agent-platform` | The repo has subagents; audit is for persistent or multi-agent agent platforms, not ordinary coding-agent delegation |
| Choosing free OpenCode models for roles | `select-opencode-free-models` | You are already using a configured paid model |
| Choosing local quantized models against VRAM or unified memory | `select-local-llm-models` | You need any model; local serving must be a requirement |
| Porting a PyTorch/Python vision model to C++ with parity | `port-model-to-cpp` | You are building any AI product |
| Multiple people, shared review, or decision bottlenecks | `adapt-ai-assisted-teamwork` | The project has a team; `choose-agent-workflow` is for agent topology |
| Versioned releases | `generate-changelog` | Every commit needs a changelog |
| Completed NVIDIA Brev job instances | `cleanup-brev-job-instances` | Any cloud job runs; it is a cleanup step |
| Statistical or LLM output quality | EDD via `select-development-methodologies` | Code is deterministic and specifiable per input |

### 6. Check conflicts, overlap, and proportionality

- Only one branch model per repository: `manage-gitflow-workflow` **or**
  `manage-trunk-based-development`. Gitflow is a legacy workflow; do not choose it for a
  greenfield project without a concrete versioned-release need.
- `choose-agent-workflow` recommends; `orchestrate-ai-coding-workflows` defines the durable
  contract; `launch-subagents` executes. Keep the handoffs explicit.
- `select-project-skill-stack` routes the bundle; it does not choose individual development
  practices or write specs, install skills, edit files, or launch agents.
- `design-ai-systems` decides what AI system to build and why; `audit-agent-platform` checks
  whether a persistent agent platform is safe to run.
- Skip ceremony for typos and trivial fixes. Do not apply SDD packets, BDD scenarios, or EDD
  to every change; match artifacts and gates to the failure being prevented.
- Do not prescribe a full-brownfield documentation project before any code changes; adoption
  should pay for itself within the first two changes.
- Do not install skills during a recommendation-only request. If the user asks for install
  commands, use the repository's documented `npx skills@latest add ... --skill <name>` flow.

### 7. Return a concise recommendation

Cover:

1. **Classification and assumptions:** greenfield, brownfield, or mixed; product kind; team and
   coordination context; existing conventions.
2. **Start-now bundle:** ordered skills to install or activate for the current slice.
3. **Add later / skip:** conditional triggers and explicit omissions with brief reasons.
4. **First move:** the smallest concrete action for this slice.
5. **Artifacts and gates:** what will be created, who owns it, and how it proves the result.
6. **Conflicts and revisit trigger:** the overlap checks that matter and evidence that would
   change the bundle.

## Anti-patterns

- Installing every skill with `--all` for every project.
- Starting brownfield work by writing a full aspirational spec for the entire codebase.
- Starting greenfield agent work from an ephemeral chat prompt when multi-session handoffs are
  expected.
- Adding both git workflow skills, or letting a Gitflow cleanup skill loose on a trunk-based
  repository.
- Treating advisory selectors as execution skills.
- Recommending AI systems skills for every project merely because the catalog contains them.
- Adding team redesign or platform audits when the actual bottleneck is missing specs, tests,
  or verification.

## References

Load only when a detailed matrix or worked example is useful:

- [references/stack-composition.md](references/stack-composition.md) — full layer matrix,
  conditional triggers, worked greenfield and brownfield examples, and a first-week sequence.
