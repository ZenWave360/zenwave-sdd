---
name: zenwave-gate-check
disable-model-invocation: true
description: Run the checklist of the gate between the HITL and the AFK loops of one iteration - an approved verification contract with a check for every guarantee, models lint clean, no open question that stops it, generated code up to date, test data that loads and covers every task, a `docs/project.md` that records where the test data is, how long the full suite takes and which tests fail at the baseline, a board that parses as a DAG, covers every outcome and guarantee, and points at real model lines, the AFK configuration and worker CLIs in place, a clean tree - and report each item with its evidence, so the person can decide and tag the baseline. Read-only. Use when the person thinks an iteration is ready to hand to the agents.
---

# Gate check

The gate is the person's decision: they have read the projections of the models, answered the agents' questions,
and approved the verification contract, the test data and the board. This skill checks what can be checked without judgement, so nothing is
forgotten, and gives them the commands to tag the baseline. It changes nothing: when `docs/project.md` lacks a fact (items 10,
11 and 12), it prints the line to add and leaves the file as it is.

## Checklist

The paths of iterations, glossary and ADRs in this skill, and of the board, are the defaults. Where the `spec` block of
`docs/project.md` has `iterations`, `glossary` or `adrs`, what it says goes instead.

Run every item, even after a failure, and report all of them. Each one is ✅ with its evidence, ❌ with what is
wrong and how to fix it, or 👤 for what only the person can confirm.

### Models

1. **Lint is clean** for every ZDL of the iteration and its ZFL, if there is one: `bash .zenwave/bin/lint-zdl.sh --strict`,
   which takes the files of the `spec` block of `docs/project.md`; without a block, name them. No errors, `spec.*` included; list the warnings. Those of the model checker (`zfl.explore.*`) do not fail the item: list them with what
   was decided about each, or as 👤 when you find no decision.
2. **The models agree**: every command, event and view of the event models exists in its ZDL. With a ZFL: every
   `@zdl(...)` path resolves, its commands and events exist, every `@compensates(x)` names a command.
3. **No open question stops this iteration.** Read `blocks:` in every `docs/questions/Q-*.md`. ❌ for each one that is `all`, that
   links a use case of this iteration, or whose `blocks:` is missing or is neither links to use cases, task ids, `all` nor `nothing`.
   It is decided with `zenwave-grill-models`, or the person narrows its `blocks:`; never propose to narrow it just to pass. 👤 for the rest,
   those of tasks and of `nothing`: list them, so the person knows what they leave open. ❌ when a closed one is still there: its
   answer goes to the spec or an ADR, and the file is deleted.
   **No loose doubt in the models**: `grep -n "TODO(question)"` in the models of the iteration. ❌ for each one without `Q-<nn>`
   (decide it and remove the comment, or write the question; several small ones can share one), and for each one whose
   question file no longer exists. With its question, what `blocks:` says counts.
4. 👤 **Challenged**: the person ran `zenwave-grill-models` on the current models and the frontier was empty.
5. 👤 **Projections reviewed**: diagrams, sequence diagrams per branch, state machines, API contracts.

### Generated code (when the project uses ZenWave SDK)

6. **Up to date**: `docs/project.md`'s staleness check (packaged ZDLs against the working copy) prints nothing, and the
   last regeneration is committed (`git status` clean after it). After a model change on existing code: the
   curated diff (`.zenwave/handoff/<iteration>/regen-reference-*.patch`, from `zenwave-regenerate` or by hand) is
   committed, and each compile stub and each listener left out has a task on the board.
   **One version**: when the models come from a released package, `zenwave-scripts.zw` and the build file (`pom.xml`)
   name the same version, and so does every address in `docs/project.md` that names a release tag of those models. ❌ for each
   one that differs: print the line to change. An address at `main` is not a failure.
7. **It builds**: `docs/project.md`'s compile command passes.

### Test data

8. **Loads**: the test data validation from `docs/project.md` (repository tests against `data.sql`, service tests loading
   the JSON aggregates) runs with no failure while **loading** the data (`ScriptStatementFailedException`,
   `Error reading json test data`). Other failing tests are item 12. Note how long this run took: item 11 uses it.
9. **Covers the board**: every AFK task with behavior has `test data:`, and every chain id or fixture it names exists
   (chain ids in the `data.sql` header, fixture files under `src/test/resources/data/`).
