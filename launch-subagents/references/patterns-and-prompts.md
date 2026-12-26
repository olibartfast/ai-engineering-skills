# Subagent Patterns, Handoff Prompts, and Recovery

Operational templates and playbooks for `launch-subagents`. Load this reference when composing
handoff prompts, planning dependency-ordered waves, reconciling parallel reviews, managing git
worktrees, or recovering from partial/conflicting runs.

## Contents

- Handoff prompt templates
- Dependency-ordered wave plan format
- Parallel review and consensus synthesis
- Git worktree lifecycle checklist
- Failure and conflict recovery playbook

## Handoff prompt templates

Keep prompts concise, concrete, and self-contained. Point to repository paths and exact symbols
rather than pasting large files, and omit unrelated chat history.

### 1. Read-only exploration / investigation

Use for codebase mapping, dependency tracing, log triage, or documentation research.

```markdown
Task: <one clear question or subsystem to investigate>

Context:
- Repository root / relevant area: <paths or symbols to start from>
- Decisions / constraints already known: <brief facts so you don't rediscover them>
- Ignore: <generated, vendored, or out-of-scope directories>

Constraints:
- Read-only investigation. Do not edit files or run state-mutating commands.

Deliverable (concise):
1. Direct answer to the task question.
2. Verified evidence with exact `file:line` references and symbol names.
3. Uncertainties, edge cases, or files not inspected.
```

### 2. Multi-angle review / audit

Use when spawning 2–4 read-only reviewers across distinct lenses (for example: correctness and
regressions, security and boundaries, test coverage and edge cases, maintainability/API impact).

```markdown
Task: Review <branch / diff / file set> strictly through the <lens> lens.

Scope:
- Inspect changes against <base ref or file list>.
- Read surrounding interfaces and callers as needed to verify behavior.

Constraints:
- Read-only review. Do not modify files, commit, or propose style-only nits unless they hide a
  bug or violate a stated project convention.

Deliverable:
- Findings ordered by severity (`critical`, `high`, `medium`, `low`).
- For each finding: `file:line`, concrete failure scenario or proof, and smallest suggested fix.
- List any checks you ran and any areas you could not verify.
- If no real defects exist under this lens, say so explicitly and note what you verified.
```

### 3. Disjoint-path implementation writer (shared working tree)

Use ONLY when every active writer in the wave has strictly non-overlapping writable paths and
will not collide on shared build outputs or git state.

```markdown
Task: <bounded implementation goal for task ID>

Authoritative context:
- Interfaces / contracts to satisfy (read-only): <paths, exact type/function signatures>
- Existing conventions to match: <reference file path>
- Decisions already made: <key requirements and edge cases>

Ownership boundary:
- Writable paths (edit ONLY these): <exact file paths or narrow directory>
- Read-only paths (never modify): <tests, specs, manifests, shared plan files, interfaces>
- Parallel sibling scope (do not touch): <brief note of files owned by other active subagents>

Permitted checks:
- Run targeted check(s): `<exact build/lint/test command>`
- Do NOT run `git add`, `git commit`, `git push`, `git checkout`, or edit shared plan files;
  the parent owns git state and plan updates.

Stop condition:
- Stop once the writable files satisfy the requirements and targeted checks pass, OR immediately
  if blocked by a missing interface or required edit outside your writable paths.

Deliverable:
1. Files created or modified (exact paths).
2. Summary of changes and any edge cases handled.
3. Exact check commands run and their results.
4. Any blockers, assumptions, or follow-up items for the parent.
```

### 4. Worktree-isolated implementation writer

Use when parallel writers might touch overlapping build artifacts, need independent commits or
rollbacks, or when the parent checkout has unrelated dirty user edits.

```markdown
Task: <bounded implementation goal for task ID>

Working location:
- Worktree path: <isolated worktree path>
- Branch / base revision: <branch name based on commit SHA>
- Do NOT read from or write to the main checkout outside this worktree.

Authoritative context:
- Interfaces / contracts to satisfy: <paths, signatures, requirements>
- Constraints: <no new dependencies, preserve public API, etc.>

Verification:
- Run `<exact build/test commands>` inside the worktree.
- <Either: "Leave changes uncommitted in the worktree" OR "Create one local commit on this
  worktree branch only; never push or merge."> (Follow user authorization.)

Stop condition:
- Stop after verification passes or immediately if blocked by an unresolved contract question.

Deliverable:
1. Worktree path, branch name, and final HEAD SHA (or uncommitted `git status --short`).
2. Files changed and concise summary of implementation decisions.
3. Exact commands run and pass/fail output.
4. Integration notes (interface touches, migrations, or potential merge points).
```

## Dependency-ordered wave plan format

When a task breaks into 4+ subtasks with dependencies, write a lightweight dependency plan before
launching waves so the parent knows exactly what is unblocked and what each wave must verify.

