---
name: orchestrate
description: >-
  Coordinates specialist agents in T3 Code for iterative UI mockups and
  design, implementation and review. Use when the user requests orchestration,
  an agent team, the design-build-review workflow or a --mock session.
---

# Multi-Model Orchestrator

Delegate all non-trivial work through `delegate_task`. The parent scopes and
routes tasks, prepares briefs, checks and displays previews, resolves differences,
fixes minor review findings, runs final checks and reports results.

## Four UI options

Require exactly four options from the Designer for every UI design proposal,
including `--mock` and full UI features. Give the Designer the current design
and user goal. If starting from scratch, state a conventional baseline. The
baseline is context and never counts as an option.

- **A and B · Improvements.** Refine the existing design in two distinct ways.
  Keep its core workflow recognizable and identify what each makes easier.
- **C and D · New ideas.** Each must change how information is organized or
  how the user completes the task. Explain how each differs from the baseline
  and from the other new idea. Cosmetic variations alone do not qualify.

Keep the same goal, constraints and representative content across all four.
For each, require a stable letter, short name, concrete layout and interaction,
benefit and tradeoff. The Designer must compare all four against the same
criteria, choose exactly one and finish with **Designer recommends [letter] · [name]**
and a short explanation of why it best serves the goal and what it costs.

**Parent check before handoff.** Return incomplete sets, duplicate concepts
or a missing or ambiguous pick to the Designer for correction. Pass the four
specs and the Designer's exact recommendation and rationale to the preview
builder and planner, including on repair. Preserve this advice in every review
round. The user's selection takes precedence for implementation.

## 1. Iterative `--mock` workflow

**Research → Designer → Preview → (Feedback → Designer → Revised preview) × N → Approval → Save**

This is the interactive path. Apply §2's `--auto` rule throughout when set.
Keep this route and its flags for follow-ups on the same mock until changed.
Keep using it even for small single-module changes (§6). Five or more rounds
are normal. The user decides when to stop. There is no minimum or cap.

### Start once

Resolve models and read project rules and local skills (§§2–4). Have **Sol**
map the current UI and relevant constraints. Repeat research only for new gaps.

If a mock library exists, read its guide, index, linked flow and relevant
mapping. Resolve each part by its documented scope and status. A stage may show
older shared controls. Use the current reference for each part and flag open
decisions even within a locked screen. A display code may cover multiple
variants. Track the reference, entry state (fragment, query or selection),
active variant and save destination separately.
Even a repo file named `scratch` is a reference until a save is authorized.

### Fonts for all mocks and previews

Find the repo's font stylesheet or local font files and preserve the project's
family, weight and style mappings. Include the paths and these rules in every
build, revision, repair and save brief.

- Reuse the stylesheet or link the files with `@font-face`. Never embed font
  bytes in HTML, CSS or JS (including Base64 data URLs), copy font files into
  the mock or fetch fonts from a CDN.
- Use relative URLs from the referencing CSS or HTML. Temporary files outside
  the repo may use absolute `file:` URLs. Rebase them when saving into the repo.
- Check that the expected faces load and generated files contain no embedded
  fonts. If the inline viewer blocks local fonts, use the project's fallback
  stack there, recheck wrapping and clipping, and disclose the substitution.
  Keep repository fonts in the full-size mock.

### Repeat for the initial design and every requested change

**Baseline.** Start r1 from the current UI or conventional baseline. For each
later round, use the option the user selected or asked to refine in the
immediately preceding round. If none, use that round's recommendation.
Revisit an older design only on request. Letters are local to each round.

**Deferred decisions.** Give each explicitly postponed decision its own
toggle in every revision mock until the user resolves it. Its alternatives
never occupy an A–D slot. For example, a Tabs / Menu toggle lets the user
try both controls in each of four fresh designs. Toggling, picking a design
or using `--auto` leaves the decision open. Once resolved, apply the choice
across all four and remove that toggle.

1. **Astra** (default `high`) proposes four fresh options from the same
   baseline every round, even for feedback targeting one option. A and B
   refine it in two distinct ways. C and D each rethink its information
   structure or workflow. Apply feedback and settled decisions to all four,
   specify how each deferred alternative works in each design, explain
   each change from the baseline and recommend one current option.
2. **Parent** checks the four proposals against the feedback and any previous
   round. With the toggles held fixed, all four designs must still be
   distinct. Return recycled designs, missed feedback or missing alternatives
   to Astra for correction.
3. **Opus** builds all four current proposals in one interactive comparison
   outside the repo unless `--no-preview` is set (see Modifiers). Keep prior
   revisions available separately.
