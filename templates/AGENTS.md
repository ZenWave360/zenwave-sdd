## ZenWave SDD

This project is designed with ZenWave models and built with the zenwave-sdd skills, in two loops per business flow.
Where the models and the test data are, the shape of the project and its commands: [docs/zenwave-sdd-overlay.md](docs/zenwave-sdd-overlay.md).

- The models are the spec: the ZFL flows say when and why, the ZDL models say what. Use the terms of `GLOSSARY.md`.
- ZFL, ZDL, API contracts and the approved test data change only when the person asks for that change in the
  session. In the AFK loop, never: write a question instead (`docs/questions/`, skill `zenwave-model-gap`).
- What is left out on purpose is in `docs/scope.md`: "Out" is not built, "Not now" is neither built nor designed around.
- What is in neither the models nor the scope is a gap. Write a question, with options and a recommendation; never
  decide it on your own.
- Work that no model asks for is in `docs/backlog.md`. Only the person changes it; propose items in your report.
- Generated structure is not hand-edited: when a regenerated file is wrong, the model is. Generated-once files
  (service implementations, listeners, mappers, tests) are ours to fill.
- Regeneration is a HITL step, by the person on their own or assisted by `zenwave-regenerate`; never in the AFK loop.
- `docs/tasks.md` is the board of the flow in progress. Once its baseline is tagged, only the orchestrator changes it.
- AFK commits go to `afk/<flow>`, unsigned, with `AI-Agent`, `AI-Model` and `AI-Orchestrator` trailers. A person
  reviews and merges them with a signed merge.