```markdown
## Execution Plan — <feature or refactor>

### T1: <short title>
- **depends_on:** []
- **writable_paths:** `src/domain/model.ts`
- **read_only_refs:** `src/contracts/types.ts`
- **validation:** `npm test -- model.test.ts`
- **status:** pending | running | verified | blocked

### T2: <short title>
- **depends_on:** []
- **writable_paths:** `src/infra/config.ts`
- **read_only_refs:** `src/contracts/types.ts`
- **validation:** `npm test -- config.test.ts`
- **status:** pending

### T3: <short title>
- **depends_on:** [T1, T2]
- **writable_paths:** `src/service/handler.ts`, `tests/handler.test.ts`
- **read_only_refs:** `src/domain/model.ts`, `src/infra/config.ts`
- **validation:** `npm test`
- **status:** pending
```

Wave schedule derived from `depends_on`:

| Wave | Tasks | Isolation | Wave gate (parent-owned) |
| --- | --- | --- | --- |
| 1 | `T1`, `T2` | Disjoint paths (or separate worktrees if tests/builds collide) | Verify scope, run build + unit tests, check contracts match `T3`'s assumptions |
| 2 | `T3` | Single writer (or fan-out if split further) | Run full test suite + lint + gap check against original requirements |

Rules that prevent wave failures:

- **Parent is the sole editor of the plan file.** Parallel subagents return status and changed
  file lists in their completion messages; the parent updates the plan after verifying the wave.
- **No wave `N+1` before wave `N`'s gate passes.** Catching a mismatched interface or failing test
  at wave 1 avoids compounding breakage across wave 2.
- **Keep waves right-sized.** If a wave has only one task or tasks share the same files, run it
  with a single writer (or inline) rather than forcing artificial parallelism.

## Parallel review and consensus synthesis

When running multiple reviewers (by review lens or across distinct configured models for second
opinions), never average opinions or treat a majority vote as proof. Synthesize findings into a
structured reconciliation table in the parent:

1. **Verify every high-severity claim directly** against the referenced files and lines.
2. **Group into three buckets:**
   - **Consensus (verified):** issues flagged by multiple reviewers *and* confirmed in code.
   - **Unique valid findings:** issues caught by only one reviewer (often a specialist lens or
     different model) and confirmed in code — do not discard because only one agent saw it.
   - **Contradictions / false positives:** disagreements between reviewers or claims disproved by
     inspecting the code or running tests. State the evidence that resolved each one.
3. **Prioritize action** strictly by verified risk and user scope, not by reviewer vote count.

## Git worktree lifecycle checklist

When isolating writers with `git worktree` (or a harness's built-in worktree tool):

1. **Before creation:** record `git rev-parse --short HEAD`, current branch name, and
   `git status --short`.
2. **Base revision check:** create each worktree explicitly from the intended base commit/branch
   (for example, `git worktree add -b <tmp-branch> <worktree-path> <base-sha>`). Do not assume a
   harness worktree flag defaults to your current `HEAD` — verify before launching.
3. **Isolation discipline:** each writer works exclusively inside its own worktree path and does
   not modify the main checkout or sibling worktrees.
4. **Verification inside worktree:** run targeted checks inside the worktree before integration.
5. **Deterministic integration:** inspect each worktree diff (`git -C <path> diff <base-sha>`),
   then integrate into the target branch in dependency order (patch apply, cherry-pick, or merge
   as authorized), resolving conflicts deliberately in the parent.
6. **Integrated verification:** run the authoritative build/test/lint suite on the integrated
   working tree.
7. **Cleanup:** remove only temporary worktrees and temporary branches created by this session
   (`git worktree remove <worktree-path>` and `git branch -d <tmp-branch>` once integrated), and
   verify with `git worktree list` and `git status --short`. Never force-remove a worktree that
   still holds unintegrated changes unless the user explicitly approves discarding them.

## Failure and conflict recovery playbook

| Failure mode | Immediate parent action | Recovery choice |
| --- | --- | --- |
| **Writer edited out-of-scope file** | Inspect `git diff <out-of-scope-file>` immediately | If accidental/harmful, restore only the child's out-of-scope change (never pre-existing dirty user hunks) and re-scope; if legitimately needed, decide whether parent or next wave owns it |
| **Child hit step/turn cap or API error** | Inspect partial output and `git status`/`git diff` | Resume with the child's ID if it was close and context is clean; otherwise spawn a narrower fresh child with the remaining work |
| **Two writers produced incompatible interfaces** | Halt wave `N+1`; compare both diffs against the contract | Reconcile the interface once in the parent (or one cleanup task), re-verify, then resume remaining waves |
| **Parallel build/cache lock contention** | Observe failing build/test locks (e.g., shared `build/`, `.cargo`, sqlite DB) | Move colliding tasks to isolated worktrees or run the verification commands serially in the parent after disjoint edits finish |
| **Subagent returns vague or unverified claims** | Do not act on unverified summaries | Follow up asking for exact `file:line` citations, or inspect the critical lines directly in the parent |
| **Child spawns unwanted side effects (unrequested commit/install)** | Stop remaining launches; inspect `git log -n 3` and `git status` | Report honestly to the user and ask before rewriting git history or reverting changes |
