# Changelog

## Unreleased

### Added

- **The Jsonnet language**, version 0.22.0. A `JsonnetInterpreter` evaluates a program into dictionaries, arrays, strings and numbers. All programs of the official test suite pass, with the same messages and stack traces.
- **The standard library**: the definitions of the reference implementation, and its native functions in Pharo.
- **Imports through a resolver**: files in memory, or files below a directory. A program can import nothing until it has one.
- **Inputs**: external variables and top-level arguments, as strings or as code.
- **Results as data**: values, JSON, strings, several files and YAML streams. Nothing is written to a file.
- **Limits** for the stack, the steps, the memory, the imported bytes and the output of a run.
- **The command `jsonnet`** of a Pharo image, for scripts and CI.
- **Tabs for the inspector**, which show where a field was written and what it overrides, without evaluating the others.
