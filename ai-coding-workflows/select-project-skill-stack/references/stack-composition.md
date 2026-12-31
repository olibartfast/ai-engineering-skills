# Stack Composition

Reference for `select-project-skill-stack`. Load when a detailed bundle, trade-off
explanation, or worked example is needed. The single routing table and workflow live in
[../SKILL.md](../SKILL.md); this file expands the comparison without inventing new rules.

## Layer matrix

| Capability | Greenfield | Brownfield | Shared guardrail |
| --- | --- | --- | --- |
| Specification | `apply-spec-driven-development`: build the constitution, roadmap, and feature packet before code; validation before implementation | `apply-spec-driven-development` brownfield adoption: inventory, reconstruct from evidence, label provenance, capture stable touched boundaries only, packet per active change | Never write speculative packets for roadmap items |
| Practice selection | `select-development-methodologies`: SDD + ADD/BDD + TDD (+ DemoDD) for agent-built work; PDD drafts but is not truth; EDD only for statistical quality | `select-development-methodologies`: characterization TDD first for refactors, DemoDD golden/reference cases, BDD for domain behavior, ADD/ATDD for disputed done, SDD per active change | Choose the smallest stack that exposes the top failure |
| Topology advice | `choose-agent-workflow` only when the coordination choice is unclear; start with the simplest setup | Same, plus read-only fan-out for mapping unfamiliar code and one integration owner | Advice only; it does not launch agents |
| Contract and execution | `orchestrate-ai-coding-workflows` defines roles, permissions, handoff packets, acceptance, and measurement; `launch-subagents` executes | Same, plus inspect repo and harness first, protect acceptance checks, start clean, isolate parallel writes | Keep checks outside the writer's reach and verify in the parent |
| Team harness | `adapt-ai-assisted-teamwork` when multiple people, decision rights, or review capacity matter | Same; especially when AI coding has moved the bottleneck to review, integration, or planning | Optional for a solo, simple project |
| Version and release | `manage-trunk-based-development` is the default for new CI/CD work; `generate-changelog` when releases start | Preserve the existing convention: `manage-trunk-based-development` or `manage-gitflow-workflow`; `cleanup-merged-git-branches` only for merged `develop` branches; `generate-changelog` when needed | One branch model per repository; Gitflow is legacy |
| AI systems and models | `design-ai-systems` up front for an AI/ML product; `audit-agent-platform` for design-time stress testing of persistent/multi-agent platforms; model selectors when assigning roles | `design-ai-systems` for architecture review or evolution; `audit-agent-platform` before scaling an existing persistent platform; model selectors as needed | Conditional on product kind, not on using coding agents |

## Core bundles

### Greenfield starter bundle

Ordered: `select-development-methodologies` -> `apply-spec-driven-development` ->
`orchestrate-ai-coding-workflows` -> `launch-subagents`.

- Add `choose-agent-workflow` if the user asks how to coordinate the work or topology is not
  obvious.
- Add `manage-trunk-based-development` and later `generate-changelog` for a normal new repo.
- Add `design-ai-systems` before the spec work if the product itself is an AI/ML system.
- Defer `adapt-ai-assisted-teamwork` until team size or review bottlenecks justify it.
- Skip `cleanup-merged-git-branches`, `audit-agent-platform`, `port-model-to-cpp`, and model
  selectors unless their trigger applies.

### Brownfield starter bundle

Ordered: `apply-spec-driven-development` (brownfield adoption) ->
`select-development-methodologies` (often characterization tests first) ->
`orchestrate-ai-coding-workflows` -> `launch-subagents`.

- Add `choose-agent-workflow` for read-only fan-out or topology questions.
- Use `manage-gitflow-workflow` or `manage-trunk-based-development` to match the repository,
  not to replace its convention during an unrelated change.
- Add `cleanup-merged-git-branches` only after verifying branches merged into `develop`.
- Add `audit-agent-platform` for an existing persistent or multi-agent platform.
- Add `design-ai-systems` for an existing production AI/ML system that needs review or an
  evolution plan.
- Skip a full-codebase spec rewrite; capture the hot boundaries and active change only.

## Mixed projects

Classify per unit of work rather than once for the whole organization. A new module inside an
existing repository is **brownfield at the repo boundary** (inventory, existing checks,
consumers, branch rules) and **greenfield for the new module** (constitution-aligned feature
packet, validation before code). A rewrite that must coexist with a live system is also mixed:
protect current behavior with characterization or golden checks while specifying the new
contract in a feature packet. If the user gives only a partial description, state the
classification assumption and ask only for missing facts that would change the bundle.

## Conditional AI systems and operations

