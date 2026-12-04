@/home/eryoma/.codex/RTK.md

## Repository work

These are defaults. Follow the repository's conventions and approved
specifications for the task at hand.

- Inspect the working tree and relevant instructions before editing. Keep
  changes scoped and preserve unrelated work.
- Commit or push only when authorized. Stage explicit paths, inspect
  `git status` and the staged diff, and keep each commit focused on one
  coherent change. Follow the repository's message and trailer conventions.
  Preserve unrelated staged work and run the configured hooks.

## Graph execution

Use this protocol for substantial work with multiple independently verifiable
deliverables or coordination across workers. Routine tasks can proceed directly.
Follow any more specific repository protocol and the active Codex permissions.

### Plan and approve

1. Inspect the working tree, relevant code and tests, and existing task state.
   Record the deliverable, scope, inputs, constraints, and acceptance checks
   before implementation. Give each check a stable ID.
2. Create a root task and bounded child tasks in the repository's tracker.
   Use Beads in repositories configured for it. Give each child one primary
   output and explicit acceptance checks. Add an edge only when one task
   consumes another's output, and check the graph for cycles.
3. Present the graph and obtain approval before implementation. Reuse an
   already approved graph when its scope and acceptance checks still apply.
   Record material changes to that contract and obtain approval before acting
   on them.
4. If a tracker required by the repository is unavailable, report the blocker.
   Get authorization before installing tools, initializing a tracker, or
   changing hooks.

### Execute and integrate

- Claim ready tasks before starting them. Confirm their dependencies passed
  and their inputs are available. Continue independent work when a failure
  blocks only part of the graph.
- Delegate only when authorized and supported by the active session. Use a
  separate worktree and branch for each writing worker when delegating in a
  Git repository. Confirm the worker is in the assigned directory before it
  edits. If required isolation is unavailable, agree on an alternative before
  launch.
- Give workers the task ID, scope, base revision, inputs, expected output,
  acceptance checks, and commit permissions. Record worker identity and
  worktree details in the tracker. Supply reviewed dependency outputs
  explicitly when they are absent from the worker's checkout.
- The lead owns shared decisions, reviews worker output, and integrates it
  using the repository's Git workflow. Serialize changes to shared files.
  Preserve unrelated work and keep local evidence out of commits unless
  the repository calls for it.

### Verify, recover, and hand off

- Run deterministic checks first, then inspect artifacts and review edge
  cases. When independent verification is required, use a fresh session
  isolated from the implementer and verify the exact candidate revision or
  artifacts. Rerun affected checks after integration.
- Record each check as pass, fail, or unresolved in the tracker, with the
  candidate revision or artifact, command or observation, and result.
  Release dependent tasks only after their inputs pass. Give failed checks
  a scoped correction and reverify the result. Reopen accepted work when
  changed inputs or new evidence invalidate its verdict.
- On resumption, reconcile tracker status, worktrees, artifacts, and the
  current working tree before selecting the next ready task. Preserve useful
  decisions and evidence in the repository's designated locations.
- Close child tasks only after acceptance and integration. Close the root
  only once all required outputs exist and final checks pass. Report the
  deliverables, verification results, and any remaining blockers or required
  approvals.

## Commit rules

Use [Scoped Commits](https://scopedcommits.com/) by default. Follow the
repository's commit conventions when it specifies its own.

```text
<scope>: <imperative description>

Explain why the change is needed and any non-obvious consequences.

Assisted-By: LLM
Signed-off-by: Name <email>
```

- Use a real subsystem or directory name as the scope. For repository-wide
  changes, use the repository's root or cross-cutting scope if defined.
  Avoid Conventional Commits type prefixes such as `feat:` and `fix:`.
- Limit the full subject to 50 characters and wrap prose in the body at 72
  characters. Use a specific imperative subject. Avoid emojis, vague
  subjects, and references that require conversation context.
- Include `Assisted-By: LLM`. Use `git commit --signoff` to generate the
  `Signed-off-by` trailer from the configured committer identity. Stop before
  committing if the identity is missing or invalid.
- Stage explicit paths only. Review `git status` and `git diff --cached` before
  committing. If unrelated work is staged, leave the index intact and commit
  only when you can isolate the authorized changes safely. Avoid blanket
  staging, destructive resets or cleanups, stashing unrelated work, force
  pushes, and hook bypasses.
- Validate the proposed message before committing. Afterward, use
  `git log -1 --format=%s | awk 'length > 50'` and
  `git log -1 --format=%b | awk 'length > 72'` to check the recorded message.
  Inspect both trailers with `git log -1 --format=%B`.

## Compatibility and dependencies

- Treat public APIs and published packages as compatibility surfaces. Check
  callers before changing behavior. Document deliberate changes and follow
  the project's deprecation and release policy.
- Where relevant, document ownership, lifetime, error handling, thread
  safety, and performance guarantees. Record assumptions when the specification
  leaves behavior open.
- Prefer existing dependencies or the standard library where suitable. When
  adding a dependency, record its provenance and license, pin fetched inputs
  to immutable revisions or verified hashes, and keep implementation
  dependencies out of the public interface where practical.

## Verification

- Use the repository's checked-in build and test commands. Verify the final
  candidate, and record the commands, results, and any configurations you
  could not check. Keep existing quality gates intact when a check fails.
- For build-system changes, check clean, incremental, and no-change builds
  where relevant. Keep generated outputs in the build tree and local machine
  settings out of shared configuration.
- For install or export changes, build a minimal external consumer against a
  temporary install using the documented package entry point. Check exported
  usage requirements for leaked source or build paths and internal flags.

<!-- BEGIN BEADS CODEX SETUP: generated by bd setup codex -->
## Beads Issue Tracker

Use Beads (`bd`) for durable task tracking in repositories that include it. Use the `beads` skill at `.agents/skills/beads/SKILL.md` (project install) or `~/.agents/skills/beads/SKILL.md` (global install) for Beads workflow guidance, then use the `bd` CLI for issue operations.

### Quick Reference

```bash
bd ready                # Find available work
bd show <id>            # View issue details
bd update <id> --claim  # Claim work
bd close <id>           # Complete work
bd prime                # Refresh Beads context
```

### Rules

- Use `bd` for all task tracking; do not create markdown TODO lists.
- Run `bd prime` when Beads context is missing or stale. Codex 0.129.0+ can load Beads context automatically through native hooks; use `/hooks` to inspect or toggle them.
- Keep persistent project memory in Beads via `bd remember`; do not create ad hoc memory files.

**Architecture in one line:** issues live in a local Dolt DB; sync uses `refs/dolt/data` on your git remote; `.beads/issues.jsonl` is a passive export. See https://github.com/gastownhall/beads/blob/main/docs/core-concepts/sync-concepts.md for details and anti-patterns.
<!-- END BEADS CODEX SETUP -->
