# Imports

A program reads other files with `import`, `importstr` and `importbin`. A new interpreter refuses all of them:

```smalltalk
[ JsonnetInterpreter new evaluate: 'import "a.libsonnet"' ]
	on: JsonnetError
	do: [ :error | error messageText ]. "'couldn''t open import ""a.libsonnet"": imports are not enabled.'"
```

To allow imports, give it a resolver. The resolver is the only way to a file.

## Files on disk

```
interpreter := JsonnetInterpreter new.
interpreter resolver: (JsonnetDirectoryResolver on: 'config' asFileReference).
interpreter evaluateFile: 'production.jsonnet'.
```

`JsonnetDirectoryResolver` reads files below its directory, and no others. A path that leaves the directory is refused, and the file is not opened:

- by `..`, as in `import "../secret"`;
- by an absolute path;
- by a symbolic link, to a file or to a directory, whose target is outside.

A link whose target is inside works. A directory, a pipe or a device is refused too.

The check comes before the file is opened. If another program can change the directory at the same time, it could put a link there between the two. The resolver does not protect against that.

More directories can be searched, like with the option `--jpath` of other implementations:

```
resolver := JsonnetDirectoryResolver on: 'config' asFileReference.
resolver addLibrary: 'vendor/libraries' asFileReference named: 'vendor'.
```

The name is the beginning of the paths of these files in stack traces.

## Files in memory

```smalltalk
resolver := JsonnetMemoryResolver files: {
	'main.jsonnet' -> 'import "lib/a.libsonnet"'.
	'lib/a.libsonnet' -> '{ a: importstr "a.txt" }'.
	'lib/a.txt' -> 'hello' }.
(JsonnetInterpreter new resolver: resolver; evaluateFile: 'main.jsonnet'). "an OrderedDictionary('a'->'hello')"
```

This is useful for tests, and for programs that come from a database. A subclass of `JsonnetResolver` can find files elsewhere: its comment says what to implement.

## How a path is found

1. A path is relative to the file that has the import, not to the working directory.
2. If there is no such file, the library directories are searched. The one that was added last comes first.
3. If there is none, the program stops with an error that has the path. This happens only when the import is needed: an import that no evaluated code uses is not read.

## What is read once

A file has a **name** and an **identity**. The name is the path that stack traces show. The identity says which file it is: the real path on disk, without links.

In one run, a file with one identity is read once, whatever names it has. It is evaluated once for each name, because `std.thisFile` and the stack traces show the name:

- Two imports that find the same name give the same object, with the fields that were evaluated already.
- `lib.libsonnet`, `./lib.libsonnet` and a link to this file are three names. An import of each of them gives an object of its own, and a `std.trace` in the file writes three lines.

The next run reads all its files again, so a change of a file or of an input is always seen.

A file can import itself, or two files each other, as long as no value needs itself:

```smalltalk
resolver := JsonnetMemoryResolver files: {
	'a.jsonnet' -> '{ one: 1, two: (import "b.jsonnet").two }'.
	'b.jsonnet' -> '{ two: 1 + (import "a.jsonnet").one }' }.
(JsonnetInterpreter new resolver: resolver; evaluateFile: 'a.jsonnet'). "an OrderedDictionary('one'->1 'two'->2)"
```

If a value does need itself, the run stops with `max stack frames exceeded.`

`importstr` reads UTF-8, and puts the character U+FFFD where the bytes are wrong. `importbin` gives the bytes as an array of numbers.

[Limits](limits.md) bound the bytes that a run imports. The size of a file is checked before the file is opened.