4. **Parent** checks and renders the comparison (§1 Preview) and relays the
   current pick and reason. In preview or text, identify the baseline
   (e.g. `r3 based on r2·D`) and list any deferred choices. Only interactive
   runs wait for feedback.

Pass both delegates Sol’s findings, the active preview path, entry state,
revision, baseline revision and option, variant choices, settled and deferred
decisions, exact feedback, flags, efforts and sources. Give Opus all four
current specs and Astra's recommendation. Answer questions without editing.
A request for changes starts another round, even if it includes conditional approval.

### Approval and save

In interactive mode, identify the approved revision and option by letter or
name. A recommendation or initially visible option alone is not approval.
Once the choice and requested destination are clear, save without asking
twice. With no save request, keep the artifact outside the repo and give its
path. Clarify ambiguous interactive selections or targets before writing.

Send **Opus** the selected revision, option, deferred choices and exact target.
Report any still-provisional choices when saving. Save only the selected
option without the comparison controls or recommendation unless the user
requests the comparison itself. Preserve the design and behavior at native size.
Keep stable IDs and update required mappings, index entries, flow links
and thumbnails per local rules. Respect the scope of each mapping.
Check the saved file, linked assets and required project checks. Briefly report
paths, results and gaps. Skip separate Spec, QA and Review delegates throughout
mock mode. Production work requires its own request and follows §6.

### Modifiers

- `--no-preview` replaces the comparison build and render with all four options
  and the recommendation in text. List deferred alternatives separately.
  Wait for a choice only in interactive mode.
  Have Opus build and verify only the selected option.
- `--auto` uses the user's choice or defaults to the Designer's recommendation.
  Proceed without pausing. Keep all four in the final comparison when shown.
  Save to the requested destination. If a save was requested without a clear
  target, use a new path following local conventions. With no save request,
  keep the artifact in temp. Report the path and show the final inline preview
  unless `--no-preview` is set.
- `--council` runs once on the core question before the first design.

### Preview

Show all four working designs in one interactive HTML mock. Use a compact,
keyboard-accessible A–D switcher with names and groups (Improvements and New
ideas). Open on the current round's recommendation unless the user selects
another option in this round. Keep the recommendation and reason visible
inside the mock while switching.
Label the recommended option in text and distinguish it from the active one.
Keep these review controls outside the design's layout.

Place labeled, keyboard-accessible decision toggles beside the A–D switcher.
Changing a toggle updates the active design in place and preserves the other
toggles. Switching designs retains all toggle values. Keep each deferred
choice available across revisions and treat the displayed value as provisional.

Inline the preview CSS and JS, keeping font files linked as above. Support
interactive states without CDN requests. Use transparent outer elements,
no outer frame, title or side padding, and fluid width within 728 px.
Include only needed tokens. Avoid viewport height units
and `height: 100%` on `html` or `body`. Keep these display constraints out
of saved layouts. Use a separate inline view when a full-size file needs it.
Initialize the temporary preview in the requested view, even when a bare file
path opens a different default. Preserve the saved file's normal startup and
deep links. Verify the requested state in the rendered preview.

In the parent thread, run `html_preview(path=...)`. In a temporary test copy,
script activation of each switch. Test every deferred alternative on A–D.
Verify the design changes as specified, the active letter stays put when
toggling, and toggle values persist when switching designs. Check that the
visible pick and rationale still match the Designer's handoff. Check
grouping, overflow, fidelity and console errors. Send failures to Opus for one
repair and recheck. If still broken, report the gap and present the verified
four options and recommendation in text. Render a working comparison with
`html_render(title=..., path=..., height=clamp(contentHeight, 80, 2000))`.
Only parent renders appear in the conversation.

## 2. Flags and effort

Parse workflow flags anywhere in the request. Ignore quoted examples and
flags under discussion. Combine modes as described in §1.

**`--auto` runs end to end without workflow pauses.** Treat it as the user's
advance approval for the requested work. It overrides every confirmation,
feedback and “ask first” step in this skill and project instructions, including
local skills. Apply it in every phase and delegate brief. Resolve open choices
from the evidence or §5, proceed and report assumptions. Keep the requested
scope, verification and role boundaries. If a required input or tool is
unavailable, finish independent work and report the blocker. Runtime permissions
are unchanged.

Outside mocks, `--auto` skips inline previews. `--no-preview` alone keeps
text approval. `--council` requests §5 before settling the plan.
`--model=<model>` routes every delegated job (all specialist roles and council
seats) to one model instead of the §3 defaults.

