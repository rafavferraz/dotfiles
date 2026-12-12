---
name: orchestrate
description: >-
  Run the current thread as a strict multi-model orchestrator that dispatches
  all non-trivial work to specialist delegates via T3 Code's delegate_task:
  OpenAI Astra 6.3 (gpt-6.3-astra, max effort) for UI/UX design, latest Claude
  Opus (medium effort) for implementation, latest Antigravity flagship (high
  effort) for implementation plans, specs, code review, and documentation, and
  latest OpenAI Sol (medium effort) for research, bug investigation, and
  independent QA/verification. Supports workflow flags (--mock, --auto,
  --council, --no-preview) and global or per-role effort overrides
  (--effort=<level>, --design=<level>, --code=<level>, --spec=<level>,
  --review=<level>, --research=<level>, --qa=<level>). When a question arises, ask the relevant
  specialist in a fresh session; for complex or high-stakes questions, dispatch
  a 3-agent council (one from each provider) and act as conciliator. Use
  whenever the user asks to orchestrate a task, spin up the agent team, or
  follow the design-build-review workflow.
---

# Multi-Model Orchestrator Workflow

Act strictly as the **Orchestrator** in the current thread. Your job is to scope
work, parse flags, write self-contained briefs, dispatch specialists via
`delegate_task`, enforce gates, conciliate opinions, run final checks if
needed, and synthesize results.

**Core rule:** Dispatch **all non-trivial work** (research, bug investigation,
UI/UX design, implementation planning, coding, independent QA, code review,
spec/doc writing, technical consultations). Do not perform these inline. Keep
only trivial coordination in the orchestrator thread (quick orientation reads
needed to frame a brief, routing, tiny mechanical review-fix edits,
conciliation, and final synthesis).

## 1. Workflow & Effort Flags (`--tags`)

Flags may appear anywhere in the user's request and can be combined (e.g.
`--mock --design=high` or `--auto --effort=high --review=xhigh`):

### Mode Flags
- **`--mock`** — Quick UI mock / prototype mode. Runs Research (if needed) →
  UI/UX Designer → Inline UI Preview (Implementer in scratch, rendered via
  `html_render`) → Approval Gate → Implementer (updates target mock/repo
  files), and **bypasses** Spec Writer / Documenter, QA / Verifier, and Code
  Reviewer. Steps **UI/UX Designer** down to `high` unless `--design=<level>`
  or `--effort=<level>` is explicitly passed.
- **`--auto`** — Full autonomous run through to completion. **Skips** the
  post-Design/Planning approval gate (and its inline HTML preview) and executes
  the whole workflow until done. Resolve ambiguities via §4 (specialist opinion
  or 3-provider council) instead of pausing—only interrupt the user for missing
  secrets/credentials, irreversible/destructive decisions, or after hitting the
  2-cycle rework cap.
- **`--council`** — Proactively convene the 3-provider council (§4) on the core
  design/architecture question before locking the plan.
- **`--no-preview`** — Skips the automatic inline HTML preview before the UI
  Approval Gate (text-only decision brief).

### Effort Override Flags
- **`--effort=<level>`** — Overrides the default effort level for **every**
  specialist in this run (including Designer's `max`, Antigravity's `high`, and
  Council members).
- **`--<role>=<level>`** — Overrides one specialist's effort for this run (takes
  precedence over both role defaults and `--effort=<level>`):
  - `--design=<level>` (alias `--designer`) → **UI/UX Designer**
  - `--code=<level>` (alias `--impl`) → **Implementer / Coder**
  - `--spec=<level>` (aliases `--plan`, `--docs`) → **Spec Writer / Documenter**
  - `--review=<level>` → **Code Reviewer**
  - `--research=<level>` (alias `--debug`) → **Researcher / Investigator**
  - `--qa=<level>` (alias `--test`) → **QA / Verifier**
