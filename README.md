# xl-disk

Files that survive a crash, for [xlang](https://github.com/hasirciogluhq/xlang): reads and writes at a position, `fsync`, locks, and
whole files that are replaced or created in one step.

## Install

```bash
xl pkg add github.com/hasirciogluhq/xl-disk
xl pkg install
```

## Usage

```xlang
from "github.com/hasirciogluhq/xl-disk" import openWrite, replaceFile

local journal = openWrite(&String("journal.log"))?
journal.lock()?                                     // one writer
local at = journal.append(&String("first\n"))?      // where the record stands
journal.syncData()?                                 // now it is on the disk

replaceFile(&String("state.json"), &state)?         // the old content or the new, never a mix
```

[examples/journal.xl](examples/journal.xl) is a whole program. Every function gives a `Result` with a `DiskError`; `describe(&e)` is
its text.

| Function | |
|---|---|
| `openRead(&path)` | opens an existing file for reading |
| `openWrite(&path)` | opens a file for reading and writing; makes it when it is missing |
| `createNew(&path)` | makes a file, or fails with `Exists` |
| `replaceFile(&path, &data)` | gives a file new content in one step |
| `createFile(&path, &data)` | makes a whole file in one step, or fails with `Exists`; one of several callers wins |
| `readFile(&path)` | the whole content |
| `syncDir(&path)` | makes new, renamed and removed names in a directory durable |
| `isTemp(&name)`, `removeTemps(&dir)` | find and remove the temporary files that a crash left |

| Method of `File` | |
|---|---|
| `readAt(offset, n, &out)` | appends up to `n` bytes to `out`; fewer only at the end of the file |
| `readExactAt(offset, n, &out)` | the same, but fails with `ShortRead` when there are fewer |
| `writeAt(offset, &data)` | writes all of `data` |
| `append(&data)` | writes behind the end and gives the offset; a failed append is cut off again |
| `sync()`, `syncData()` | return when the content is on the disk; `syncData` leaves out times and the like |
| `truncate(size)`, `size()` | |
| `lock()` | takes the exclusive lock, or fails with `Locked` at once |
| `close()`, `isOpen()` | the file also closes when its value is dropped |

- **After a failed sync** the file refuses every write and sync with `Broken`. The system reports a lost page only once, so a later
  sync that succeeds would hide the loss. Open the file again and check what it holds.
- **A new file** made with `openWrite` or `createNew` needs `syncDir` of its directory before its name is durable. `replaceFile` and
  `createFile` do that themselves.
- **A journal** can end in half a record after a loss of power. The reader finds the last whole record and calls `truncate` there.
- **Locks** bind only those who call `lock` too. They end with the process.
- **Threads** may read one `File` at the same time. Writing belongs to one thread.

## Systems

| | |
|---|---|
| Linux x86-64, arm64 | system calls |
| macOS x86-64, arm64 | system calls; `sync` uses `F_FULLFSYNC`, because `fsync` there does not reach the disk. Compiled, not run |
| Windows x86-64 | kernel32; renames use `MOVEFILE_WRITE_THROUGH`, and `syncDir` has nothing to do |

## Development

```bash
xl test                          # inline tests, then test/*.test.xl
test/run.sh <xlc> <stdlib dir>   # what CI runs, with the example
```

`test/crash.test.xl` kills a writing process 30 times and checks that every record it had reported as synced is there. It ends the
process, not the machine, so it cannot show what a disk keeps after a loss of power.

Releases are made by [release-please](https://github.com/googleapis/release-please) from
[Conventional Commits](https://www.conventionalcommits.org/) on `main`.

## License

Apache 2.0
