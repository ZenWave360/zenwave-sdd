---
name: zenwave-verification-contract
disable-model-invocation: true
description: Write the verification contract of an iteration (docs/iterations/<id>/verification-contract.md) with the person - a few falsifiable guarantees in business words, each with why it matters, the technique, the evidence accepted and the defects it must detect, traced to the use cases, models and ADRs. Use in the HITL loop once the models are challenged and before generating the test data, the executable contract and the board, or to review or change an existing contract.
---

# Verification contract

What must be demonstrated before this iteration is released, decided before there is code. The agent proposes, the person
decides: a guarantee, its evidence and its expected results are theirs.

Format: [verification-contract-format.md](references/verification-contract-format.md). How to ask:
[grilling.md](references/grilling.md). An answer that belongs in the spec goes there, when the person asks for it: a use case
([format](references/use-case-format.md)), a glossary term ([format](references/glossary-format.md)) or an ADR
([format](references/adr-format.md)). Write in the language of the repository's documents.

This skill writes `docs/iterations/<id>/verification-contract.md`, and `iteration.md` if it is missing. Never tests, and never the
models or the use cases on its own.

## 1. Inputs

The paths of iterations, glossary and ADRs in this skill, and of the board, are the defaults. Where the `spec` block of
`docs/project.md` has `iterations`, `glossary` or `adrs`, what it says goes instead.

The person names the iteration ([iteration-format.md](references/iteration-format.md)). If it has no `iteration.md`, ask
which use cases are in and write it. Then read, from `docs/project.md`'s paths: its use cases, their event models, ZDL and ZFL,
the ADRs, `docs/scope.md`, `docs/questions/`, and the contracts of earlier iterations.

An open question that stops it comes first: one whose `blocks:` is `all`, links one of its use cases, or is missing. Resolve it with
`zenwave-grill-models`. One that the person narrowed to a task or to `nothing` does not stop the contract: write no guarantee that answers it, and
say so to the person.

## 2. Find the candidates

- **What would hurt**: for each use case, the failure that would make its actor stop trusting the system.
- **Rules and invariants** of the ZDL and ZFL that must hold for any input or sequence.
- **Concurrency**: two people, or a person and a timer, on the same thing.
- **Limits**: deadlines, capacities, amounts, at the exact value and at each side.
- **Access**: who may see or change what, and across which boundary.
- **Redelivery and failure**: the same event twice, a side effect that fails.
- **The whole journey** of the main use case, as its actor sees it.

Drop what an ordinary test of one outcome already shows. If more than about seven are left for a large iteration, or two
for a small one, ask which ones matter most.

## 3. Write each guarantee

- **Falsifiable**: describe the run that breaks it. "Bookings are reliable" is not a guarantee.
- **The cheapest technique that would detect the defects**: examples for limits, properties for rules, generated sequences
  for state, released-together requests for concurrency, a browser only for a journey.
- **Evidence with numbers**: how many rounds or sequences, which limits, what is compared before and after.
- **Expected results from the spec**, never from code. When the spec does not say, it is a question for the person: the
  answer goes in the spec first, and then here.
- **Must detect**: three to seven plausible defects, the ones someone in a hurry would introduce.

## 4. Challenge and approve

Show the guarantees in one table (what, technique, main defect) and ask, with your recommendation, what is missing, what
is too much and which evidence is too weak. Check that every link resolves and every rule quoted is in its source.

The person approves; when they say so in the session, write the date in `approved:`. Any later change empties it.

## Hand over

Say what the contract leaves out on purpose. Next: generate the code (ZenWave SDK projects), the test data
(`zenwave-test-scenarios`), and then `zenwave-executable-contract`.
