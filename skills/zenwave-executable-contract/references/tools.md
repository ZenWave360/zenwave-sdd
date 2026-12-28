# Which tool for which guarantee

| The guarantee is about | Kind | Tool on Java |
|---|---|---|
| two people at the same instant | `forbidden` | JUnit and an HTTP client, against the running application and the real database |
| any order of operations | `sequence` | jqwik, through the commands of the module and the real database |
| a limit, a date, a rule with cases | `example` | JUnit, with a fixed `Clock`; mutation testing on the code that decides |
| a person's path through the screens | `journey` | Citrus YAML, in a real browser |
| who can do what | `forbidden` | JUnit and HTTP, one row for each command |

A browser check is slow and depends on the screens: use it only when the guarantee is about what the person sees.

## `journey`: Citrus

One YAML file for each guarantee, `src/test/evc/G<n>-<name>.citrus.it.yaml`, run with JBang from its folder. It needs Chrome and the
chromedriver of the same version.

```yaml
name: G2 I book it, I see it
configuration:
  beans:
    - name: db
      type: org.postgresql.ds.PGSimpleDataSource
      properties: {url: "jdbc:postgresql://localhost:5432/app", user: postgres, password: "..."}
endpoints:
  - selenium: {browser: {name: browser, type: chrome, headless: true}}
actions:
  - sql: {dataSource: db, statements: [{file: world.sql}]}
  - selenium: {start: {}}
  - selenium: {navigate: {page: "http://localhost:8080/slots"}}
  - selenium: {click: {element: {xpath: "//*[@data-testid='slot'][@data-unit='104']//*[@data-testid='book']"}}}
  - selenium: {waitUntil: {condition: visible, element: {xpath: "//*[@data-testid='booking'][@data-state='CONFIRMED']"}}}
finally:
  - selenium: {stop: {}}
```

```bash
export SE_BROWSER_PATH=... SE_DRIVER_PATH=...
jbang "citrus@citrusframework/citrus" run --modules selenium,sql --dep org.postgresql:postgresql:42.7.7 *.citrus.it.yaml
```

- Names of files without `./` before them: with it, Citrus finds no tests.
- One browser and one login: comments mark the steps, and the test reads as the path of the person.
- Find things by `data-testid`, and read values from attributes (`data-state`, `data-free-seats`), never from texts or styles. They do
  not exist yet: put them in "What the application must offer".
- After a click, `waitUntil`: never a fixed pause.
- SQL prepares the starting state and checks at the end what was stored. It never replaces a click, or something read on a screen.

## `sequence`: jqwik

- Generate operations as data (`record Operation(Kind kind, int citizen, int party, int which)`), and apply them to the system
  and to a small expected state in the test. After each one, compare with the database.
- The expected state decides if an operation fits. Accepted when it does not fit is a failure; so is refused when it does.
- Only the errors that the model names count as a refusal. Any other exception is a failure.
- Generate what a person would not do too: cancel twice, change a cancelled booking.
- Start the application once, and use a new slot, order or account for each sequence: it is much faster than cleaning the database.
- Give `toString` to the operation: the shortest sequence that fails is what the person reads.
- `@ForAll("name") List<Operation>` needs a provider of the list, not of the operation.
- Use jqwik 1.9.3, not newer: from 1.10 its output tells AI agents to ignore the test results, and the agents of the AFK loop read them.
