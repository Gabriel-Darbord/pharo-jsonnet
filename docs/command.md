# The command

A Pharo image with this library has the command `jsonnet`, for scripts and CI:

```
pharo Pharo.image jsonnet --ext-str host=shop.example production.jsonnet
```

- The result goes to the standard output, and nothing else does.
- Errors with their stack trace, and the lines of `std.trace`, go to the standard error.
- The exit status is 0 for a result and 1 for an error.

`pharo Pharo.image jsonnet --help` lists all options. These are the main ones, and they have the names of the other implementations:

| Option | |
| --- | --- |
| `-e`, `--exec` | the argument is a program, not the name of a file |
| `-S`, `--string` | write a string as it is, not as JSON |
| `-y`, `--yaml-stream` | write each element of an array as a YAML document |
| `--multi` | write one JSON object that has the text of each file |
| `-V`, `--ext-str NAME=TEXT`, `--ext-code NAME=CODE` | an external variable |
| `-A`, `--tla-str NAME=TEXT`, `--tla-code NAME=CODE` | a top-level argument |
| `--root DIRECTORY` | the directory that the program can read, instead of the working directory |
| `-J`, `--jpath DIRECTORY` | another directory to search for imports |
| `-s`, `--max-stack`, `--max-steps` | [limits](limits.md) |
| `-t`, `--max-trace` | how many lines a stack trace shows |

## What is different

These decisions make a run depend only on its command line:

- **The program and its imports stay below the root.** The name of the program is relative to the root. An absolute path is refused.
- **`--multi` writes no file.** Its value is written to the standard output, so a script decides where each file goes.
- **A variable needs its value.** `--ext-str NAME` without `=` takes the value from the environment in other implementations. Here it is an error, and `JSONNET_PATH` is not read either.

## In CI

This checks that a file in the repository is what its program makes:

```
pharo Pharo.image jsonnet examples/service/local.jsonnet | diff - examples/service/local.json
```
