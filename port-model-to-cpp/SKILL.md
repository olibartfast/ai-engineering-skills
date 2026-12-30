---
name: port-model-to-cpp
description: Port a PyTorch or Python vision model to native C++ inference with proven parity. Use when starting a new port, auditing an existing one, or deciding if a model needs its own repo.
---

# Port a Model to C++

The C++ is the cheap part. The deliverable is a port whose outputs are shown to match the
upstream model, with evidence someone else can rerun. Freeze the contract and the reference
outputs first, then generate code against them.

## Boundary

- **This skill owns:** the repo decision, the model contract, reference fixtures, parity
  gates, runtime choice, licence check, and what gets published.
- **`apply-spec-driven-development` owns:** the format and upkeep of the `specs/` files.
- **`launch-subagents` owns:** delegation, worktrees, and handoffs.
- **`engineer-modern-cmake`**, **`manage-cpp-dependencies`**, and
  **`modernize-cpp-project-layout`** own: build, pins, and source layout.
- **`test-cpp-software` owns:** unit test design.
- **`profile-optimize-cuda` owns:** speed work after parity passes.

These companion skills are optional. If one is not installed, follow the repository's own
conventions.

## Rules that hold in every step

- Parity before speed or features. No optimization until the parity gate passes.
- Upstream is the only source of expected values. Never derive a fixture from the C++ output.
- The implementer does not own the judge. Whoever writes the C++ may not edit fixtures, parity
  tests, or tolerances. Changing a tolerance needs the owner's approval and a written reason.
- Every tolerance is a number. "Close enough" is not a gate.
- Not run means UNRUN. Record the reason. Never count a skipped check as a pass.

## Step 0: Decide where the port lives

Ask whether the owner has a shared multi-model inference library, and whether it already
supports the model. Then take the first row that matches:

| Condition | Decision |
| --- | --- |
| The licence forbids the intended use | Stop and tell the owner |
| Multi-stage, recurrent, or needs its own solver, renderer, or fusion step | Own repo |
| Has outside users, or needs a pipeline the shared library cannot express | Own repo |
| Licence terms should stay separate from the shared library's code | Own repo, tier Frozen |
| Single forward pass with pre- and postprocessing, and a shared library exists | Add it to that library, no new repo |
| Single forward pass, and no shared library exists | Own repo, kept minimal |

If the model gets its own repo, assign a tier now and state it in the README:

| Tier | Promise |
| --- | --- |
| Maintained | Follows upstream releases; versioned releases of its own |
| Showcase | Parity proven at one pinned upstream commit; no promise to follow upstream |
| Frozen | Fixes only |
| Archived | Read-only, with a link to the replacement if there is one |

Default to Showcase. Maintained is a recurring cost, so it needs real users.

## Step 1: Intake

Record in `specs/tech-stack.md`:

- upstream repository and exact commit
- checkpoint name, source, and SHA-256
- separate licences for upstream code, weights, and any backbone
- target hardware, and what is available for verification

Ask the owner about scope, target runtime, and success criteria in one grouped exchange. Do
not bundle weights or exported graphs unless their licence allows it.

## Step 2: Freeze the contract

Write `docs/pipeline-contract.md` from upstream source, citing file and function for each
entry. Most port bugs are silent: the output looks plausible and is wrong. Answer every line,
or write "not applicable":

### Input

- channel order, dtype, value range, tensor layout
- resize: stretch, letterbox, or longest side; interpolation; antialias; pixel-centre convention
- padding side, mode, and multiple
- normalization constants and the order of operations
- units and scale factors (metres, millimetres, model units)
- how missing, zero, and non-finite values are treated

### Output

- shape and meaning of each tensor; read sizes from the tensor, never hardcode them
- logits or probabilities; where sigmoid or softmax is applied, and where it is not
- NMS or none; top-k order, tie-breaking, strict or inclusive threshold
- background class position and class index offset
- box format, coordinate frame, and units
- order of crop, resize, and decode

### Control flow

- iteration counts, warm starts, random seeds, and internal precision changes

**Gate:** The owner approves the contract before any C++ is written.

## Step 3: Build the reference oracle

Create `reference/generate_reference.py`. It runs the pinned upstream code and saves:

- final public outputs
- prepared inputs, after preprocessing
- intermediate tensors at each stage boundary, so a mismatch can be located
- `manifest.json` with upstream commit and dirty state, checkpoint hash, environment,
  settings, shapes, and ranges

Use at least one real sample and one edge case, such as an extreme aspect ratio or missing
data.

**Gate:** Generate the fixture twice from a clean checkout and confirm both runs agree. Do
this before debugging any C++, because a stale fixture looks exactly like a port bug.

Also write a random-weight parity test: initialize upstream with a fixed seed, convert those
weights, and compare both engines on synthetic input. It needs no restricted checkpoint, so
it can run in public CI.

