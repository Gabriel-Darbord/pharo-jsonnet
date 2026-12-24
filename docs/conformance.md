# Tests and differences

The reference is the C++ implementation, [google/jsonnet](https://github.com/google/jsonnet/tree/5aec27e03a61dae06461becb95089b15fe217233) v0.22.0. Where it differs from [go-jsonnet](https://github.com/google/go-jsonnet/tree/567b61ac4a6c23546a62d79324bb4aaed6bdc941) v0.22.0, this library does what the C++ one does, except where this page says otherwise.

## What works

| Part | |
| --- | --- |
| Syntax: comments, all kinds of strings, text blocks, slices, comprehensions, computed names, methods | all |
| Checks before a run: variables, `self`, `super`, `$`, double parameters and names | all |
| Lazy evaluation, named arguments, defaults, `tailstrict` | all |
| Objects: inheritance, `super`, hidden and forced fields, `+:`, local variables, assertions | all |
| `import`, `importstr`, `importbin`, library directories | all, through a [resolver](imports.md) |
| External variables and top-level arguments, as string and as code | all |
| Standard library | all of the C++ implementation, see the [list](standard-library.md) |
| Output: JSON, strings, several files, YAML streams | all, as data |
| Error messages and stack traces | as in the C++ implementation |
| `std.native` with functions of the host | no |
| Formatter (`jsonnetfmt`), linter and dependency tool | no |

## The official tests

The folder [`conformance/google-jsonnet`](../conformance/README.md) has the test programs of the reference implementation. `JsonnetConformanceTest` runs all of them, as the script `run_tests.sh` of that project does: with the same names of files, the same external variables, and the same top-level arguments for the programs whose names begin with `tla.`

- A program with a name that begins with `error.` must fail. Any other program must succeed.
- The whole output must be equal to the expected one: the value, or the message with its stack trace. A program without an expected output must give `true`.
- A missing file, an error of Pharo itself or a test that takes too long is a failure.
- The checksums of all files are compared, so nobody can make a test pass by changing its file.

Nothing is normalized, with one exception. `error.recursive_object_non_term.jsonnet` fills the stack, and its trace shows the first and the last ten lines. This library keeps the value of a field and the C++ one does not, so the ten lines at the full end of the stack are others. The message and all other lines must be equal.

## Generated programs

The official tests cannot have everything. `JsonnetProgramGenerator` writes small programs from a seed: with overlays, two paths to the same base, hidden fields, `super`, assertions, imported functions, comprehensions, text beyond ASCII, and errors in places that are used or not used.

10,000 of these programs ran here and in both other implementations. This library gave the same output as the C++ one for each of them, stack traces included. go-jsonnet gave another answer for 113 programs, and each time one of the differences below was the reason.

[`conformance/generated/sample.json`](../conformance/README.md) has the first 200 programs with both answers, and `JsonnetComparisonTest` compares them. It also puts two mistakes into the interpreter, one after the other, and checks that the comparison finds them: local variables that are evaluated too early, and a `super` that looks in the wrong layer.

To run more of them, make the programs in an image with the tests:

```
(JsonnetComparison seed: 1 numbers: (1 to: 10000)) writeProgramsIn: 'programs' asFileReference
```

Then run both implementations. The script starts one process at a time:

```
tools/run_reference.sh path/to/go-jsonnet programs answers-go
tools/run_reference.sh path/to/jsonnet programs answers-cpp
```

Then compare. An empty string means that there is no difference:

```
(JsonnetComparison seed: 1 numbers: (1 to: 10000))
	readGoAnswersIn: 'answers-go' asFileReference;
	readCppAnswersIn: 'answers-cpp' asFileReference;
	differences
```

## Differences of go-jsonnet

These programs give this value here and in C++, and another one in go-jsonnet.

go-jsonnet stops at the first element that is equal, so it answers `true`:

```jsonnet
std.member([1, error 'x'], 1)
// error: x
```

go-jsonnet evaluates the only element of an array when it sorts it, and fails:

```jsonnet
std.length(std.sort([error 'x'])) + std.length(std.set([error 'x']))
// 2
```

go-jsonnet encodes a string as UTF-8 first, and answers `w6k=`:

```jsonnet
std.base64('é')
// 6Q==
```

When a program has two errors, another one can come first. go-jsonnet says `c`, `a` and `b` for these three:

```jsonnet
({ a: error 'b' } + { a+: error 'c' }).a
// error: b
```

```jsonnet
null[error 'a']
// error: can only index objects, strings, and arrays, got null.
```

```jsonnet
(error 'a') in (error 'b')
// error: a
```

Outside of an object, `$` in an object of a comprehension is an error, and go-jsonnet gives a value:

```jsonnet
[{ a: 1, b: $.a } for x in [1]]
// error: Unknown variable: $
```

go-jsonnet also has the hashes `std.sha1`, `std.sha256`, `std.sha512` and `std.sha3`. The words of many errors, and the layout of its stack traces, are others.

## Differences of this library

**Values are kept.** A field and the assertions of an object are evaluated once in a run, as in go-jsonnet. The C++ implementation evaluates them each time. The value is the same, but `std.trace` in a field writes one line here and can write several there.

**A full stack.** The limit counts the same calls and values as in the C++ implementation, so `local f(n) = if n <= 0 then 0 else 1 + f(n - 1); f(497)` works with the default limit of 500 in both, and `f(498)` fails. But a value that is known already needs no place on the stack here: a literal, `std`, and a field that was evaluated before. A program that uses such a value at the end of the stack can work here and fail there. When both fail, the message is the same, and the trace can show another place where the stack ended.

**Limits.** This library has [limits](limits.md) that the others do not have. An external variable whose code needs itself stops here with `max stack frames exceeded.` The C++ implementation never ends.

**Some errors that the C++ implementation does not handle:**

- `std.parseJson('1e999')` is an error of the program here. The C++ implementation stops with an internal error.
- `std.parseJson` and `std.parseYaml` refuse data that is nested more than 1,000 times.
- The import of a directory is an import error, with or without a slash at the end.
- An unknown variable `$` has a location.
- `std.parseYaml` accepts half of a surrogate pair, such as `std.char(55296)`. The C++ implementation stops with an internal error.

**YAML.** `std.parseYaml` reads what configuration files use: mappings, sequences, all kinds of strings, comments and several documents. Anchors, aliases, tags and keys with `? ` are refused with an error. The C++ implementation leaves them out or reads them wrongly. In some errors the column differs by one.

**Small things:**

- When a function of a `local` has a static error in its body and another in a default value, the one that is reported can be the other one.
- The last digit of a trigonometric function can differ from that of the C library of a system. Here it is the double nearest to the exact result, on every system.
- `~` of a number that does not fit in 64 bits depends on the processor in C++. Here it uses the nearest number that fits.

## Run the tests

In an image with the group `Tests`, run the package `Jsonnet-Tests`. The tests need the whole repository, not only `src`, for the programs, the example and these pages: every example on these pages is a test. They need no network.

CI runs them on Linux in Pharo 13 and 14. Pharo 15 is in development, and its run may fail without blocking a change.