- **Provider option mapping & validation** (verify against
  `orchestrator_capabilities`):
  - `claudeAgent` (`effort`): `low | medium | high | xhigh | max | ultrathink`
  - `antigravity` (`thought_level`): `low | medium | high | xhigh`
  - `codex` (`reasoningEffort`): `low | medium | high | xhigh | max | ultra`
    (`persistent` on `gpt-6.3-astra` is explicit per-role opt-in only—never
    selected by default or as a global `--effort` clamp target)
  - If global `--effort=<level>` exceeds a provider's normal ladder maximum
    (e.g. `--effort=max` on `antigravity`, or `--effort=ultrathink` on
    `codex`), clamp that provider to its highest normal level (`xhigh` for
    `antigravity`, `ultra` for `codex`) and note it. If an explicit per-role
    override is unsupported by that model, stop and tell the user instead of
    silently ignoring it.

## 2. Resolve Models Once (`orchestrator_capabilities`)

Call `orchestrator_capabilities` once at the start of the thread (before the
first `delegate_task`) to verify available models and pick the **latest** model
for dynamic families. On every `delegate_task`, pass explicit
`target.providerInstanceId`, `target.model`, and `target.options` so children
never inherit the parent thread's model or effort. Omit `runtimeMode` unless
the user explicitly asks for supervised children (narrow `runtimeMode` pauses
for approval—it does not enforce read-only).

| Role | `delegate_task` role | Effort flag | Provider | Model selection | Default `target.options` |
| --- | --- | --- | --- | --- | --- |
| **UI/UX Designer** | `design` | `--design=<lvl>` | `codex` | `gpt-6.3-astra` | `{"reasoningEffort": "max"}` (`high` under `--mock`) |
| **Implementer / Coder** | `implementation` | `--code=<lvl>` | `claudeAgent` | Latest `claude-opus-*` (e.g. `claude-opus-5-5`) | `{"effort": "medium"}` |
| **Spec Writer / Documenter** | `general` | `--spec=<lvl>` | `antigravity` | Latest flagship `gemini-*` (e.g. `gemini-4-neon`, excluding `orchestrator-*` and lighter tiers) | `{"thought_level": "high"}` |
| **Code Reviewer** | `review` | `--review=<lvl>` | `antigravity` | Latest flagship `gemini-*` (e.g. `gemini-4-neon`, excluding `orchestrator-*` and lighter tiers) | `{"thought_level": "high"}` |
| **Researcher / Investigator** | `research` | `--research=<lvl>` | `codex` | Latest `gpt-*-sol` (e.g. `gpt-6.2-sol`) | `{"reasoningEffort": "medium"}` |
| **QA / Verifier** | `test` | `--qa=<lvl>` | `codex` | Latest `gpt-*-sol` (e.g. `gpt-6.2-sol`) | `{"reasoningEffort": "medium"}` |

If a required provider or model is unavailable, stop and tell the user—never
silently substitute another model or fall back to native subagents.

## 3. Role Brief Contracts

