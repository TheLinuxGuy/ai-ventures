# All Code Is Slop (Except Mine): Trust Pyramid Reference

Source video: https://www.youtube.com/watch?v=O_zcc6Xl12g

## Purpose

Chapter-complete reference for Lauren Tan's (poteto, SpaceXSI / Grok Bot team) talk on scaling AI coding agents by investing in the agent's *environment* instead of the agent's prompt. The core claim: put corrections into deterministic code (architecture, lint rules, tests, verification) so agents can merge most of their own PRs without quality loss.

This guide focuses on:
- The "trust pyramid": deterministic layers first, prose (rules, skills, `AGENTS.md`) last
- Treating the codebase as the agent's largest input (the garden analogy)
- Turning every agent correction into a lint rule or architecture change
- Verification (runtime, formal, property-based) as the new review surface
- Reported results: ~11,000 PRs in a month at ~0.5% revert rate

## Video metadata

- Title: All Code Is Slop (Except Mine) — Lauren Tan, SpaceXSI
- Creator: AI Engineer (speaker: Lauren Tan, handle `poteto`)
- Duration: 17:31
- Published: 2026-11-14
- Chapters detected: 9

## Global prerequisites

- Already using coding agents (Claude Code, Cursor, Codex, etc.) on a real codebase with PRs
- A linter you can extend with custom rules and a dependency-graph/import checker
- A type system or compiler and an automated test suite
- A way for agents to run the app (for the speaker: Chrome DevTools Protocol against an Electron app)
- Willingness to delete code, ban patterns and clean up old anti-patterns before automating

## Official docs and links

