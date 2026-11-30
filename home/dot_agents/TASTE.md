# Taste

Preferences for choices `AGENTS.md` leaves open. The installer creates this
file once and never overwrites it, so edit it freely.

## Interfaces (CLIs, prompts, errors, docs)

- Use familiar words, and make the common safe action the obvious one.
- Show essential choices first and advanced options on request.
- Make errors say what failed, then the next safe action.

## Code

- Run the formatter and linter. Indent with tabs when no `.editorconfig`,
  formatter, or existing style decides.
- TypeScript: prefer typed interfaces and types over untyped objects.
- Keep nesting to three levels or fewer.
- Work empirically: run or measure before concluding.

## Tests

- Follow the repository's layout. Otherwise use a `test/` or `tests/` folder
  that mirrors the source (Go keeps `*_test.go` beside the code).
- Add tests for changed behaviour and fixed bugs, each protecting a distinct
  risk. Skip them for trivial or untestable changes.
- Use a table or `it.each` only when rows share one body. Write separate tests
  when the setup or assertion differs.