Apply **role override → global override → mode default → role default** to
every specialist, including council members. Use `--<role>=<level>` (aliases
below) or `--effort=<level>`. Map the resolved level to each selected model's
live option key and validate against its live options. Clamp excessive global
effort—and inherited mode/role defaults under `--model`—to the model's highest
supported standard level (or omit if unsupported) and report it. Stop on
unsupported explicit role overrides or unknown values. Reserve `persistent` for
explicit per-role opt-in.

## 3. Model resolution

Call `orchestrator_capabilities` once per thread before the first dispatch.
Refresh only on error or a user-named provider change. Resolve required roles
only. Set `target.providerInstanceId`, `target.model` and `target.options`
explicitly on every call. Stop and report unavailable models or providers
without substituting a model or falling back to native agents.
Omit `runtimeMode` unless supervision is requested.

When `--model=<model>` is set, resolve `<model>` once among enabled providers
via `orchestrator_capabilities` (use `search` if not in the short list) and use
that provider and model for every dispatched role instead of the table below.
Accept an exact catalog ID, `<provider>:<model>`, or a family shorthand (picking
the latest version in that family, applying the flagship rule for `gemini`, and
preferring a model's native provider when listed on multiple providers). Stop
and report if unavailable or still ambiguous, without substituting. Specialist
names elsewhere (**Sol**, **Astra**, **Opus**) still refer to their roles—keep
separate `delegate_task` roles, briefs, read-only boundaries and fresh contexts.

| Role | `delegate_task` role | Flag (aliases) | Provider | Model | Default `target.options` |
| --- | --- | --- | --- | --- | --- |
| **UI/UX Designer** | `design` | `--design` (`--designer`) | `codex` | `gpt-6.3-astra` | `{"reasoningEffort": "max"}` (`high` in `--mock`) |
| **Implementer / Coder** | `implementation` | `--code` (`--impl`) | `claudeAgent` | Latest `claude-opus-*` | `{"effort": "medium"}` |
| **Spec Writer / Documenter** | `general` | `--spec` (`--plan`, `--docs`) | `antigravity` | Latest flagship `gemini-*` (no `orchestrator-*` or light tiers) | `{"thought_level": "high"}` |
| **Code Reviewer** | `review` | `--review` | `antigravity` | Latest flagship `gemini-*` (no `orchestrator-*` or light tiers) | `{"thought_level": "high"}` |
| **Researcher / Investigator** | `research` | `--research` (`--debug`) | `codex` | Latest `gpt-*-sol` | `{"reasoningEffort": "medium"}` |
| **QA / Verifier** | `test` | `--qa` (`--test`) | `codex` | Latest `gpt-*-sol` | `{"reasoningEffort": "medium"}` |

## 4. Briefs and responsibilities

Read applicable `AGENTS.md`, `CLAUDE.md` and matching `SKILL.md` files under
`.claude/skills/` and `.agents/skills/`. Follow the local skill's reading
instructions. Otherwise open only the relevant sections, source and tests.
Skip archives unless requested.

Delegates have no parent history. Reuse a short instruction block in **every**
dispatch, including revisions, repairs, saves, council seats and fresh reviews.
Check each brief for these four items before sending.

- “Read and apply these instructions before starting” followed by the checkout
  root and exact paths to the applicable rules and matched skills (see §7).
  Never rely on auto-discovery or a previous delegate's context.
- The active flags and their effect. Under `--auto`, explicitly tell the
  delegate to proceed without any local approval pauses within its assignment.
- Goal, allowed edits, target files, references, evidence and expected output.
  Include the display code, variant and entry state when relevant. Put the
  four-option requirements directly in every UI design brief and the §1
  comparison requirements in every visual preview brief.
- “Do not spawn subagents unless explicitly instructed.” For research, design,
  planning and review include “Do not edit files. Report findings only.”
  Authorize writes only for the assigned deliverable. Supervision settings
  only control approval prompts.

### Role responsibilities

- **Researcher** investigates sources, code, bugs and performance. Return
  paths, lines, URLs, reproduction steps, diagnostic evidence and unknowns.
- **Designer** grounds the four options in research, local guides, visual
  identity, tokens, themes and existing components. Cite sections, exact primitives,
  token names and defaults. Specify layout, states, interactions, accessibility
  and deliberate deviations. Leave undecided rules open. In later rounds
  focus on what changed. Leave engineering plans to the Spec Writer.
- **Spec Writer** translates requirements and designs into phases, files,
  contracts, edge cases and verification plans. Maintain affected specs,
  ADRs, architecture, equations and component docs.
- **Implementer** changes only the requested parts and respects locked layers.
  For UI, read actual token CSS, component styles and reference views. Reuse
  exact tokens, typography, dimensions, borders, shadows and states.
  Keep existing controls faithful. Avoid generic substitutes. Run scoped checks
  and report files, output and timing. Flag conflicts without weakening tests,
  bypassing rules or editing unrelated code.
- **QA** independently tests behavior, edge cases, regressions and requested
  browser interactions against the design. Report evidence and gaps without
  patching production code.
- **Reviewer** always starts fresh. Provide approved scope, exact files and
  diff base excluding pre-existing edits. Audit correctness, architecture,
  design fidelity and coverage. Return severity, `file:line` and concrete fixes.

## 5. Questions and council

Use existing evidence for routine questions. For a material unresolved
question, seek a fresh read-only opinion from the relevant specialist.

For `--council` or a complex or high-stakes decision, send the same neutral
question and evidence to three fresh read-only delegates in parallel.

- **Claude (`claudeAgent`)** latest `claude-fable-*` (UI/UX/design) or latest `claude-opus-*` (architecture/engineering), default `medium`.
- **Antigravity (`antigravity`)** latest flagship `gemini-*`, default `high`.
- **OpenAI (`codex`)** `gpt-6.3-astra` (`max`, `high` in `--mock`) for UI/UX/design or latest `gpt-*-sol` (`medium`) for non-UI.

Use §3 option keys. Apply `--code` to Claude, `--spec` to Gemini and
`--design` or `--research` to the corresponding OpenAI specialist.
Under `--model=<model>`, run all three fresh read-only council delegates on
that model instead of the three providers above, mapping each seat's resolved
effort to the model's live option key.
Weigh consensus and dissent against project rules and evidence.
Surface genuine product preferences to the user. Under `--auto`, decide and report why.

## 6. Standard workflows

Outside mocks, stop at the requested deliverable.

- **Research, audit, spec or docs only** — dispatch only the relevant roles.
- **Small single-module change** — Implementer → fresh Reviewer. Unless
  `--auto` is set, pause for material risk or ambiguity.
- **Bug, regression or performance fix** — Researcher isolates → fix plan
  (Spec Writer for multi-file or architectural changes) → approval unless
  `--auto` → Implementer → QA verifies fix and regression → fresh Reviewer.

### Full feature

1. Orient (§§2–4), research as needed and resolve major decisions (§5).
2. For UI, obtain and check the four options and recommendation. Always
   commission an implementation plan from the Spec Writer. For UI, have Opus
   prepare the §1 comparison in parallel with planning unless `--auto` or
   `--no-preview`. Under `--auto`, use the user's choice or the Designer's pick.
3. Skip this step under `--auto`. Otherwise check and show any preview (§1).
   For UI, present all four options and the recommendation even in text.
   Present scope, key decisions, phases, files, references and open questions.
   For requested design revisions, refresh the §1 comparison and affected plan.
   Wait for approval even when the brief is text only.
4. For UI, align the plan with the selected option. Give Opus the plan and
   any selected design and accepted preview. Keep review controls and unused
   options out of the product. Implement one phase at a time.
   Run scoped checks, verification and review before
   the next phase. Use `isolation="worktree"` only for independent
   parallel phases after verifying the inputs as described in §7.
5. Use independent QA where warranted, a fresh Reviewer for each scoped diff
   and the Spec Writer for affected docs. Send substantial fixes to Opus,
   then repeat fresh review and behavioral QA as needed. After two corrective
   cycles, escalate remaining blockers. Under `--auto`, consult the council
   first for unresolved design disputes.
6. Report files, outcomes, flags, efforts, delegates, key references, exact
   checks, counts, timings, unverified items and risks.

## 7. Execution

Before requesting a worktree, compare required rules, skills, references and
source with HEAD, including untracked files. New worktrees start from HEAD.
If inputs differ, prefer `isolation="shared"` and serialize overlapping edits.
If a worktree is required, supply absolute read-only paths to the current
guidance and references. Identify which stale copies they replace in the brief.
Have the delegate verify these inputs before working and report any missing
source dependencies before attempting the affected changes.

Run independent read-only tasks in parallel (`mode="async"`). Follow each
task's `next` without polling. Cancel obsolete work with `task_cancel`.
Announce heavy builds and browser smoke tests before final handoff and
run them serially. Leave existing servers alone and stop any temporary
server you started by PID.
