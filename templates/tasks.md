# <iteration id>: tasks

iteration: docs/iterations/<iteration id>/iteration.md
baseline:
branch: afk/<iteration id>

<!--
Format: board-format.md of zenwave-sdd. Vertical slices by use-case outcome, S1 is the tracer bullet.
- [ ] pending  [/] in progress  [\] in review  [x] done  [!] blocked
- T-<nn> <mechanical|bounded|advanced> <AFK|HITL> <title>
  fields, six spaces in: model, test data, tests, adr, blocked by, blocked, done
Once the baseline is tagged, only the orchestrator edits this file.
-->

## S1 <the good outcome of the first use case> (tracer bullet)
outcomes: <use-case-file>.1
path: <Screen> (screen) > <command> > <Event> > <command>[<outcome>] > ... > <Screen> (screen)
review: [ ]

- [ ] T-01 <difficulty> AFK <title>
      model: <file>:<lines>
      test data: <fixtures>
      tests: <focused tests>