10. **`docs/project.md` points at the test data**: its "Where things are" table has a row for it that names
    `src/test/resources/data.sql` and what the header holds (the scenario matrix and the chain ids, and the fixed test
    "now" with how tests read it, a `Clock`). ❌ when the row is missing or still the
    `<after test data: ...>` placeholder: print the row to add, built from the `data.sql` header.
11. **`docs/project.md` names the duration of the full suite and what it needs** (containers, Docker), next to the full-suite
    command. Measure it from the run of item 8; when `docs/project.md`'s full-suite command is a different one, say that the
    number is of the part that ran. ❌ when it is missing or still the `<after generation: ...>` placeholder: print
    the line to add, with the measured number, for example
    `# about 10 minutes; needs Docker (Testcontainers starts the docker-compose)`.
12. **Known failing tests at the baseline**: every test that fails in the run of item 8 is listed in `docs/project.md`
    as known, with its cause, or is named in the `tests:` of a board task that makes it pass, as the checks of the contract are. ❌ for each one in neither
    place: print the line to add to `docs/project.md`, or the task to write. ✅ with "none" when nothing fails.
13. 👤 **Approved**: the person reviewed the scenario and coverage matrices.

### Board

14. **Parses as a DAG**: `bash .zenwave/bin/check-board.sh` passes (format, unique ids, blockers exist, no cycles, no task blocked by a
    later slice, every outcome of the iteration in a slice, every guarantee proved by exactly one).
15. **Points at real lines**: every `model:` reference names a file that exists and lines within it.
16. **Has a tracer bullet**: S1 ends at the good outcome of the first use case and crosses every context of its path.
17. 👤 **Approved**: the person reviewed the slices; no slice is a layer.

### Verification contract

18. **Approved**: `docs/iterations/<iteration>/verification-contract.md` has a date in `approved:`, and git shows no later change of its
    guarantees.
19. **Every guarantee has its check**: each `G<n>` is in the table of `evc.md`, and each check named there exists under `evc/` in
    the test sources. Every defect of "Must detect" is in its mutation hypotheses.
20. **The checks fail for the right reason**: in the run of item 8 they compile and start, and fail as `evc.md` says. One that
    passes already is ❌ unless `evc.md` says why.
21. 👤 **Approved**: the person reviewed the expected results and the mutation hypotheses.

### AFK setup

22. `.zenwave/routing.md` exists and is committed; each worker it names has its CLI installed (`command -v codex`,
    `command -v grok`); every difficulty used on the board has a first choice and a fallback; the `review` row has a
    worker other than the ones that will implement. Its list of files no worker may change covers the models, the use cases, the
    contract, the checks and the test data.
23. `AGENTS.md` points at `docs/project.md`, and the skills are installed where each worker reads them
    (`.claude/skills` or the plugin, `.agents/skills`, `.grok/skills`).
24. **Clean tree**: everything above is committed, in this repository and in the models' repositories.

## Report and tag

Print the checklist. If every ✅ item passed, give the commands for the person to run once they confirm the 👤 items:

```bash
# in the implementation repository: record the baseline in the board, commit, tag
sed -i 's/^baseline:.*/baseline: baseline\/<iteration>-<n>/' docs/tasks.md
git commit -S -am "chore: baseline <iteration>-<n>" && git tag -s baseline/<iteration>-<n> -m "<iteration>: approved models, contract, checks, test data and board"
git push origin baseline/<iteration>-<n>
# in each repository with models of the iteration (ZDLs and contracts, and also the one that has only a ZFL, the use
# cases or the event models), the same tag on the approved commit: for ZDLs, the one the code was generated from
git -C <models repo> tag -s baseline/<iteration>-<n> -m "<iteration>: approved models" <commit>
git -C <models repo> push origin baseline/<iteration>-<n>
```

Print one pair of commands per models repository, with its path and commit filled in. Until a tag is pushed, nobody else
can read the approved version by its address. For a repository without a remote, leave the push out and say so.

`<n>` is one more than the highest existing `baseline/<iteration>-*` tag in any of these repositories. Then the AFK loop starts with
`claude --agent orchestrator`.

If any ❌ remains, say which ones block the gate, and stop there.
