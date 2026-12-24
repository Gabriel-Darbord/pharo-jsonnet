# Limits and speed

## Limits

A run stops with a `JsonnetLimitExceeded` when it needs more than its `JsonnetLimits` allow:

| Limit | What it counts |
| --- | --- |
| `stack` | how deep calls and values inside one another can be |
| `steps` | calls, evaluated fields and variables, and turns of comprehensions |
| `elements` | elements of arrays, fields and layers of objects that are made |
| `characters` | characters of strings that are made on the way |
| `importedBytes` | bytes of all files that a run reads |
| `output` | characters of the result |

The defaults allow large configurations. To change one:

```smalltalk
interpreter := JsonnetInterpreter new.
interpreter limits: (JsonnetLimits new steps: 1000; yourself).
[ interpreter evaluate: 'std.foldl(function(a, b) a + b, std.range(1, 100000), 0)' ]
	on: JsonnetLimitExceeded
	do: [ :error | error messageText ]. "'max evaluation steps exceeded.'"
```

A limit is checked before the memory is taken, so `std.repeat("x", 1e12)` stops at once.

These limits stop a program that has a mistake. They do not isolate programs of people that you do not trust: a run shares the memory and the process of the image, and the steps bound its time only roughly.

## Work is shared

A variable, a parameter, an element of an array and a field of an object are evaluated when they are first needed, and never again in the same run. In this program each variable is used twice. Without sharing, 60 such lines would take 2 to the power of 60 additions:

```jsonnet
local a = 1;
local b = a + a;
local c = b + b;
local d = c + c;
d
// 8
```

`steps` shows it. One more reference to a value adds a step, and not the work for the value:

```smalltalk
stepsFor := [ :text | (JsonnetInterpreter new run: 'local slow = std.foldl(function(a, b) a + b, std.range(1, 1000), 0); ' , text) steps ].
(stepsFor value: 'slow') > 1000. "true"
(stepsFor value: 'slow + slow') - (stepsFor value: 'slow') < 5. "true"
```

go-jsonnet keeps fields too. The C++ implementation computes a field each time that it is asked for.

## Measurements

These programs are in [`tools/measure/programs`](../tools/measure/programs). Each is evaluated inside the process, from the start of a run to its JSON, with files read from disk. The time is the fastest of ten runs. The first number is this library in Pharo 14, the second is go-jsonnet v0.22.0, on the same arm64 laptop in December 2026.

| Program | Time | Files read | Memory allocated |
| --- | --- | --- | --- |
| `doubled`: 60 variables, each the sum of the one before with itself | 1 ms, 0.2 ms | 1, 1 | 1.3 MB, 0.5 MB |
| `overlays`: 100 overlays on one object, with nested ones | 1 ms, 0.5 ms | 1, 1 | 1.8 MB, 0.6 MB |
| `shared`: an expression of 20,000 calls, used 20,000 times | 92 ms, 16 ms | 1, 1 | 157 MB, 20 MB |
| `services`: 1,000 services from two imported files | 581 ms, 575 ms | 3, 3 | 925 MB, 589 MB |
| `library`: 2,000 strings sorted, joined, formatted and written as YAML | 1,382 ms, 346 ms | 1, 1 | 2,299 MB, 393 MB |

The largest memory of a whole process is another matter. An image without a program takes 121 MB:

| Program | Pharo | go-jsonnet |
| --- | --- | --- |
| `{}` | 121 MB | 9 MB |
| `doubled` | 121 MB | 10 MB |
| `overlays` | 121 MB | 11 MB |
| `shared` | 125 MB | 22 MB |
| `services` | 129 MB | 33 MB |
| `library` | 159 MB | 26 MB |

Both give the same output for each program. To measure again, evaluate `JsonnetMeasurement new report` in an image with the tests, and with Go installed:

```
cd tools/measure
go run . programs/*.jsonnet
```