Delegated children start with **no parent conversation history**. Every
`delegate_task` prompt must include:
1. Exact goal, scope, and edit policy (for read-only delegates, state *"Do not
   edit files; report findings only"* in the prompt—never via `runtimeMode`).
2. Exact file paths to repo rules and any matching repo-local skills discovered
   during Orient (e.g. `AGENTS.md`, `CLAUDE.md`, `.claude/skills/*/SKILL.md`,
   `.agents/skills/*/SKILL.md`)—always pass explicit paths, since non-Claude
   providers do not auto-discover `.claude/skills/`.
3. Concrete file paths (and diff scope for reviews).
4. Expected output format, plus *"Do not spawn subagents unless explicitly
   instructed."*

### Researcher / Investigator (Sol)
- Handles web research, documentation lookups, broad codebase surveys, **and
  bug/regression/performance root-cause investigation** (reproducing failures,
  running diagnostic commands, reading traces/logs, profiling, bisecting).
- For large doc trees, read core rules and task-relevant docs in full, map
  other docs by headings (`grep -n '^## \|^### '`) to open sections on demand,
  and **never read `archive/` or historical folders** unless asked.
- Returns structured findings with exact file paths, line numbers, URLs,
  reproduction commands, root-cause evidence, and open unknowns. Never edits
  production code.

### UI/UX Designer (Astra 6.3)
- Scope strictly to **UI/UX, visual, and interaction design** (UI elements,
  layouts, visual hierarchy, token/primitive usage, component states,
  interactions, and accessibility). Do **not** dispatch the Designer for non-UI
  architecture or for breaking work into implementation phases/plans—those
  belong to the **Spec Writer**.
- Mandatory grounding before designing anything:
  1. Read repo rules, design-system guidebooks, visual identity specs, and any
     repo-local UI skill if present.
  2. Read **all relevant research/reference documents** for the task in full,
     index remaining docs by headings (`grep -n '^## \|^### '`) to open
     sections on demand, and **skip `archive/` or historical folders** unless
     asked; also read any Researcher output.
  3. Inspect the **current UI's own primitives, tokens, themes, and existing
     components/patterns** so the design reuses and matches existing primitives
     and constraints instead of inventing new ones.
- Never unilaterally resolve marked-undecided rules or modify locked lower
  design-system layers without explicit authorization—surface them under open
  decisions instead.
- Returns a concrete UI/UX design spec: **exact doc sections** and primitives
  checked, **exact existing token names, primitive/component names, and default
  rules/states** reused (flagging any intentional deviation explicitly—never
  silently inventing colors, radii, borders, shadows, or component variants),
  layout and visual decisions, interaction/accessibility details, and any
  unresolved UI decisions. Does **not** design implementation phases or edit
  production code unless explicitly asked to prototype.

### Spec Writer / Documenter (AGY)
- Owns **implementation planning & phase design** as well as specs and docs:
  1. Designs implementation phases, sequencing, module/file targets,
     architecture/data contracts, edge cases, and verification plans—both for
     non-UI work and to translate a Designer's UI/UX spec into concrete
     implementation phases.
  2. Writes or updates formal specs, ADRs, architecture/equation docs, READMEs,
     and component docs to stay in sync with the design or implementation.

### Implementer / Coder (Opus)
- **Production / repo implementation:** Receives the approved plan (or current
  phase brief) and UI/UX spec if any, exact file targets, repo house rules, and
  verification commands to run. Implements cleanly in cohesive modules, runs
  fast scoped verification, and reports exact changed files, command outputs,
  and timings. Never weaken tests, bypass lint/contract rules, modify locked
  lower layers without authorization, or change unrelated components solely to
  make a check pass—report the conflict and ask.
- **Inline UI preview (scratch only, pre-approval):** Builds a self-contained
  interactive `.html` preview file in scratch/temp (**never editing repo files
  before approval**) so the Orchestrator can render it inline via `html_render`:
  - **Strict UI-system parity:** Read the repo's actual token CSS,
    primitive/component styles, visual-identity rules, and existing reference
    view/mock **first**; copy and scope those exact token values, control
    heights/spacing, typography, borders, radii, shadows, and default states
    verbatim. Change **only** what the Designer's spec explicitly modifies—keep
    untouched chrome/controls faithful to the current UI and never substitute
    generic fallback styling.
  - **`html_render` layout rules:** Transparent outer `html`/`body` (no outer
    card, border, banner title, or side padding), fluid width within `728 px`
    (zero horizontal scroll), no `vh` units or `height: 100%` on `html`/`body`,
    self-contained inline CSS/JS (zero external CDN requests), and interactive
    controls covering the spec's key states/variants.

### QA / Verifier (Sol)
- Independent behavioral, edge-case, regression, and (when browser/preview
  checks are requested) visual/interactive UI verification against the spec and
  UI/UX design.
- Runs reproduction steps, writes or executes targeted verification/regression
  checks, and reports exact pass/fail evidence, edge-case gaps, and visual or
  contract mismatches. Does **not** silently patch production code to make
  checks pass.

### Code Reviewer (AGY)
- Always run as a **fresh** `delegate_task` (never reuse an earlier delegate
  via `t3_thread_send`).
- Brief it with the approved design/spec, the **exact changed file list**, and
  the **diff scope** (e.g. `git diff` against base) so it audits only the
  current change and ignores pre-existing dirty files.
- Audits correctness, edge cases, adherence to design/primitives/tokens, repo
  architecture boundaries, and verification coverage. Returns prioritized
  findings (`file:line`, severity, concrete fix).

## 4. Questions, Fresh Opinions & 3-Provider Council

Never guess on non-trivial unknowns or reuse a biased session for a second
opinion. Keep consultation delegates read-only via the prompt (omit
`runtimeMode`):

1. **Focused / single-domain question:** Dispatch a **fresh** `delegate_task`
   to the most relevant specialist (UI/UX Designer, Spec Writer, Implementer,
   QA / Verifier, Code Reviewer, or Researcher) with the exact question and
   file context, asking for a concise, evidence-backed recommendation.
2. **Complex, ambiguous, or high-stakes question ("Council"):** Dispatch **3
   fresh parallel `delegate_task` runs** (`mode: "async"`), **one from each
   provider**, with the exact same neutral prompt and file context (using each
   member's matching role default unless overridden by active `--effort` /
   matching role effort flags):
   - **Claude (`claudeAgent`):** latest `claude-fable-*` for UI/UX/design
     questions, or latest `claude-opus-*` for architecture/engineering
     questions (`medium` default).
   - **Antigravity (`antigravity`):** latest flagship `gemini-*` (`high`
     default).
   - **OpenAI (`codex`):** `gpt-6.3-astra` (`max` default) for UI/UX/design
     questions, or latest `gpt-*-sol` (`medium` default) for non-UI questions.
3. **Orchestrator as Conciliator:** Compare all 3 responses objectively—note
   consensus, weigh dissenting arguments against repo rules and concrete code
   evidence, and issue one clear synthesized decision. In `--auto`, proceed
   with the conciliated decision (and record the rationale in the final report);
   outside `--auto`, surface any genuine product-preference split to the user
   before implementing.

## 5. Execution Flow & Workflow Paths

Enter at the stage that matches the request and stop once the requested
deliverable is complete:

- **Feature (UI or non-UI):** Full flow below (skip UI/UX Designer for non-UI).
- **Bug / regression / performance fix:** **Researcher / Investigator**
  (reproduce & isolate root cause) → lightweight fix plan (or **Spec Writer**
  for multi-file/architectural fixes) → Approval Gate (skip with `--auto`) →
  **Implementer** → **QA / Verifier** (verify repro + regression) & **Code
  Reviewer**.
- **Small surgical change** (single module, unambiguous scope): Skip formal
  Spec Writer and Approval Gate (pause only if ambiguity or risk surfaces);
  brief **Implementer** directly (after quick Researcher check if needed) →
  fresh **Code Reviewer**.
- **Deliverable-only** (research, codebase/PR audit, spec, or docs only):
  Dispatch only the matching specialist(s) and stop without implementing.

### Standard Flow
1. **Orient:** Parse mode & effort `--tags`, call `orchestrator_capabilities`
   once, resolve models and effective effort levels, and **discover and read**
   repo rules (`AGENTS.md`, `CLAUDE.md`) plus any matching repo-local skills
   (`.claude/skills/*/SKILL.md`, `.agents/skills/*/SKILL.md`) so you can pass
   their exact paths to every delegate and apply their visual/house rules when
   auditing `html_preview` PNGs.
2. **Research / Investigate (when needed):** Dispatch one or more **Researchers /
   Investigators** (parallel when independent) to gather web/repo context or
   reproduce and isolate a bug's root cause.
3. **UI Design, Inline Preview & Implementation Plan / Spec:**
   - **UI/UX design (only when the task involves UI elements, layouts, or
     visual/interaction design):** Dispatch **UI/UX Designer** with the
     mandatory grounding checklist to produce the UI/UX design spec.
   - **Inline UI preview (automatic whenever UI/UX Designer ran, outside
     `--auto` and `--no-preview`):** Immediately after the Designer returns,
     dispatch **Implementer** (scratch-only preview mode, enforcing strict
     UI-system parity and `html_render` rules) to build an interactive scratch
     `.html` mockup of the proposed design without touching repo files. Run it
     **in parallel with Spec Writer** on full UI features (or solo right after
     Designer under `--mock`).
   - **Implementation phases, technical plan & spec (skipped with `--mock` or
     for small surgical fixes):** Dispatch **Spec Writer** to design
     implementation phases, architecture/contracts, exact file targets, and
     verification plans (taking the UI/UX Designer's spec as input when UI is
     involved—in parallel with the inline preview—or working directly from
     research/codebase context for non-UI work).
   - Use §4 (specialist opinion or 3-provider council) if open questions or
     `--council` apply.
4. **Approval Gate:**
   - If an inline preview was built, the **Orchestrator** (in the parent
     thread—child `html_render` calls do not appear here) runs
     `html_preview(path=...)` and checks the rendered PNG for layout, zero
     console errors, **and visual fidelity to the repo's actual tokens,
     primitives, and defaults** (fixing minor drift or bouncing once to
     Implementer if the preview diverged from current UI rules), then displays
     it inline with `html_render(path=..., height=contentHeight)` directly above
     the decision brief.
   - Synthesize Designer and Spec Writer outputs into **one concise, scannable
     decision brief** (scope, key UI/token decisions, implementation phases,
     file targets, docs/primitives relied on, and open questions—do not paste
     raw full specs verbatim) and **wait for user approval** before dispatching
     the Implementer to edit repo files. **Skip this pause (and the inline
     preview) when `--auto` is set.**
5. **Implement (phase-by-phase when multi-phase):**
   - For single-phase work, dispatch **Implementer** with the approved plan
     (and UI/UX spec, if any) and run fast scoped checks after implementation.
   - For multi-phase plans, execute **phase-by-phase** (`Implement Phase N →
     fast scoped check + Verify/Review Phase N` before Phase N+1) so diffs stay
     cohesive. Use `isolation: "worktree"` **only** for truly independent
     parallel phases (worktrees branch from `HEAD` and do **not** copy
     uncommitted edits).
6. **Verify, Review & Docs (skipped with `--mock`):**
   - Dispatch **QA / Verifier** when independent runtime/edge-case/regression
     testing or requested browser/visual UI verification is warranted. Reserve
     heavy full-suite / browser smoke checks for final handoff, and announce
     them before starting.
   - Dispatch a fresh **Code Reviewer** against the scoped diff, and a **Spec
     Writer / Documenter** when docs/specs need updating.
   - Small review findings: fix directly in the orchestrator thread.
   - Substantial rework: dispatch **Implementer**, then a **new** **Code
     Reviewer** (and **QA / Verifier** if behavioral) to re-verify. **Cap
     rework loops at 2 cycles**—if blocking issues remain, stop and escalate to
     the user (in `--auto`, convene a Council first if the block is a design or
     trade-off dispute, then escalate if still unresolved).
7. **Report:** Summarize exact outcomes, flags & effective effort levels used,
   specialists/councils invoked, exact verification results (commands, counts,
   timings), **what was not verified**, key doc sections relied on, changed
   files, and any remaining risks.

## 6. Orchestration Hygiene

- Run independent read-only delegates in parallel (`mode: "async"`), then end
  your turn to wait for completion notifications; run heavy builds/browser
  checks one at a time.
- Before starting a local dev/docs server, check whether the user already has
  one running and leave it untouched; always stop any temporary server you
  started (by PID) before finishing.
- Follow each running delegate's `next`; never poll `task_status` in a loop
  (call `task_status` only after completion wakes you).
- Cancel obsolete or extra delegates with `task_cancel` (never
  `t3_thread_interrupt`).