| Capability needed | Skill | Greenfield use | Brownfield use |
| --- | --- | --- | --- |
| End-to-end AI/ML architecture, data, serving, evaluation, economics | `design-ai-systems` | New design framed around measurable outcomes and a phased roadmap | Architecture review, decision analysis, or evolution plan without assuming a rewrite |
| Safety of a persistent single- or multi-agent platform | `audit-agent-platform` | Stress-test the proposal across lifecycle, delegated auth, sandbox blast radius, and kill switches | Audit orchestration, tools, MCP servers, memory, or sub-agent code; harden by blast radius |
| Free OpenCode model selection for agent roles | `select-opencode-free-models` | When assigning roles to verified free models | When re-verifying existing free-model assignments |
| Local model and quantization selection | `select-local-llm-models` | When local serving, privacy, or VRAM constraints are requirements | When revisiting local worker routing or hardware fit |
| PyTorch/Python vision model port to C++ | `port-model-to-cpp` | Only for the porting effort itself, with frozen contracts and parity gates | When auditing or continuing an existing port |
| Brev instance cleanup | `cleanup-brev-job-instances` | After the job completes, preserving results first | Same |

## Worked examples

### 1. Greenfield web app built by a coding agent across sessions

- **Classification:** greenfield, ordinary software, solo or small team, no existing branch
  convention.
- **Start now:** `select-development-methodologies` for an SDD + ADD/BDD + TDD stack (add
  DemoDD if a concrete reference output clarifies the contract), `apply-spec-driven-development`
  for the constitution and first feature packet, then `orchestrate-ai-coding-workflows` and
  `launch-subagents` for one approved slice.
- **Version and release:** `manage-trunk-based-development`; add `generate-changelog` at the
  first release.
- **Skip for now:** `choose-agent-workflow` while the work is small and sequential;
  `cleanup-merged-git-branches`; `audit-agent-platform`; `port-model-to-cpp`.
- **Revisit:** add `choose-agent-workflow` and a flat fan-out once independent modules can be
  reviewed in parallel; add `design-ai-systems` if the app gains a core AI/ML feature.

### 2. Brownfield legacy service with a behavior-preserving refactor

- **Classification:** brownfield, existing consumers and behavior, repository already uses
  Gitflow with `develop`.
- **Start now:** `apply-spec-driven-development` in brownfield mode limited to the hot boundary
  being changed; `select-development-methodologies` for characterization TDD before the
  refactor (plus DemoDD golden outputs if behavior is clearer as examples); then
  `orchestrate-ai-coding-workflows` and `launch-subagents` with the acceptance suite protected
  and the tree clean.
- **Version and release:** operate the existing convention with `manage-gitflow-workflow`;
  run `cleanup-merged-git-branches` only after verifying the branch merged into `develop`.
- **Skip:** `manage-trunk-based-development` (do not switch models mid-change);
  `audit-agent-platform` (not an agent platform); `port-model-to-cpp`.
- **Revisit:** if untested legacy seams keep breaking, expand characterization tests around the
  next touched boundary rather than documenting the whole system up front.

### 3. Brownfield production multi-agent platform

- **Classification:** brownfield, persistent multi-agent platform in production.
- **Start now:** `audit-agent-platform` to profile topology and audit lifecycle, delegated
  authorization, blast radius, and kill switches; `design-ai-systems` for architecture review or
  an evolution plan; then `apply-spec-driven-development` brownfield mode for hardening changes
  with acceptance criteria, verification layers, and controlled execution through
  `orchestrate-ai-coding-workflows` and `launch-subagents`.
- **Version and release:** keep the repository's existing convention; use
  `manage-gitflow-workflow` or `manage-trunk-based-development` only as its operating guide.
- **Skip:** `port-model-to-cpp` unless a model port is actually in scope.

### 4. Greenfield AI product with a statistical-quality component

- **Classification:** greenfield, AI/ML product, agent-built.
- **Start now:** `design-ai-systems` first, then `select-development-methodologies` with
  SDD + ADD/BDD + TDD for specifiable code and EDD for the statistical component, then
  `apply-spec-driven-development` to capture the resulting artifacts; use
  `orchestrate-ai-coding-workflows` and `launch-subagents` to execute.
- **Add if triggered:** `select-local-llm-models` for constrained local inference,
  `select-opencode-free-models` for free cloud role routing, `audit-agent-platform` if the
  product exposes a persistent agent platform.
- **Revisit:** re-run EDD error analysis as new traces arrive; add `adapt-ai-assisted-teamwork`
  if review capacity becomes the bottleneck.

## First-week sequence

1. Install or activate the core bundle for the project's mode; leave conditional skills out
   until triggered.
2. Write the first spec packet with validation, or inventory the existing system and pin
   current behavior with characterization checks.
3. Run one approved slice through the contract and execution skills; keep acceptance outside
   the writer's reach.
4. Retro after the first 2-3 changes: drop artifacts or skills nobody used and add a layer only
   when a real failure escaped or a trigger above became true.

## Recommendation worksheet

```text
Project classification (greenfield / brownfield / mixed):
Product kind (ordinary / AI/ML / persistent agent platform / model port):
Team and coordination context:
Existing conventions (branch model, tests, CI, release):
Start-now bundle (ordered):
Add-later triggers:
Explicitly skip (and why):
First move for this slice:
Artifacts and gates (owner, command, independence rule):
Conflicts or overlap checked:
Revisit trigger:
```
