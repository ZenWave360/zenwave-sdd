# The verification contract, the executable one, and the assurance report

Three documents and the tests, in `docs/iterations/<id>/` ([iteration-format.md](iteration-format.md)):

- `verification-contract.md`, the **verification contract** (VC): what must be demonstrated before release, in natural language. The
  person approves it.
- the **executable verification contract** (EVC): the checks that demonstrate it. An agent writes them from the spec and
  the approved contract, without seeing the implementation, before the board. `evc.md` says which check proves what;
- `assurance-report.md`, the **assurance report**: the evidence for each guarantee, at the end of the AFK loop. The person
  decides the release with it.

The first two are frozen in the baseline, and read-only for the agents that implement.

## `verification-contract.md`

```markdown
# 02-cancel-and-refund: verification contract

approved:

## G6 A customer never gets back more than they paid

**Guarantee.** After any sequence of cancellations and refunds, the total refunded of an order is never more than what was
captured.

- **Why it matters:** it is money, and a double refund is found weeks later.
- **Technique:** integration with property-based testing, through the commands and a real database.
- **Accepted evidence:** at least 500 generated sequences of 1 to 30 operations, repeated messages included. After each one,
  refunded <= captured. A failure reports its seed and the shortest sequence that fails.
- **Must detect:** the same cancellation refunded twice; a refund of a payment that was never captured.
- **Source:** [Cancel an order](../../use-cases/cancel-an-order.md),
  [refundPayment](../../models/payments-domain-model.zdl#PaymentService.refundPayment).
```

| Part | Meaning |
|---|---|
| `approved:` | the date the person approved it; empty until then. Any later change empties it |
| `## G<n> <title>` | one guarantee. Numbers are unique in the project and never reused: the next iteration goes on from the last |
| Guarantee | falsifiable, in business words: one can describe the run that breaks it |
| Technique | how it is demonstrated, and at which boundary (browser, HTTP, module commands) |
| Accepted evidence | what a run must show, with numbers and limits. The expected results are here, decided by the person |
| Must detect | the mutation hypotheses: plausible defects that the checks must catch |
| Source | links to the use cases, model elements and ADRs it comes from |

The guarantees of earlier iterations still hold: their checks stay in the suite. When one changes, the new contract has a
guarantee that says `Replaces G<n>`.

Few guarantees, for what would really hurt. Each outcome of a use case already has a slice on the board, with its test:
a guarantee is for what those tests do not show, such as concurrency, any sequence, access, or a whole journey.

## `evc.md`

```markdown
# 02-cancel-and-refund: executable verification contract

## Checks

| Guarantee | Check | Kind | Starts from | Fails today because |
|---|---|---|---|---|
| G6 | `RefundLimitEvcTest` | property | built through the commands | refundPayment is not implemented |

## What the application must offer

- A `Clock` that the tests can fix.

## Mutation hypotheses

| Guarantee | Defect | Check that must fail |
|---|---|---|
| G6 | the same cancellation is refunded twice | `RefundLimitEvcTest.repeatedCancellation` |
```

- **Kind**: `example` (given, when, then), `property`, `sequence` (generated operations, the invariant after each one),
  `journey` (a person's path through the screens) or `forbidden` (must never happen).
- **Starts from**: a chain of the test data (`C-03`), or the operations that build the state.
- **What the application must offer**: what the checks need and no model says: a clock, a way to sign in as a test user,
  the names of the buttons a browser test clicks. The board gives each one a task.
- **Mutation hypotheses**: one row per item of "Must detect". They are run in the AFK loop, when there is code to mutate.
- The checks live in folders of their own, so that a pattern protects them: `src/test/java/<package>/evc/`, and `src/test/evc/`
  for the ones that are not Java and the starting state they share.

## `assurance-report.md`

```markdown
# 02-cancel-and-refund: assurance report

- **Verified:** commit `3f2a91c`, against `baseline/02-cancel-and-refund-1`, on 2026-03-14
- **Contract and checks:** unchanged since the baseline
- **Result:** 1 of 2 guarantees demonstrated

| Guarantee | Result | Evidence |
|---|---|---|
| G6 A customer never gets back more than they paid | demonstrated | `RefundLimitEvcTest`: 500 sequences, seed 4711. Defects caught: 2 of 2 |
| G7 A refund arrives within a day | not demonstrated | the payment provider has no test environment |

## Limits

- G6 was run with one instance of the application, not with two.

## Open

- [Q-12](../../questions/Q-12.md): who pays the fee of a refund.

## Decision

released:
```

- **Verified**: the exact commit that was run. A later commit makes the report old: run the checks and write it again.
- **Result** of a guarantee: `demonstrated` (all the accepted evidence was seen, and every defect of its mutation
  hypotheses made a check fail), `failed`, or `not demonstrated` (not run, or only a part; say which).
- **Evidence**: the check, the numbers the contract asks for, and the defects caught. Never "all tests pass".
- **Limits**: what a reader could think was checked and was not.
- **Decision**: only the person fills it in: a date, or `no` and why.
- One page. The raw output of the runs is not committed: with the commit and the seed, anyone can run it again.
