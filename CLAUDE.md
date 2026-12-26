# xl-disk

Durable files for the xlang programming language.

## Commits

- Never add `Co-Authored-By` trailers or any AI attribution to commits, pull requests, tags or release notes unless explicitly asked.
- Write short [Conventional Commits](https://www.conventionalcommits.org/) (`feat: ...`, `fix: ...`) that say what changed.
- release-please makes the releases from them; never edit `CHANGELOG.md` or `.release-please-manifest.json`, or push a version tag, by hand.

## Layout

- `src/os_*.xl` hold the system calls and nothing else: a negative number is the negated code of the system. `src/platform.xl` picks one.
- `src/file.xl` and `src/atomic.xl` hold the rules, which are the same on every system. No `#if os` around their logic.

## Development

```sh
xl test                          # inline tests and test/*.test.xl
xl test --test src/atomic.xl     # the inline tests of one file
test/run.sh <xlc> <stdlib dir>   # what CI runs
```