- Speaker: https://x.com/poteto, https://github.com/poteto
- pstack (speaker's plugin, includes the `state chart` skill): https://github.com/cursor/plugins/tree/main/pstack
- Claude Code skills: https://docs.anthropic.com/en/docs/claude-code/skills
- Claude Code hooks (to run lint/typecheck deterministically after edits): https://docs.anthropic.com/en/docs/claude-code/hooks
- Chrome DevTools Protocol: https://chromedevtools.github.io/devtools-protocol/
- TLA+: https://lamport.azurewebsites.net/tla/tla.html
- Lean: https://lean-lang.org

## Overlap with existing notes

Primary overlap targets:
- [`cloud-software-factory-warp-reference.md`](cloud-software-factory-warp-reference.md): the *outer loop* (sandboxed, code-defined, self-improving factory); this talk is the *foundation* that must exist first
- [`claude-code-advanced-course-reference.md`](claude-code-advanced-course-reference.md): skills, rules and `CLAUDE.md` at the single-developer level; this talk argues those are the last layer of trust, not the first
- [`claude-code-elephant-goldfish-model-reference.md`](claude-code-elephant-goldfish-model-reference.md): spec/plan/review/drift workflow; complements verification-first review
- [`claude-code-context-audit-reference.md`](claude-code-context-audit-reference.md): trimming prose context; consistent with moving rules into code

How this reference differs:

| Topic | This file (trust pyramid) | Existing notes |
|---|---|---|
| Where corrections go | Lint rules, architecture, API design | `CLAUDE.md`, rules, skills |
| Review focus | Verification artifacts (videos, screenshots, diagrams, formal checks) | Reading diffs |
| Scope | Codebase/environment quality for high PR volume | Session workflow or org-level factory |
| Comments | Ban ~99%; enforce with lint instead | Not covered |

Tactical vs strategic:
- Tactical: ban one misused API with a lint rule; add forbidden-import rules; write a feature map; give agents a reusable driver CLI.
- Strategic: restructure the codebase so wrong code is hard to write; shift review from diffs to verification artifacts; automate the outer loop only after the inner loop is clean.

## Chapter-by-chapter reference

### 00:00 Turning slop into gold

- Concept:
  - The speaker shipped ~3,000 PRs in a month (heard as "Ploycrests"; read as pull requests), and the team later hit 11,000. Before agents, volume mattered only for outliers ("coding machines"); with agents anyone can be one.
  - Thesis: the engineer's job is to maintain or improve code quality while massively increasing productivity. "Software factory" is reframed as simply *trust*: not blind trust, but investing in the agent's environment so correct behavior is the default.
  - It took about six months to reach thousands of PRs, some shipped overnight; the speaker says it should take others less time.
- Prerequisites:
  - Agents already in daily use; appetite for upfront investment
- When to use:
  - When PR volume from agents is outgrowing your ability to review it
- Example:
  - Instead of reviewing every agent PR line by line, define what "trusted" means (lint clean, tests pass, verified in the running app) and review only exceptions

### 02:03 The trust pyramid and codebase quality

- Concept:
  - Inverted pyramid of where to spend effort, widest first:
    1. Codebase: good API design, architecture, refactoring (deterministic)
    2. Lint rules, type systems, compilers, testing (deterministic)
    3. Verification: runtime and formal; checks invariants and whether the agent understood your intent
    4. Prose: rules, skills, `AGENTS.md`, things requiring judgment (last layer)
  - Agents' outputs depend on their inputs, and the codebase is one of the largest inputs.
  - Whenever you correct an agent, ask how to make that a deterministic check instead of adding a line to rules or `AGENTS.md`; code is more reproducible and more trustworthy.
  - Garden analogy: in 2024 the speaker reviewed ~3 PRs a day from colleagues; now it is ~300. Each engineer is a team of hundreds or thousands of agents. Architecture and guardrails are the concrete foundation new code grows around.
  - Weeds spread: workarounds, anti-patterns, deprecated code and tech debt look like the established pattern, so the next agent copies them. Keep the codebase pristine so agents copy good code.
- Prerequisites:
  - Ability to find and remove existing anti-patterns, not just prevent new ones
- When to use:
  - Before adding yet another bullet to `CLAUDE.md`/`AGENTS.md`
- Example:
  - Agent keeps using a deprecated helper: first delete the helper and migrate callers, then add a lint rule banning it, and only then (if needed) mention it in prose

### 05:00 Dune and enforceable architecture

- Concept:
  - Dune is the team's client framework for Grok Bot, described as "like Next.js for Electron apps". Its value is the encoded constraints and lint rules, not the technology.
  - Ban nuance-heavy APIs: `useEffect` in React is easy to misuse and agents are bad at it, so it is banned in product code and allowed only inside Dune APIs. The problem is categorically eliminated and never needs catching in review again.
  - Context through directory structure: agents imported main-thread code into the renderer (long tasks, jank) in Cursor, an Electron app. Grok Bot/Dune use two conventional top-level directories (`electron-renderer`, `electron-main`, as heard) and forbid cross-imports with a dependency-graph analyzer plus lint rules.
- Prerequisites:
  - Linter with custom rules; dependency-graph checker (e.g. dependency-cruiser, `eslint-plugin-import` restrictions, Nx/Bazel visibility rules)
- When to use:
  - For any API with a "needs nuance to use well" reputation; for any architectural boundary (process, layer, package) agents tend to cross
- Example:
  - Ban `useEffect` outside a small `hooks/` allowlist; add a rule failing any import from `main/` into `renderer/`, with an error message explaining the correct alternative

### 06:56 Replacing comments with lint rules

- Concept:
  - Agents use markdown (docs, code comments, rules, skills) to write justifications for not doing the right thing, or over-rotate on a small correction and treat it as an unbreakable rule.
  - Cursor example: agents used imperative timers (`setTimeout`, `requestAnimationFrame`, `requestIdleCallback`) as quick fixes over an architecture clash between VS Code's imperative style and React's declarative style. Many timers being created and destroyed triggered major garbage collection and jank, and long justifying comments let the pattern spread.
  - Grok Bot's response: ban ~99% of comments (they go stale, humans skip them, they give agents an escape hatch, and they are not enforceable). Replace them with lint rules whose error messages tell the agent to fix the root cause rather than patch around it.
  - Principle: every correction becomes a deterministic check or a categorical elimination via better API/architecture. Enough rounds and review has little left to catch, so agents can merge most of their own PRs.
- Prerequisites:
  - Custom lint rules with good, instructive error messages
- When to use:
  - When you see the same agent mistake twice; when agents justify shortcuts in comments
- Example:
  - Lint rule message: "Timers hide ordering bugs. Fix the lifecycle/state cause instead of scheduling around it." Pair with a rule rejecting `// eslint-disable` or justification comments for that rule

### 09:40 Runtime verification and feature maps

- Concept:
  - Review is shrinking into inspecting verification artifacts: videos, screenshots, diagrams, formal verification.
  - Runtime verification = give the agent a way to run the code and use the same debugging tools humans use (e.g. Chrome DevTools Protocol).
  - Feature map: a site map of every feature from the user's point of view, kept inside runtime-verification skills. It gives agents shared vocabulary so "the thingy in the left sidebar" is unambiguous.
  - Custom CLIs inside skills let agents reuse the same driver each run, which cuts tokens and is itself testable.
- Prerequisites:
  - A scriptable app surface (DevTools protocol, Playwright, accessibility tree) and a skills mechanism
- When to use:
  - Any UI or runtime behavior the agent cannot validate from unit tests alone
- Example:
  - Skill `verify-app` containing `FEATURES.md` (sidebar > chats > new chat, etc.) and a `app-driver` CLI that launches the app, performs a named flow, and saves a screenshot/video for the PR

### 10:50 Formal verification and UI testing

- Concept:
  - Formal verification is still experimental for the team but "very promising" and has already found bugs; it is another layer, not a silver bullet.
  - TLA+ model-checks major user flows (example: notifications across multiple devices and platforms).
  - Lean proves properties of algorithms (example: their own virtualization library, checking for flicker/jitter).
  - Property-based testing for UIs with a library the speaker named "Bombadil" (as heard; spelling unverified), which has caught a few UI bugs.
- Prerequisites:
  - Flows or algorithms with clear invariants; willingness to let agents write and maintain specs
- When to use:
  - Concurrency, sync, multi-device state, or core algorithms where example-based tests miss edge cases
- Example:
  - Have an agent write a TLA+ model of a notification-dedupe flow across two devices, run the model checker, and attach the counterexample trace to the PR

### 11:51 Spending tokens on verification

- Concept:
  - A tweet from "Cindy" (as heard) described being unable to trust agents six months earlier because of subtle merged bugs; now 70% of her daily tokens go to verification. The speaker sees the same: most of their tokens go to verification.
  - None of the techniques are new; they were prohibitively expensive to write and maintain. Agents cut that cost, so testing and verifying everything becomes economical ("a golden age of software testing and verification").
  - Formal verification also helps check whether the agent understood your intent. The `state chart` skill in the speaker's pstack plugin visualizes state machines from the user's perspective, reviewed alongside videos and screenshots.
- Prerequisites:
  - Token budget that tolerates verification-heavy runs
- When to use:
  - When deciding budget split between "write code" and "prove it works"
- Example:
  - Aim for the majority of agent spend on tests, runtime checks and verification passes; track it as a ratio per PR

### 13:32 11,000 PRs and a 0.5% revert rate

- Concept:
  - Reported results for the Grok Bot team: ~11,000 PRs to production in one month; a new stable client roughly daily; 227 people contributed at least one PR in October, including drive-by contributors with little context.
  - Revert rate fell relatively and sits steady at about 0.5%.
  - Performance improved versus launch (startup, typing, opening and switching chats) despite the volume; still an Electron app, so a performance ceiling remains.
- Prerequisites:
  - Metrics: PR count, revert rate, startup/interaction latency
- When to use:
  - To justify the upfront investment, or to define success metrics for your own rollout
- Example:
  - Track weekly: PRs merged, revert %, p50/p95 startup time, chat-switch latency; alert if revert % climbs as volume rises

### 15:11 Foundations before software factories

- Concept:
  - Before building a factory, fix corrections at the codebase level first: add a lint rule to block new anti-patterns, clean up old ones, and make verification strong. This is a prerequisite to automation anyway.
  - If the inner coding loop produces slop, automating it only produces more slop and burns more tokens.
  - Once foundations exist, the outer loop becomes easy. Grok Bot offers connectors, routines, and Cursor cloud agents/projects for orchestrating hundreds or thousands of agents. Example: on each release it spins up a Cursor project that fuzzes the whole build by using the app like a real user, opens a fix PR per bug, and auto-merges.
  - Claim: because the codebase is good enough, PRs tend to be good by default and most product code no longer needs deep human review.
- Prerequisites:
  - Chapters above in place: architecture constraints, lint rules, tests, runtime/formal verification
- When to use:
  - Only after the inner loop is reliably clean; then add routines/cloud agents
- Example:
  - Release-triggered routine: build, fuzz via the app driver, file a PR per found bug, auto-merge when lint, tests and verification artifacts pass

## Practical implementation checklist

- [ ] List the last 10 corrections you gave an agent; mark which could be lint rules or API/architecture changes
- [ ] Add lint rules for the top three, with error messages that say how to fix the root cause
- [ ] Ban or wrap nuance-heavy APIs (the `useEffect` pattern) so misuse is impossible in product code
- [ ] Encode architectural boundaries in directory structure and forbid cross-boundary imports
- [ ] Remove existing anti-patterns agents could copy (the weeds)
- [ ] Reduce comments; stop agents from writing justification comments for skipped rules
- [ ] Give agents a way to run the app; write a feature map; wrap the driver in a reusable CLI
- [ ] Require verification artifacts (screenshot, video, state diagram) on UI PRs
- [ ] Trial TLA+/Lean on one concurrency-heavy flow or core algorithm
- [ ] Track revert rate and performance as volume rises
- [ ] Only then automate the outer loop (routines, cloud agents, auto-merge)

## Companion files

- [`cloud-software-factory-warp-reference.md`](cloud-software-factory-warp-reference.md)
- [`claude-code-advanced-course-reference.md`](claude-code-advanced-course-reference.md)
- [`claude-code-elephant-goldfish-model-reference.md`](claude-code-elephant-goldfish-model-reference.md)
- [`claude-code-context-audit-reference.md`](claude-code-context-audit-reference.md)

## Notes and caveats

- **Transcript sources:** the YouTube auto-caption download failed with `HTTP Error 429` and Brave/Firefox cookies were unreadable in this environment, so there was no VTT cross-check. This reference is based on the local Whisper transcript (`mlx-community/whisper-large-v3-turbo`) alone; Whisper's trailing loop ("I'm going to go to the next video") was a hallucination and was discarded.
- **Corrected by hand:** "Ploycrests" read as pull requests; "lit rules" as lint rules; "Groffbot/Grofbot/Gropbot" as Grok Bot (per the video description); "Potato" as the speaker's handle `poteto`.
- **As heard, unverified:** "Bombadil" (property-based UI testing library), "Dune" directory names (`electron-renderer`/`electron-main`), "Cindy" and her tweet, "Brett Taylor" (likely Bret Taylor; mentioned only as an anecdote and not used here), "Asian UIs" (likely agent UIs).
- **Numbers:** the 3,000 PRs figure is from the talk's opening; 11,000 PRs/month, ~0.5% revert rate and 227 contributors (October) are from later chapters and the description.
- Speaker is employed by the vendor behind the example product; results are self-reported and specific to an Electron desktop app. The principles transfer; thresholds do not.
- Not Claude-specific. Lives in `claude/` as general agent-workflow guidance per the repo routing rules, alongside the Warp software factory reference.
