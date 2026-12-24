# Use the library

## Evaluate a program

A `JsonnetInterpreter` holds what programs need: inputs, a resolver for imports, and limits.

```smalltalk
interpreter := JsonnetInterpreter new.
interpreter evaluate: '{ port: 8000 + 80, open: [self.port] }'. "an OrderedDictionary('open'->#(8080) 'port'->8080)"
```

- `evaluate:` takes the text of a program, and `evaluateFile:` the name of a file that the [resolver](imports.md) finds.
- `run:` and `runFile:` do the same, and answer a `JsonnetResult`, which knows more than the value.

## Values

| Jsonnet | Pharo |
| --- | --- |
| object | `OrderedDictionary`, with its keys sorted by code point |
| array | `Array` |
| string | `String` |
| number | `Integer` when it has no fraction and a double is exact there, else `Float` |
| `true`, `false`, `null` | `true`, `false`, `nil` |

A hidden field (`a:: 1`) is not in the value. A function is no value: a result with a visible function fails.

## Results

A result is lazy. `run:` evaluates the program until it is known to be an object, an array or another value. The fields are evaluated when you ask for one of these:

```smalltalk
result := JsonnetInterpreter new run: '{ b: 1, a: "x" }'.
result value. "an OrderedDictionary('a'->'x' 'b'->1)"
result json. "'{
   ""a"": ""x"",
   ""b"": 1
}'"
```

The JSON has the format of the reference implementation: sorted fields and three spaces. The same program and the same inputs always give the same text.

A program can also describe text, several files, or a stream of documents. The result gives them as data, and writes nothing:

```smalltalk
interpreter := JsonnetInterpreter new.
(interpreter run: '"key = %d" % 3') string. "'key = 3'"
(interpreter run: '{ "a.json": [1], "b.json": [2] }') files size. "2"
(interpreter run: '{ "a.conf": "x = 1" }') stringFiles. "an OrderedDictionary('a.conf'->'x = 1')"
(interpreter run: '[1, 2]') documents. "#('1' '2')"
```

- `files` answers the JSON of each field, by the name of the field, and `documents` the JSON of each element.
- `string`, `stringFiles` and `stringDocuments` need strings, and answer them as they are.
- The name of a file comes from the program. Check it before you write to a path that is made from it.

A result also has `steps`, `importCount` and `importedBytes`, which say what the run needed, and `traceLines`, the lines that `std.trace` wrote. `traceDo:` of the interpreter takes a block that gets each of these lines at once.

## Inputs

There are two kinds of inputs, and each can be a string or code:

```smalltalk
interpreter := JsonnetInterpreter new
	externalVariable: 'stage' string: 'production';
	externalVariable: 'size' code: '1 + 2';
	topLevelArgument: 'name' string: 'shop';
	yourself.
(interpreter evaluate: 'function(name, port=80) [name, port, std.extVar("stage"), std.extVar("size")]'). "#('shop' 80 'production' 3)"
```

- An **external variable** is read by `std.extVar`, in any file.
- A **top-level argument** goes to a parameter of the program, when the program is a function.
- `string:` gives the text itself. `code:` gives the value of an expression. Do not put text from a user into code: use `string:`.

A program cannot see the variables of the operating system. Give it those that it needs.

## Run a program again

`JsonnetProgram` is a program that was read and checked. Any number of runs can share it:

```smalltalk
program := JsonnetProgram fromSource: '"hello " + std.extVar("name")' named: 'hello.jsonnet'.
interpreter := JsonnetInterpreter new.
interpreter externalVariable: 'name' string: 'Ada'.
first := interpreter runProgram: program.
interpreter externalVariable: 'name' string: 'Bob'.
second := interpreter runProgram: program.
{ first value. second value }. "#('hello Ada' 'hello Bob')"
```

A run keeps nothing for the next one: not a value, not an input, and not an imported file. A result keeps the inputs that it was started with.

## Errors

All errors are a `JsonnetError`:

- `JsonnetStaticError`: the program is wrong before it runs. It does not parse, or a variable does not exist. `location` says where.
- `JsonnetRuntimeError`: the program stopped. This includes `error`, a failed assertion and a failed import. `trace` has the lines of the stack.
- `JsonnetLimitExceeded`, a runtime error: the run needed more than its [limits](limits.md) allow.

`messageText` is the reason alone. `report` is the text that a command line shows:

```smalltalk
[ JsonnetInterpreter new evaluate: 'local half(x) = 1 / x; { a: half(0) }' ]
	on: JsonnetError
	do: [ :error | error report ]. "'RUNTIME ERROR: division by zero.
	<source>:1:17-22	function <half>
	<source>:1:29-36	object <anonymous>
	During manifestation	
'"
```

`run:named:` and `JsonnetProgram fromSource:named:` give the program another name than `<source>`. A lazy result can fail when you ask for its value, so protect that call too.
