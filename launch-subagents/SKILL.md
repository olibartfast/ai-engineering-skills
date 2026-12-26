---
name: launch-subagents
description: Launch, scope, isolate, coordinate, and verify subagents during an active coding session across OpenCode, Claude Code, Codex, and similar harnesses. Use when deciding whether to delegate versus work inline, fanning out parallel exploration or multi-angle reviews, executing dependency-ordered waves or worktree-isolated parallel edits, writing self-contained handoff prompts, handling background completions, or integrating subagent results. Use choose-agent-workflow for advice-only topology selection and orchestrate-ai-coding-workflows for long-lived model-replaceable workflow contracts, permission policies, and controlled measurement.
---

# Launch Subagents

Treat subagent spawning as a deliberate operational lever for **context isolation**,
**independent parallelism**, and **role separation** — not an automatic default. Every spawned
subagent carries fixed overhead (cold start, prompt framing, token spend, and parent integration
work). Launch subagents only when that investment pays off, isolate writes so parallel work
cannot collide, and keep verification and integration in the parent session.

## Boundary

- **This skill owns:** operational execution of subagents during an active session — deciding
  whether to spawn or stay inline, choosing a launch pattern, planning dependency-ordered waves,
  writing self-contained handoff prompts, isolating writes (disjoint ownership or git worktrees),
  handling background completions and resumptions, and verifying and integrating child outputs.
- **`choose-agent-workflow` owns:** advice-only coordination recommendations (single agent vs.
  code-driven workflow vs. fan-out vs. hierarchy) when the user wants guidance without launching
  agents or modifying files.
- **`orchestrate-ai-coding-workflows` owns:** long-lived, model-replaceable repository contracts
  (intent, constraints, roadmap, immutable acceptance suite), per-phase deny-by-default agent
  definitions, local-inference egress audits, and controlled attempt-log measurements.
- **`apply-spec-driven-development` owns:** requirements discovery and living project/feature
  specifications before implementation waves begin.
- **`select-opencode-free-models` / `select-local-llm-models` own:** choosing and verifying free
  or local models and quantizations when routing subagent roles to distinct models.
- **`audit-agent-platform` owns:** security, sandboxing, delegated auth, and kill-switch audits
  for persistent or production multi-agent platforms.

## 1. Gate: Spawn vs. Stay Inline

Before launching any subagent, verify that delegation beats working directly in the parent:

- **Stay inline (do not spawn) when:**
  - the task touches 1–3 known files or needs tight interactive back-and-forth;
  - steps are strictly sequential and share dense, evolving debugging state;
  - the same model would re-read the exact same files only to return a summary that costs more
    than inspecting them directly once.
- **Launch subagent(s) when:**
  - **Context protection:** noisy codebase exploration, log triage, documentation lookup, or
    large test output would pollute the parent's working context.
  - **Independent fan-out:** two or more decoupled searches, reviews, or disjoint work packages
    can execute concurrently without overlapping state.
  - **Role or model separation:** a read-only explorer, focused implementer, or independent
    reviewer benefits from fresh context or a distinct configured model/tool profile.
  - **Dependency-ordered waves:** a multi-task plan has explicit dependencies (`depends_on`) where
    unblocked tasks can execute in parallel waves separated by verification gates.

## 2. Inspect Runtime Capabilities and Git State

Never assume harness capabilities or disturb pre-existing user work:

1. **Check the harness surface:** confirm which built-in or custom subagent types exist, whether
   subagents run asynchronously in the background, whether permissions are harness-enforced or
   advisory, whether worktree isolation or conversation forks are supported, and any concurrency
   or depth limits. See [references/harness-mapping.md](references/harness-mapping.md).
2. **Check the working tree before write delegation:** run `git status --short --branch`. If
   unrelated dirty changes exist, never revert, stash, or overwrite them automatically. Use
   isolated git worktrees or restrict writers to verified untouched paths.
3. **Check authorization boundaries:** do not spawn subagents to push branches, open PRs, install
   dependencies, or run destructive commands unless explicitly authorized by the user.

## 3. Select the Launch Pattern

Use the simplest pattern that matches the dependency structure:

