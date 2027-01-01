# Iterations: `docs/iterations/<id>/`

An iteration is a group of use cases designed, approved, built and verified together. It is the unit of the two loops:
one iteration has one verification contract, one board, one baseline and one AFK branch. It is not a flow: a use case
may need a ZFL, an event model or only a command, and the iteration does not care which.

The size is the person's decision. A new project may put every use case it has analysed in the first one; a change to a
running system is often one use case, or some outcomes of one.

| File | What it holds | Written by |
|---|---|---|
| `iteration.md` | the goal, the use cases that are in, what is left out | `zenwave-grill-domain`, or any skill that finds it missing; the person decides |
| `verification-contract.md` | the verification contract (format: `verification-contract-format.md` of zenwave-sdd) | `zenwave-verification-contract`; the person approves |
| `evc.md` | the map of the executable verification contract: which check proves each guarantee | `zenwave-executable-contract` |
| `assurance-report.md` | the assurance report: the evidence for each guarantee, and the person's decision to release (format: `verification-contract-format.md`) | the AFK loop, when it ends; the person decides |

`<id>` is `<nn>-<name>`, in the order they are built: `01-first-version`, `02-waiting-list`. It names everything else:
the branch `afk/<id>`, the tag `baseline/<id>-<n>`, the archived board `docs/tasks/<id>-<n>.md` and the handoff folder
`.zenwave/handoff/<id>/`.

## Where it is

`docs/iterations/<id>/iteration.md` is the default. The `iterations` key of the `spec` block of `docs/project.md` says another
place, and other names for the contract, the report and the board:

```yaml
spec:
  - iterations:
      files: docs/iterations/*/iteration.md
      contract: verification-contract.md   # a file name, in the folder of each iteration
      report: assurance-report.md          # the same
      board: docs/tasks.md                 # a path from the root of the repository, or an address
```

- `<id>` is the name of the folder of the iteration, or the name of its file without `.md` when it shares the folder with others.
- **Several iterations in one folder** (`docs/releases/*.md`) have no place for a contract, a report or an `evc.md` each: do not
  write them there. Say it to the person, and propose a folder for each.
- `board` is not like the other two: it is a path from the root of this repository, also when the iterations are in another one.

## `iteration.md`

```markdown
# 02-cancel-and-refund

- **Goal:** a customer gets the money back without calling us

## Use cases

- [Cancel an order](../../use-cases/cancel-an-order.md)
- [Place an order](../../use-cases/place-an-order.md) outcomes 3, 4

## Left out

- Partial refunds: [scope](../../scope.md), "Not now".
```

- **Use cases**: one link per line, relative to this file; a models' repository beside this one is fine. The whole use
  case is in, unless the line ends with `outcomes` and the ones that are.
- **An outcome has an id**: the file name without `.md`, a dot, and its place in the `Outcomes` list, from 1:
  `cancel-an-order.2`. The board uses it. The use cases are frozen with the baseline, so the ids hold.
- **Left out**: only what a reader would expect to find in. The scope of the product is in `docs/scope.md`.
- It does not repeat the outcomes, the models or the guarantees: it points at them.
