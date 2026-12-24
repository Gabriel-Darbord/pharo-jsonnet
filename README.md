# Jsonnet for Pharo

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-jsonnet/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-jsonnet/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

[Jsonnet](https://jsonnet.org) is a small language for configuration. A program describes one object with its defaults, and each variant says only what is different. The result is JSON.

With this library, a Pharo program evaluates Jsonnet and gets ordinary values back: dictionaries, arrays, strings and numbers. It implements the whole language of Jsonnet v0.22.0, with its standard library. It is written in Pharo only: it starts no other process and needs no other project.

It passes the [official tests](docs/conformance.md), and gives the same stack traces as the reference implementation, with [few exceptions](docs/conformance.md#differences-of-this-library).

## Example

A service has defaults and an assertion. The production variant changes two fields, and `url` follows, because `self` is the finished variant:

```smalltalk
files := JsonnetMemoryResolver files: {
	'service.libsonnet' -> '{
		assert self.replicas > 0 : "A service needs a replica.",
		host: "localhost",
		replicas: 1,
		url: "http://%s:8080/" % self.host,
	}'.
	'production.jsonnet' -> '(import "service.libsonnet") { host: std.extVar("host"), replicas+: 3 }' }.

interpreter := JsonnetInterpreter new
	resolver: files;
	externalVariable: 'host' string: 'shop.example';
	yourself.

local := interpreter evaluateFile: 'service.libsonnet'.
production := interpreter evaluateFile: 'production.jsonnet'.

local at: 'url'. "'http://localhost:8080/'"
production at: 'url'. "'http://shop.example:8080/'"
production at: 'replicas'. "4"
```

A wrong variant stops with an error of the program:

```smalltalk
[ interpreter evaluate: '(import "service.libsonnet") { replicas: 0 }' ]
	on: JsonnetError
	do: [ :error | error messageText ]. "'A service needs a replica.'"
```

[`examples/service`](examples/service) is a larger project with several files, and with the output of both variants.

## Load it

In Pharo 13 or later:

```smalltalk
Metacello new
	baseline: 'Jsonnet';
	repository: 'github://Gabriel-Darbord/pharo-jsonnet:main/src';
	load
```

This loads the library, the command `jsonnet` and the tabs of the inspector. `load: 'Core'` loads the library alone. `load: 'Tests'` adds the tests.

## What it does not cover

- **Writing files.** A program can describe many files. You get their names and their contents, and your program decides where they go.
- **Imports by default.** A program can import nothing until you say [what it may read](docs/imports.md).
- **Isolation.** A run has [limits](docs/limits.md) for its steps, its memory and its output. They stop mistakes. They are not a sandbox for programs of people that you do not trust.
- **The formatter and the linter** of Jsonnet, and functions of your own for `std.native`.
- **The hashes `std.sha1`, `std.sha256`, `std.sha512` and `std.sha3`.** They fail, as in the C++ implementation. `std.md5` works.

## Documentation

- [Use the library](docs/usage.md): programs, inputs, results and errors.
- [Imports](docs/imports.md): which files a program can read.
- [The command](docs/command.md) `jsonnet` for scripts and CI.
- [The inspector](docs/inspector.md): where the value of a field comes from.
- [The standard library](docs/standard-library.md), function by function.
- [Limits and speed](docs/limits.md), with measurements beside go-jsonnet.
- [Tests and differences](docs/conformance.md): what is the same as in the other implementations, and what is not.
- [When to use it](docs/when-to-use.md), and when something else is better.
- [Changelog](CHANGELOG.md)

## License

[MIT](LICENSE). The definitions of the standard library in `JsonnetStandardLibrary` and the folder [`conformance/google-jsonnet`](conformance/README.md) come from [google/jsonnet](https://github.com/google/jsonnet), under the [Apache License 2.0](conformance/google-jsonnet/LICENSE).