| Work shape | Launch pattern | Concurrency and isolation | Parent verification gate |
| --- | --- | --- | --- |
| Broad search, subsystem mapping, log or doc triage | **Read-only fan-out** | Parallel read-only subagents (one per question or subsystem) | Cross-check cited `file:line` evidence before making decisions |
| PR review, risk audit, or second opinion | **Parallel perspective review** | Parallel read-only reviewers by lens (correctness, security, tests; optionally distinct configured models) | Verify findings against actual code; synthesize consensus vs. contradictions |
| Independent edits to strictly disjoint files | **Disjoint-path fan-out** | Parallel writers with explicit non-overlapping writable paths; **parent owns git and shared files** | Check `git status`/`git diff` scope compliance; run full build and tests |
| Parallel edits that may touch shared files, build artifacts, or branches | **Worktree-isolated writers** | One isolated git worktree and branch per writer | Verify each worktree; integrate diffs in parent; remove temporary worktrees |
| Multi-step plan with explicit task dependencies | **Dependency-ordered waves** | Group unblocked tasks (`depends_on` satisfied) per wave; parallel within a wave, sequential between waves | **Wave gate:** inspect diffs, run build/tests, and check plan gaps before launching wave `N+1` |
| High-risk or error-prone implementation | **Generator + independent verifier** | Writer implements; fresh read-only reviewer or test runner checks against requirements | Bound fix loops (typically 2–3 passes); escalate remaining defects to user |

Keep concurrency and delegation depth bounded:

- Start with **2–4 concurrent subagents**; increase only when tasks are genuinely decoupled and
  within harness concurrency and API rate limits.
- Default to **depth 1** (parent -> subagent). Avoid recursive subagent trees unless a delegated
  area genuinely needs its own local coordination and the harness permits nested spawning.

## 4. Write Self-Contained Handoff Prompts

A fresh subagent sees **none** of the parent conversation history (unless your harness explicitly
launches a forked-context subagent). Write prompts so the child spends tokens executing, not
rediscovering context the parent already has:

1. **Objective and deliverable:** state one bounded goal and the exact return structure (concise
   findings with `file:line`, changed files + check results, or structured verdict).
