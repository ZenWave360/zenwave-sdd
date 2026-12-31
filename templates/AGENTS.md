## ZenWave SDD

This project is designed with ZenWave models and built with the zenwave-sdd skills, in two loops per iteration: a
group of use cases, in `docs/iterations/<id>/`.
Where the test data is, the shape of the project and its commands: [docs/project.md](docs/project.md). The `spec` block at its
top lists the use cases, event models, ZFL, ZDL and API contracts, also those of other repositories. For each file, use the
first place of `from` that has it; what comes from an address is only to read.

- The models are the spec: the ZDL models say what exists, the event models what a person sees, asks for and sees next, and
  the ZFL flows when and why, for the processes the system coordinates. Use the terms of `GLOSSARY.md`.
- New work: ask at each step who takes the next one. A person: event model. The system: a `@listener` in the ZDL, or a ZFL if it
  must wait, retry, join, undo or keep an order. An event model goes in the order of time:
  screen, command, the events that the ZDL publishes in `withEvents`, what comes back, screen. The events are a branch of the
  command, not a step of the person.
- The event models may come before the ZDLs, but every module has its ZDL before its code is generated.
- Use cases, event models, ZFL, ZDL, API contracts, the verification contract (`verification-contract.md` of the iteration), its checks
  (`evc/` in the test sources) and the approved test data change only when the person asks for that change in the
  session. In the AFK loop, never: write a question instead (`docs/questions/`, skill `zenwave-model-gap`).
- What is left out on purpose is in `docs/scope.md`: "Out" is not built, "Not now" is neither built nor designed around.
- What is in neither the models nor the scope is a gap. Write a question, with options and a recommendation; never
  decide it on your own.
- Work that no model asks for is in `docs/backlog.md`. Only the person changes it; propose items in your report.
- Generated structure is not hand-edited: when a regenerated file is wrong, the model is. Generated-once files
  (service implementations, listeners, mappers, tests) are ours to fill.
- Regeneration is a HITL step, by the person on their own or assisted by `zenwave-regenerate`; never in the AFK loop.
- `docs/tasks.md` is the board of the iteration in progress. Once its baseline is tagged, only the orchestrator changes it.
- AFK commits go to `afk/<iteration>`, unsigned, with `AI-Agent`, `AI-Model` and `AI-Orchestrator` trailers. A person
  reviews and merges them with a signed merge.
