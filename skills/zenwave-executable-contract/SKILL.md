---
name: zenwave-executable-contract
disable-model-invocation: true
description: Turn the approved verification contract of an iteration into its executable verification contract - acceptance examples, properties, generated sequences and forbidden scenarios for every guarantee, written from the spec and never from the implementation, failing for the right reason - with the map docs/iterations/<id>/evc.md. Use in the HITL loop after the contract is approved and the test data exists, and before the task board; the AFK loop runs these checks and never changes them.
---

# Executable verification contract

You are the verifier. You write the checks that decide whether the implementation is right, before it exists, from what the
person approved. Whoever implements runs them and cannot change them.

Format of `evc.md`, and where the checks live:
[verification-contract-format.md](references/verification-contract-format.md).

## Rules

- **Never look at the implementation.** You may read the spec (use cases, event models, ZDL, ZFL, API contracts, ADRs), the
  approved contract, the test data, and the generated structure (types, routes, signatures). In a project that already has
  code, do not open service implementations, listeners, mappers or their tests; use a session that did not write them.
- **The expected result comes from the contract or the spec.** Never run the system to find out what to assert.
- **An ambiguity goes back to the spec.** Ask the person; the answer changes the model, the use case or the contract
  before the check. If they cannot decide now, write a question ([question-format.md](references/question-format.md)).
- Write only under the `evc/` folders of the tests (`src/test/evc/`, `src/test/java/<package>/evc/`), `evc.md`, and the test dependencies the checks need. No product
  code, no models, no contract, no test data: a missing fixture goes to `zenwave-test-scenarios`.

## 1. Inputs

The person names the iteration ([iteration-format.md](references/iteration-format.md)). Needed: `verification-contract.md` with a date in `approved:` (without it, stop), the spec it links to,
the test data, and the commands of `docs/project.md`.

The project must compile and start, even with nothing implemented: generated structure, or an empty application. If there is
no project yet, say so and stop: the person creates or generates it first.

## 2. Plan the checks

For each guarantee, a row of the table of `evc.md`: the check, its kind, what it starts from. **Few checks**: one for each
guarantee, if it can show all the "Accepted evidence" and fail for every item of "Must detect"; one more only for what it cannot.
The person has to be able to read them all. Show the plan before writing.

The tool goes with the kind of guarantee, not with the project: [tools.md](references/tools.md).

- **Boundary**: the outermost one the technique allows: browser, HTTP, then the commands of the module. Depend on contracts
  (routes, generated interfaces, roles and names on a screen), never on an internal class.
- **Given**: prefer building the state through the system's own operations. Use a chain of the test data when that is
  slow, or for a state that needs time to pass.
- **Isolation**: one starting state for all the checks, small (`src/test/evc/world.sql`), with ids and dates of its own per run. No
  check depends on the order of the others. A date far in the future often saves a fixed `Clock`; only a guarantee about time needs one.
- **Generated runs** report their seed and the shortest failing case.

What the checks need from the application, and no model says, goes in "What the application must offer".

## 3. Write them, and see them fail

Name each class after what it proves, with the id of the guarantee in its display name (`G1 ...`). Compile, then run each one:

- it must fail **because the behavior is missing**, not because of a broken fixture, a wrong route or a typo. Write the
  reason in `evc.md`. Read the cause, not only the red: a check with an error of its own also fails;
- one that passes with nothing implemented asserts nothing, or the behavior already exists. Find out which, and say so.

A check stops at its first failure, so the steps after it have not run yet. Say so in `evc.md`: the first time it passes, it is
read again.

Then read each one against its guarantee, as if you wanted to cheat: which wrong implementation would still pass? Close
that, or list it for the person.

## 4. Hand over

Record in `docs/project.md` the row that points at the checks, with the command that runs them. Tell the person: the guarantees
and their checks, what the application must offer, the wrong implementations that would still pass, and the ambiguities closed in the spec. They
approve the expected results and the mutation hypotheses, not every line of test code.

Next: the board (`zenwave-tasks-from-code-and-models` or `zenwave-tasks-from-models`), whose slices say which guarantee
they prove. A later change of the contract or the checks is HITL work, with this skill, and a new baseline.