## Step 4: Choose the runtime with a probe

Try the export before designing around it. Record the command, versions, and result.

| Probe result | Runtime |
| --- | --- |
| Full graph exports and matches the reference | An ONNX-based runtime that fits the target hardware |
| Fails on a few operators | Compare split graphs plus C++ steps against LibTorch |
| Data-dependent loops or solvers in the graph | LibTorch first |

If two options work, measure latency and peak memory for both on the same input. Do not
assume that exported subgraphs are faster.

Reuse a backend layer the owner already maintains before generating another runtime wrapper,
and pin it to a tagged release. If it lacks something the port needs, name the missing
feature in `specs/tech-stack.md` before writing a local backend. If no backend layer exists,
write one behind a small interface, so the model code does not depend on the runtime.

## Step 5: Write the validation file

Create `specs/YYYY-MM-DD-initial-port/` with `requirements.md`, `plan.md`, and
`validation.md`. Write `validation.md` before the implementation. Starting tolerances:

| Comparison | Start at |
| --- | --- |
| Prepared inputs and deterministic helpers | `atol=1e-4, rtol=1e-3` |
| Own GPU preprocessing against the CPU path | `1e-5` max absolute |
| Third-party GPU resize against the CPU path | `2e-2` max absolute |
| Different JPEG decoders | Compare from decoded frames; report decoder error separately |
| Classes, counts, selected indices | Exact match as a set |
| Final outputs | A number in the output's own unit, agreed with the owner |

Compare FP32 with FP32, and BF16 or FP16 with a reference in the same precision. Tighten
after the first pass. Set each final gate to about 10 times the observed error. A gate far
above the observed error will hide a real regression.

Report mean, median, p99, max, and whether all values are finite. A mean alone hides local
errors.

A missing reference file, a shape mismatch, or zero compared samples is a failure.

## Step 6: Implement in stage order

1. Preprocessing, until prepared inputs pass.
2. Model execution, fed with the reference prepared inputs.
3. Postprocessing, fed with the reference raw outputs.
4. End to end.
5. CLI and library API.

Feeding reference tensors into each stage stops errors from compounding. When a stage fails,
compare it with the contract first. Do not adjust constants until the numbers happen to match.

Code requirements:

- Unit tests need no model file; use a mock backend.
- GPU tests skip without a device; they do not fail.
- Invalid input is rejected with an error, not silently repaired.
- If CPU and GPU versions of a step both exist, change them together.

## Step 7: Verify on real hardware

CI usually cannot run GPU paths, so run them by hand or on a rented machine:

- Write the command list first and set a time limit for any rented instance.
- Record GPU, driver, CUDA or ROCm, and runtime versions.
- Discard warmup runs; report the number of timed runs and the input resolution.
- Compare speed with upstream at the same precision, and name any upstream optimization left
  off.
- Copy evidence out, then delete the rented instance and confirm it is gone.
- Store results as JSON or text under `evidence/`, and link each one from `validation.md`.

**Gate:** every box in `validation.md` is ticked or marked UNRUN with a reason.

## Step 8: Publish

The README opens in this order:

1. One sentence: what the model does and what the port provides.
2. Tier, tracked upstream commit, and licence restrictions.
3. Parity table: output, error, unit, precision, hardware, and a link to the evidence.
4. Quick start, from a clean machine to one visible result.
5. Known limits, including every UNRUN check.

Add `PROVENANCE.md`: who specified the work, which agent and model wrote the code, the
version of this skill, what the owner reviewed, and where the evidence is.

For a non-commercial upstream, put the licence text under `LICENSES/` and the restriction
near the top of the README. A permissive licence on the C++ does not change the terms on the
weights.

If the port was added to a shared library instead, put the parity table, limits, and
provenance in that library's documentation for the model.

## Step 9: Follow upstream (Maintained tier only)

For each upstream release, diff the export and runtime contract. Do not infer the scope from
the version number. Then answer:

- Did inputs change?
- Did outputs change?
- Did the required operators change?
- Did the Python API used by the export script change?

If all four are no, record that conclusion and update the pin. Otherwise update the contract,
regenerate the fixtures, and rerun the parity gate.

## Auditing an existing port

Do not rewrite anything. Report one row per item: present, missing, or stale.

- tier and repo decision (Step 0)
- pinned upstream commit and checkpoint hash
- contract document
- reference script and manifest
- parity result, with its gate and observed error
- unticked or UNRUN validation items
- runtime versions compared with the ones the owner currently targets
- licence notice and provenance file

Finish with one recommendation: maintain, showcase, freeze, or archive.

## Done when

- The contract is approved and cites upstream source.
- The fixtures reproduce from the pinned commit.
- End-to-end parity passes a gate set close to the observed error.
- The documentation shows the parity table and licence limits, plus the tier if the port has
  its own repo.
- A new user can build and get one result from the quick start alone.
