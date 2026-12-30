# Sources and Evidence Notes

Primary documentation and operational patterns informing `launch-subagents`, what each
contributes, and caveats to keep in mind. Runtime capabilities change quickly; treat harness
mappings as a dated snapshot (**December 2026**) and verify against your installed harness.

## Official harness documentation

- **OpenCode V2 — Agents** — <https://opencode.ai/docs/agents/>
  Primary source for OpenCode V2 agent definitions (`.opencode/agents/*.md`,
  `~/.config/opencode/agents/*.md`, `opencode.jsonc`), `mode` (`primary`, `subagent`, `all`),
  built-in `general` and `explore` subagents, background-by-default child sessions with idle
  notifications, `steps` ceilings, and ordered `permissions` rules (`last match wins`).
  - *Caveat:* V2 deprecates legacy V1 top-level fields (`permission`, `tools`, `disable`,
    `maxSteps`). Verify installed OpenCode version before authoring committed agent configs.

- **Claude Code — Create custom subagents** — <https://code.claude.com/docs/en/sub-agents>
  Primary source for Claude Code built-in subagents (`Explore`, `Plan`, `general-purpose`),
  `.claude/agents/*.md` frontmatter (`tools`, `disallowedTools`, `model`, `effort`, `maxTurns`,
  `isolation: worktree`, `omitClaudeMd`, `hooks`, `skills`, `background`), fresh vs. forked
  subagents (`/subtask`), `SendMessage` resumption, background execution defaults, and the
  distinction between single-session subagents and Agent Teams.
  - *Caveat:* Several fields and defaults (for example, `isolation: worktree` base-branch
    behavior, default fork/background mode, and `CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS`) vary
    across Claude Code 2.1.x releases; verify behavior in the active environment.

- **OpenAI Codex — Subagents** —
  <https://developers.openai.com/codex/agent-configuration/subagents.md>
  Primary source for Codex built-in roles (`default`, `worker`, `explorer`), `.codex/agents/*.toml`
  custom agent schema, `[agents]` settings (`enabled`, `max_concurrent_threads_per_session`,
  default model/effort), `/subagents` thread inspection, context pollution / context rot framing,
  and the crucial constraint that custom agent files inherit the parent session's `sandbox_mode`
  and `approval_policy` rather than creating a separate read-only sandbox.
  - *Caveat:* Model names and supported reasoning-effort levels change across Codex releases;
    route by role and capability tier and inspect the active client's available models.

## Community multi-agent patterns and sibling skills

- **`am-will/swarms`** — <https://github.com/am-will/swarms>
  Community orchestration skill pairing dependency-aware planning (`depends_on` task graphs) with
  wave-based parallel subagent execution and per-wave verification / gap checks while the
  orchestrator maintains continuity.
  - *Adaptation and caveat:* `launch-subagents` adopts dependency-ordered waves, upfront context
    handoff, and per-wave parent verification, **but intentionally diverges** on write and git
    ownership. Letting parallel subagents concurrently edit a shared plan file or run `git commit`
    against the same working tree risks `.git/index.lock` races, mixed staged hunks, and
    unrequested commits. This skill enforces single-writer ownership (parent-owned plan/git state
    or isolated git worktrees) and requires explicit user authorization before committing.

- **Multi-harness and team orchestration patterns** (including Claude Code Agent Teams,
  container-isolated external worker fleets, and cross-model consensus review patterns).
  - *Contribution and caveat:* `launch-subagents` adopts the consensus-vs-contradiction synthesis
    pattern for multi-angle and optional cross-model reviews, while deliberately keeping default
    execution lightweight inside the active session. Containerized multi-harness fleets and
    peer-messaging Agent Teams add infrastructure, token, and merge overhead and are recommended
    only when isolation or cross-session coordination genuinely justifies them.

- **Anthropic — Building effective agents** —
  <https://www.anthropic.com/engineering/building-effective-agents> and **Chroma — Context Rot** —
  <https://research.trychroma.com/context-rot>
  Background rationale for starting with the simplest pattern that fits, isolating noisy
  intermediate outputs off the main context thread, and pairing delegation with objective
  verification.

- **Sibling skills in `olibartfast/engineering-workflow-skills`:**
  - `choose-agent-workflow` — advice-only coordination selection and topology trade-offs.
  - `orchestrate-ai-coding-workflows` — long-lived model-replaceable workflow contracts,
    same-model delegation trap, context relocation, deny-by-default permissions, and controlled
    attempt-log measurements.

## How to use these sources

- Rely on the **operational principles** (gate before spawning, self-contained prompts,
  single-writer isolation, no polling on async children, parent-owned verification) across every
  harness.
- Treat exact CLI flags, frontmatter keys, model names, and default concurrency caps as dated
  pointers; check the active harness documentation when configuring permanent project agents.
- Benchmark multi-subagent setups on your own repository before making heavy fan-out a default —
  more agents add token spend and coordination overhead and do not guarantee faster or better
  results on tightly coupled tasks.