2. **Authoritative context:** give exact starting file paths, symbols, interfaces, line ranges,
   decisions already made, and hard constraints. Point to files rather than pasting large blobs;
   restate critical repo rules if built-in explorers skip instruction files (for example, Claude
   Code's `Explore` skips `CLAUDE.md`).
3. **Explicit ownership boundary (required for writers):**
   - **Writable paths:** exact files or directories this child owns — nothing else.
   - **Read-only paths:** interfaces, specs, shared plan files, and acceptance tests that must not
     be edited or weakened.
   - **Adjacent sibling scope:** one line noting what parallel siblings own so the child does not
     duplicate work or edit neighbor files.
4. **Permitted commands and checks:** name the exact targeted build/test/lint commands to run (or
   state read-only). For parallel writers sharing a working tree, explicitly forbid `git commit`,
   `git push`, `git checkout`, and edits to shared plan/status files.
5. **Stop and escalate condition:** define when to stop and return (evidence gathered, targeted
   checks passed, or blocked by a missing interface or out-of-scope file). Never let a child
   silently expand scope to "fix" a blocker outside its owned files.
6. **Role and model selection:** pick the narrowest built-in or configured agent role (`explore`,
   `worker`, `reviewer`, etc.). Do not override models ad hoc unless the user requested it or the
   role is explicitly configured for a capability tier.

Copy-ready prompt templates, wave-plan syntax, and return contracts live in
[references/patterns-and-prompts.md](references/patterns-and-prompts.md).

## 5. Isolate Writes and Protect Git State

Most multi-subagent failures come from overlapping edits, `.git/index.lock` races, or unverified
side effects:

- **Enforce single-writer ownership:** never allow two concurrent subagents to edit the same
  file, update the same shared plan/status document, or run `git add`/`git commit` against the
  same working tree concurrently.
- **Shared tree vs. isolated worktree:**
  - Use a **shared working tree** only when writable file sets *and* build/cache outputs are
    strictly disjoint. The **parent** updates shared plan files and performs any user-authorized
    commits *after* the wave passes verification.
  - Use **isolated git worktrees** whenever edits may collide, tests mutate shared state or
    build outputs, the main tree is dirty, or each worker needs independent rollback. Verify which
    base revision the worktree branches from — some harnesses (such as Claude Code's
    `isolation: worktree`) branch from the repository's default branch rather than the current
    `HEAD` unless configured otherwise.
- **Separate enforced from advisory guardrails:** know whether your harness enforces read-only or
  per-path write rules (for example, OpenCode per-agent `permissions`) versus treating prompt
  instructions as advisory (for example, Codex custom agents inheriting the parent's
  `sandbox_mode`). Treat every advisory boundary as a mandatory parent diff check.

## 6. Launch, Collect, and Follow Up Cleanly

- **Batch independent launches together:** emit all independent subagent calls for a read fan-out
  or execution wave in one parallel batch instead of serializing them one by one.
- **Never poll or sleep on background subagents:** when the harness executes subagents
  asynchronously and delivers completion notifications (as in OpenCode and default interactive
  Claude Code), either continue non-overlapping parent work or briefly state what was launched
  and wait cleanly for notifications. Never run `sleep`, polling loops, or repeated status checks
  while waiting.
- **Resume vs. spawn fresh intentionally:**
  - **Resume / follow up** (using the returned session or agent ID) when the same subagent
    already built costly context and needs a narrow continuation, fix, or clarification.
  - **Spawn fresh** when a subagent drifted, saturated its context, hit a hard error, or when you
    need an independent review/second opinion uncontaminated by the writer's reasoning.
- **Handle partial or failed runs explicitly:** if a child hits a turn/step ceiling, API error, or
  blocker, inspect what it actually wrote (`git status`, `git diff`, or worktree diff) before
  deciding whether to resume, spawn a narrower replacement, or complete the step inline. (If
  running a measured planner/worker split under `orchestrate-ai-coding-workflows`, re-delegate
  defects to a worker rather than silently rewriting them in the planner.)

## 7. Verify, Reconcile, and Integrate

Treat every subagent output as an unverified claim until checked in the parent:

1. **Audit scope and diff:** inspect `git status` and `git diff --stat` (or each worktree diff)
   to confirm writers stayed inside writable paths and did not weaken tests, manifests, or
   unrelated files.
2. **Verify read/review findings:** spot-check high-impact or conflicting claims directly against
   the referenced files and lines. Summarize multi-reviewer results into **consensus**,
   **contradictions / open questions**, and **verified evidence (`file:line`)**.
3. **Integrate worktrees carefully:** merge, cherry-pick, or apply patches from isolated
   worktrees in deterministic dependency order, resolving interface conflicts explicitly.
4. **Run the authoritative wave gate:** execute the project's full relevant build, lint, and test
   commands on the integrated tree — not merely each child's isolated check — and verify plan
   completeness (gap check) before launching wave `N+1`.
5. **Clean up only what this session created:** remove temporary worktrees, temporary branches,
   and scratch artifacts created for the wave only after integration is verified, and confirm no
   stray files remain. Never delete or revert pre-existing user work.

## Stop and Reconsider

- **Tightly coupled edits keep colliding:** collapse back into a single agent rather than forcing
  artificial file boundaries.
- **Repeated wave-gate failures:** halt fan-out, reduce wave concurrency, or serialize remaining
  tasks until the underlying interface or test instability is resolved.
- **Harness lacks subagent tools or hits rate/concurrency limits:** execute the remaining tasks
  sequentially in the parent using the same bounded checklist rather than scripting ad-hoc
  background shells without user approval.
- **Unplanned commits, pushes, or external side effects:** stop and confirm authorization before
  mutating git history, pushing remotes, or invoking external APIs.

## Deliverable

After subagent execution completes, report concisely:

1. **Launches and isolation:** which subagents or waves ran, why they were parallelized or
   serialized, and the isolation mode used (read-only, disjoint paths, or worktrees).
2. **Consolidated outcome:** synthesized findings or code changes with `file:line` references,
   calling out any resolved conflicts, contradictions, or open assumptions.
3. **Parent verification:** exact diff, build, lint, and test commands run after integration,
   their outcomes, and anything that could not be verified.
4. **Cleanup and next step:** temporary worktrees or scratch files removed, and the next wave or
   user decision required if work remains.

## References

Load reference files only when needed:

- [references/patterns-and-prompts.md](references/patterns-and-prompts.md) — load for handoff
  prompt templates (explore, review, disjoint writer, worktree writer), dependency-ordered wave
  plans, multi-angle consensus synthesis, worktree lifecycle steps, and failure recovery.
- [references/harness-mapping.md](references/harness-mapping.md) — load when mapping launch
  mechanics, built-in agents, fresh vs. forked context, background notifications, worktree
  isolation, permissions, or custom agent configs across OpenCode V2, Claude Code, and Codex.
- [references/sources.md](references/sources.md) — load for official harness documentation links,
  community multi-agent pattern attributions, and evidence caveats.
