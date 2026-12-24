"
I check one example for every member of the standard library. The answers come from the C++ interpreter, version 0.22.0.

`testEveryMemberHasAnExample` fails when a member has none.
"
Class {
	#name : 'JsonnetStandardLibraryTest',
	#superclass : 'JsonnetTestCase',
	#category : 'Jsonnet-Tests-Evaluation',
	#package : 'Jsonnet-Tests',
	#tag : 'Evaluation'
}

{ #category : 'examples' }
JsonnetStandardLibraryTest >> arrayExamples [

	^ #(
		('std.makeArray(4, function(i) i * i)' '[0, 1, 4, 9]')
		('std.range(2, 5)' '[2, 3, 4, 5]')
		('std.filter(function(x) x > 1, [1, 2, 3])' '[2, 3]')
		('std.map(function(x) x + 1, [1, 2])' '[2, 3]')
		('std.mapWithIndex(function(i, x) i * x, [5, 6, 7])' '[0, 6, 14]')
		('std.filterMap(function(x) x > 1, function(x) x * 10, [1, 2, 3])' '[20, 30]')
		('std.flatMap(function(x) [x, x], [1, 2])' '[1, 1, 2, 2]')
		('std.foldl(function(a, x) a + x, ["a", "b", "c"], "-")' '-abc')
		('std.foldr(function(x, a) a + x, ["a", "b", "c"], "-")' '-cba')
		('[std.join(",", ["a", null, "b"]), std.join([0], [[1], [2, 3]])]' '["a,b", [1, 0, 2, 3]]')
		('std.deepJoin(["a", ["b", ["c"]]])' 'abc')
		('std.lines(["a", "b"])' 'a\nb\n')
		('std.flattenArrays([[1], [2, [3]]])' '[1, 2, [3]]')
		('std.flattenDeepArray([1, [2, [3]]])' '[1, 2, 3]')
		('std.reverse([1, 2, 3])' '[3, 2, 1]')
		('std.slice([0, 1, 2, 3, 4, 5], 1, 5, 2)' '[1, 3]')
		('std.member([1, 2], 2)' 'true')
		('std.contains([1, 2], 3)' 'false')
		('std.count([1, 2, 1], 1)' '2')
		('std.find(1, [1, 2, 1])' '[0, 2]')
		('[std.all([true, true]), std.all([true, false])]' '[true, false]')
		('[std.any([false, true]), std.any([])]' '[true, false]')
		('std.sum([1, 2, 3])' '6')
		('std.avg([1, 2, 6])' '3')
		('std.maxArray([1, 3, 2])' '3')
		('std.minArray([2, 1, 3])' '1')
		('std.remove([1, 2, 1], 1)' '[2, 1]')
		('std.removeAt([1, 2, 3], 1)' '[1, 3]')
		('std.sort([3, 1, 2])' '[1, 2, 3]')
		('std.sort(["bb", "a"], std.length)' '["a", "bb"]')
		('std.uniq([1, 1, 2, 1])' '[1, 2, 1]')
	)
]

{ #category : 'examples' }
JsonnetStandardLibraryTest >> encodingExamples [

	^ #(
		('std.base64("jsonnet")' 'anNvbm5ldA==')
		('std.base64([1, 2, 255])' 'AQL/')
		('std.base64Decode("anNvbm5ldA==")' 'jsonnet')
		('std.base64DecodeBytes("AQL/")' '[1, 2, 255]')
		('std.encodeUTF8("\u20ac")' '[226, 130, 172]')
		('std.decodeUTF8([226, 130, 172]) == "\u20ac"' 'true')
		('std.md5("jsonnet")' '45932699bb1ffdd8a6cdcacc9d685bf3')
	)
]

{ #category : 'examples' }
JsonnetStandardLibraryTest >> errorExamples [

	^ #(
		('std.length(1)' 'length operates on strings, objects, and arrays, got number')
		('std.length()' 'function parameter x not bound in call.')
		('std.length(1, 2)' 'too many args, function has 1 parameter(s)')
		('std.length(y=1)' 'function has no parameter y')
		('std.makeArray("a", function(i) i)' 'Builtin function makeArray expected (number, function) but got (string, function)')
		('std.makeArray(-1, function(i) i)' 'makeArray requires size >= 0, got -1')
		('std.makeArray(2, 3)' 'Builtin function makeArray expected (number, function) but got (number, number)')
		('std.char(-1)' 'codepoints must be >= 0, got -1')
		('std.char(1114112)' 'invalid unicode codepoint, got 1114112')
		('std.codepoint("ab")' 'codepoint takes a string of length 1, got length 2')
		('std.floor("1")' 'Builtin function floor expected (number) but got (string)')
		('std.pow(2, "a")' 'Builtin function pow expected (number, number) but got (number, string)')
		('std.sqrt(-1)' 'not a number')
		('std.log(0)' 'overflow')
		('std.log(-1)' 'not a number')
		('std.acos(2)' 'not a number')
		('std.pow(10, 400)' 'overflow')
		('std.exp(1000)' 'overflow')
		('std.modulo(1, 0)' 'division by zero.')
		('1 % 0' 'division by zero.')
		('std.substr("abc", -1, 1)' 'substr second parameter should be greater than zero, got -1')
		('std.substr("abc", 1, -1)' 'substr third parameter should be greater than zero, got -1')
		('std.substr("abc", "a", 1)' 'Builtin function substr expected (string, number, number) but got (string, string, number)')
		('std.join(1, [])' 'join first parameter should be string or array, got number')
		('std.join(",", "a")' 'join second parameter should be array, got string')
		('std.join(",", [1])' 'expected string but arr[0] was number')
		('std.join([], ["a"])' 'expected array but arr[0] was string')
		('std.filter(1, [1])' 'Builtin function filter expected (function, array) but got (number, array)')
		('std.filter(function(x) 1, [1])' 'filter function must return boolean, got: number')
		('std.filter(function(x) true, "a")' 'Builtin function filter expected (function, array) but got (function, string)')
		('std.range(1, "a")' 'Builtin function range expected (number, number) but got (number, string)')
		('std.parseInt("abc")' 'abc is not a base 10 integer')
		('std.parseInt("")' 'Not an integer: ""')
		('std.parseHex("xyz")' 'xyz is not a base 16 integer')
		('std.parseOctal("9")' '9 is not a base 8 integer')
		('std.parseJson("{")' '[json.exception.parse_error.101] parse error at line 1, column 2: syntax error while parsing object key - unexpected end of input; expected string literal')
		('std.parseJson("[1,]")' '[json.exception.parse_error.101] parse error at line 1, column 4: syntax error while parsing value - unexpected '']''; expected ''['', ''{'', or a literal')
		('std.parseJson("nul")' '[json.exception.parse_error.101] parse error at line 1, column 4: syntax error while parsing value - invalid literal; last read: ''nul''')
		('std.parseJson("1 2")' '[json.exception.parse_error.101] parse error at line 1, column 3: syntax error while parsing value - unexpected number literal; expected end of input')
		('std.parseJson(1)' 'Builtin function parseJson expected (string) but got (number)')
		('std.parseYaml(1)' 'Builtin function parseYaml expected (string) but got (number)')
		('std.strReplace("a", "", "b")' '''from'' string must not be zero length.')
		('std.splitLimit("a", 1, 1)' 'Builtin function splitLimit expected (string, string, number) but got (string, number, number)')
		('std.encodeUTF8(1)' 'Builtin function encodeUTF8 expected (string) but got (number)')
		('std.decodeUTF8("a")' 'Builtin function decodeUTF8 expected (array) but got (string)')
		('std.decodeUTF8([1, "a"])' 'Element 1 of the provided array was not a number')
		('std.decodeUTF8([300])' 'Element 0 of the provided array was not an integer in range [0,255]')
		('std.md5(1)' 'Builtin function md5 expected (string) but got (number)')
		('std.objectHasEx({}, 1, true)' 'Builtin function objectHasEx expected (object, string, boolean) but got (object, number, boolean)')
		('std.objectHasEx(1, "a", true)' 'Builtin function objectHasEx expected (object, string, boolean) but got (number, string, boolean)')
		('std.objectFieldsEx([], true)' 'Builtin function objectFieldsEx expected (object, boolean) but got (array, boolean)')
		('std.objectFieldsEx({}, 1)' 'Builtin function objectFieldsEx expected (object, boolean) but got (object, number)')
		('std.objectRemoveKey([], "a")' 'Builtin function objectRemoveKey expected (object, string) but got (array, string)')
		('std.primitiveEquals([], [])' 'primitiveEquals operates on primitive types, got array')
		('std.extVar("missing")' 'undefined external variable: missing')
		('std.extVar(1)' 'Builtin function extVar expected (string) but got (number)')
		('std.native(1)' 'Builtin function native expected (string) but got (number)')
		('std.trace(1, 2)' 'Builtin function trace expected string as first parameter but got number')
		('std.type()' 'function parameter x not bound in call.')
		('std.asciiUpper(1)' 'Builtin function asciiUpper expected (string) but got (number)')
		('std.asciiLower([])' 'Builtin function asciiLower expected (string) but got (array)')
		('std.sort([1, "a"])' 'binary operator < requires matching types, got string and number.')
		('std.sort([null, 1])' 'binary operator < requires matching types, got number and null.')
		('std.assertEqual(1, 2)' 'Assertion failed. 1 != 2')
		('std.base64(["a"])' 'binary operator < requires matching types, got string and number.')
		('std.base64Decode("a")' 'Not a base64 encoded string "a"')
		('std.mod([], 1)' 'Operator % cannot be used on types array and number.')
		('std.format("%d", "a")' 'Format required number at 0, got string')
		('std.format("%d %d", [1])' 'Not enough values to format: 1, expected more than 1')
		('std.format("%d", [1, 2])' 'Too many values to format: 2, expected 1')
		('std.format("%(a)d", { b: 1 })' 'No such field: a')
		('std.format("%z", 1)' 'Unrecognised conversion type: z')
		('std.format("%", 1)' 'Truncated format code.')
		('std.repeat(1, 2)' 'std.repeat first argument must be an array or a string')
		('std.get({}, 1)' 'Builtin function objectHasEx expected (object, string, boolean) but got (object, number, boolean)')
		('std.get([], "a")' 'Builtin function objectHasEx expected (object, string, boolean) but got (array, string, boolean)')
		('std.slice([1], 0, 1, 0)' 'got 0 but step must be greater than 0')
		('std.toString(function() 1)' 'couldn''t manifest function in JSON output.')
		('std.manifestIni([])' 'Builtin function objectHasEx expected (object, string, boolean) but got (array, string, boolean)')
		('std.manifestYamlDoc({ a: function() 1 })' 'Tried to manifest function at ["a"]')
		('std.manifestToml([])' 'TOML body must be an object. Got array')
		('std.manifestToml({ a: null })' 'Tried to manifest "null" at ["a"]')
		('std.manifestPython(function() 1)' 'cannot manifest function')
		('std.manifestXmlJsonml(1)' 'Expected a JSONML value (an array), got number')
		('std.manifestJsonEx({ a: function() 1 }, " ")' 'Tried to manifest function at ["a"]')
		('std.clamp(1, "a", 2)' 'binary operator < requires matching types, got number and string.')
		('std.atan2("a", 1)' 'Builtin function atan2 expected (number, number) but got (string, number)')
		('std.hypot(1, null)' 'Builtin function hypot expected (number, number) but got (number, null)')
		('std.missing(1)' 'field does not exist: missing')
		('std.avg([])' 'Cannot calculate average of an empty array.')
		('std.maxArray([])' 'Expected at least one element in array. Got none')
		('std.reverse(1)' 'length operates on strings, objects, and arrays, got number')
		('std.set(1)' 'length operates on strings, objects, and arrays, got number')
		('std.flattenArrays([1])' 'binary operator + requires matching types, got array and number.')
		('std.lines([1])' 'expected string but arr[0] was number')
	)
]

{ #category : 'examples' }
JsonnetStandardLibraryTest >> examples [

	^ {
		  self numberExamples.
		  self typeExamples.
		  self stringExamples.
		  self arrayExamples.
		  self setExamples.
		  self objectExamples.
		  self encodingExamples.
		  self parsingExamples.
		  self outputExamples } flatCollect: [ :each | each ]
]

{ #category : 'examples' }
JsonnetStandardLibraryTest >> numberExamples [

	^ #(
		('std.abs(-3)' '3')
		('std.sign(-3)' '-1')
		('std.max(2, 3)' '3')
		('std.min(2, 3)' '2')
		('std.clamp(-3, 0, 5)' '0')
		('std.floor(-1.5)' '-2')
		('std.ceil(-1.5)' '-1')
		('std.round(1.5)' '2')
		('std.pow(2, 10)' '1024')
		('std.sqrt(16)' '4')
		('std.exp(0)' '1')
		('std.log(1)' '0')
		('std.log2(8)' '3')
		('std.log10(1000)' '2.9999999999999996')
		('std.exponent(6)' '3')
		('std.mantissa(6)' '0.75')
		('std.modulo(-7, 3)' '-1')
		('[std.mod(7, 3), std.mod("%d%%", 5)]' '[1, "5%"]')
		('std.sin(0)' '0')
		('std.cos(0)' '1')
		('std.tan(0)' '0')
		('std.asin(0)' '0')
		('std.acos(1)' '0')
		('std.atan(0)' '0')
		('std.atan2(0, 1)' '0')
		('std.hypot(3, 4)' '5')
		('std.deg2rad(180) == std.pi' 'true')
		('std.rad2deg(std.pi)' '180')
		('[std.isEven(2), std.isEven(3)]' '[true, false]')
		('[std.isOdd(2), std.isOdd(3)]' '[false, true]')
		('[std.isInteger(2), std.isInteger(2.5)]' '[true, false]')
		('[std.isDecimal(2), std.isDecimal(2.5)]' '[false, true]')
		('std.pi' '3.1415926535897931')
	)
]

{ #category : 'examples' }
JsonnetStandardLibraryTest >> objectExamples [

	^ #(
		('std.get({ a: 1, b:: 2 }, "b", 0, false)' '0')
		('std.objectHas({ a: 1, b:: 2 }, "b")' 'false')
		('std.objectHasAll({ a: 1, b:: 2 }, "b")' 'true')
		('std.objectHasEx({ a: 1, b:: 2 }, "b", true)' 'true')
		('std.objectFields({ b: 1, a: 2, c:: 3 })' '["a", "b"]')
		('std.objectFieldsAll({ b: 1, a: 2, c:: 3 })' '["a", "b", "c"]')
		('std.objectFieldsEx({ b: 1, c:: 3 }, true)' '["b", "c"]')
		('std.objectValues({ b: 1, a: 2, c:: 3 })' '[2, 1]')
		('std.objectValuesAll({ b: 1, a: 2, c:: 3 })' '[2, 1, 3]')
		('std.objectKeysValues({ b: 1, c:: 3 })' '[{"key": "b", "value": 1}]')
		('std.objectKeysValuesAll({ b: 1, c:: 3 })' '[{"key": "b", "value": 1}, {"key": "c", "value": 3}]')
		('std.objectRemoveKey({ a: 1, b: self.c, c:: 3 }, "a")' '{"b": 3}')
		('std.mapWithKey(function(k, v) k + v, { a: 1, b: 2 })' '{"a": "a1", "b": "b2"}')
		('std.mergePatch({ a: 1, b: { c: 2, d: 3 } }, { a: null, b: { c: 4 } })' '{"b": {"c": 4, "d": 3}}')
		('std.prune({ a: null, b: [], c: { d: {} }, e: 0 })' '{"e": 0}')
	)
]

{ #category : 'examples' }
JsonnetStandardLibraryTest >> outputExamples [

	^ #(
		('std.manifestJson({ a: [1, {}], b: [] })' '{\n    "a": [\n        1,\n        {\n\n        }\n    ],\n    "b": [\n\n    ]\n}')
		('std.manifestJsonEx({ a: [1, "x"] }, " ", "|", "=")' '{| "a"=[|  1,|  "x"| ]|}')
		('std.manifestJsonMinified({ a: [1, "x"], b:: 2 })' '{"a":[1,"x"]}')
		('std.manifestYamlDoc({ a: [1, { b: "x: y" }], c: "l1\nl2\n", d: {} })' '"a":\n- 1\n- "b": "x: y"\n"c": |\n  l1\n  l2\n"d": {}')
		('std.manifestYamlDoc({ a: [1], "x-y": 2 }, indent_array_in_object=true, quote_keys=false)' 'a:\n  - 1\nx-y: 2')
		('std.manifestYamlStream([{ a: 1 }, [2]])' '---\n"a": 1\n---\n- 2\n...\n')
		('std.manifestIni({ main: { a: 1 }, sections: { s: { b: ["x", "y"] } } })' 'a = 1\n[s]\nb = x\nb = y\n')
		('std.manifestToml({ a: 1, t: { b: [1, 2], u: { c: "d" } }, l: [{ x: 1 }, { x: 2 }] })' 'a = 1\n\n[[l]]\n  x = 1\n\n[[l]]\n  x = 2\n\n[t]\n  b = [\n    1,\n    2\n  ]\n\n  [t.u]\n    c = "d"')
		('std.manifestTomlEx({ t: { b: true } }, "    ")' '\n\n[t]\n    b = true')
		('std.manifestPython({ a: [true, null], b: "x" })' '{"a": [True, None], "b": "x"}')
		('std.manifestPythonVars({ a: true, b: [1] })' 'a = True\nb = [1]\n')
		('std.manifestXmlJsonml(["a", { href: "x&y" }, "text", ["br"]])' '<a href="x&y">text<br></br></a>')
	)
]

{ #category : 'examples' }
JsonnetStandardLibraryTest >> parsingExamples [

	^ #(
		('std.parseJson("{ \"a\": [1, 2.5e1, null, true, \"\\u0041\"] }")' '{"a": [1, 25, null, true, "A"]}')
		('std.parseYaml("a: 1\nb:\n  - x\n  - y: no\n")' '{"a": 1, "b": ["x", {"y": "no"}]}')
		('std.parseYaml("--- 1\n--- [a, {b: ''c''}]\n")' '[1, ["a", {"b": "c"}]]')
	)
]

{ #category : 'examples' }
JsonnetStandardLibraryTest >> setExamples [

	^ #(
		('std.set([3, 1, 2, 1])' '[1, 2, 3]')
		('std.setMember(2, [1, 2, 3])' 'true')
		('std.setUnion([1, 3], [2, 3])' '[1, 2, 3]')
		('std.setInter([1, 2, 3], [2, 3, 4])' '[2, 3]')
		('std.setDiff([1, 2, 3], [2])' '[1, 3]')
	)
]

{ #category : 'examples' }
JsonnetStandardLibraryTest >> stringExamples [

	^ #(
		('std.asciiLower("ABC \u00c9") == "abc \u00c9"' 'true')
		('std.asciiUpper("abc \u00e9") == "ABC \u00e9"' 'true')
		('std.char(8364) == "\u20ac"' 'true')
		('std.codepoint("\u20ac")' '8364')
		('std.substr("jsonnet", 1, 3)' 'son')
		('std.startsWith("jsonnet", "json")' 'true')
		('std.endsWith("jsonnet", "net")' 'true')
		('std.stripChars("  -a- ", " -")' 'a')
		('std.lstripChars("xxaxx", "x")' 'axx')
		('std.rstripChars("xxaxx", "x")' 'xxa')
		('std.trim(" \t a b \n")' 'a b')
		('std.split("a,b,,c", ",")' '["a", "b", "", "c"]')
		('std.splitLimit("a,b,c", ",", 1)' '["a", "b,c"]')
		('std.splitLimitR("a,b,c", ",", 1)' '["a,b", "c"]')
		('std.strReplace("a-b-c", "-", "+")' 'a+b+c')
		('std.stringChars("abc")' '["a", "b", "c"]')
		('std.findSubstr("aa", "aaaa")' '[0, 1, 2]')
		('std.isEmpty("")' 'true')
		('std.equalsIgnoreCase("AbC", "aBc")' 'true')
		('std.parseInt("-123")' '-123')
		('std.parseHex("ff")' '255')
		('std.parseOctal("755")' '493')
		('std.format("%05.1f|%-5s|%x|%e|%g|%c", [3.14159, "ab", 255, 12345.678, 0.0001, "z"])' '003.1|ab   |ff|1.234568e+04|0.0001|z')
		('std.format("%(host)s:%(port)04d", { host: "localhost", port: 80 })' 'localhost:0080')
		('std.resolvePath("a/b.libsonnet", "c.libsonnet")' 'a/c.libsonnet')
		('std.repeat("ab", 3)' 'ababab')
		('std.escapeStringJson("a\"\n\u0001")' '"a\"\n\u0001"')
		('std.escapeStringPython("a\"b")' '"a\"b"')
		('std.escapeStringBash("it''s")' '''it''"''"''s''')
		('std.escapeStringDollars("a$b")' 'a$$b')
		('std.escapeStringXML("<a href=''x''>&\"")' '&lt;a href=&apos;x&apos;&gt;&amp;&quot;')
	)
]

{ #category : 'tests' }
JsonnetStandardLibraryTest >> testArrays [

	self assertExamples: self arrayExamples
]

{ #category : 'tests' }
JsonnetStandardLibraryTest >> testEncoding [

	self assertExamples: self encodingExamples
]

{ #category : 'tests' }
JsonnetStandardLibraryTest >> testErrors [

	self assertErrors: self errorExamples
]

{ #category : 'tests' }
JsonnetStandardLibraryTest >> testEveryMemberHasAnExample [
	"The tests of inputs have the example of `extVar`. `thisFile` belongs to each file, so the table of fields does not have it."

	| programs names |
	programs := String space join: (self examples collect: #first).
	names := (programs allRegexMatches: 'std\.\w+') collect: [ :each | each allButFirst: 4 ] as: Set.
	self assertCollection: names , #( 'extVar' ) , self unsupportedNames hasSameElements: JsonnetStandardLibrary fields keys
]

{ #category : 'tests' }
JsonnetStandardLibraryTest >> testNumbers [

	self assertExamples: self numberExamples
]

{ #category : 'tests' }
JsonnetStandardLibraryTest >> testObjects [

	self assertExamples: self objectExamples
]

{ #category : 'tests' }
JsonnetStandardLibraryTest >> testOutput [

	self assertExamples: self outputExamples
]

{ #category : 'tests' }
JsonnetStandardLibraryTest >> testParsing [

	self assertExamples: self parsingExamples
]

{ #category : 'tests' }
JsonnetStandardLibraryTest >> testSets [

	self assertExamples: self setExamples
]

{ #category : 'tests' }
JsonnetStandardLibraryTest >> testStrings [

	self assertExamples: self stringExamples
]

{ #category : 'tests' }
JsonnetStandardLibraryTest >> testThisFile [

	self assert: (interpreter run: 'std.thisFile' named: 'lib/p.jsonnet') value equals: 'lib/p.jsonnet'
]

{ #category : 'tests' }
JsonnetStandardLibraryTest >> testTypes [

	self assertExamples: self typeExamples
]

{ #category : 'tests' }
JsonnetStandardLibraryTest >> testUnsupportedHashes [
	"The definitions of the C++ interpreter refuse them too."

	self unsupportedNames do: [ :each |
			self
				assert: 'std.' , each , '("a")'
				failsWith: 'This function is only supported in go version of jsonnet. See https://github.com/google/go-jsonnet' ]
]

{ #category : 'examples' }
JsonnetStandardLibraryTest >> typeExamples [

	^ #(
		('[std.type(x) for x in [null, true, 1, "a", [], {}, function() 1]]' '["null", "boolean", "number", "string", "array", "object", "function"]')
		('[std.isArray([]), std.isArray({})]' '[true, false]')
		('[std.isBoolean(false), std.isBoolean(0)]' '[true, false]')
		('[std.isFunction(std.length), std.isFunction({})]' '[true, false]')
		('[std.isNull(null), std.isNull(0)]' '[true, false]')
		('[std.isNumber(0), std.isNumber("0")]' '[true, false]')
		('[std.isObject({}), std.isObject([])]' '[true, false]')
		('[std.isString(""), std.isString([])]' '[true, false]')
		('[std.length(x) for x in ["\u00e9\ud83d\ude00", [1, 2], { a: 1, b:: 2 }, function(x, y) x]]' '[2, 2, 1, 2]')
		('[std.primitiveEquals("a", "a"), std.primitiveEquals(1, "1")]' '[true, false]')
		('[std.equals([1, { a: 2 }], [1, { a: 2 }]), std.equals({ a: 1 }, { a: 1, b:: 2 })]' '[true, true]')
		('std.assertEqual({ a: 1 }, { a: 1 })' 'true')
		('[std.xor(true, false), std.xor(true, true)]' '[true, false]')
		('[std.xnor(true, false), std.xnor(true, true)]' '[false, true]')
		('std.native("missing")' 'null')
		('std.trace("a message", 1)' '1')
		('std.toString([1, "a", { b: null }])' '[1, "a", {"b": null}]')
		('[std.__compare("a", "b"), std.__compare(2, 1), std.__compare([1], [1])]' '[-1, 1, 0]')
		('std.__compare_array([1, 2], [1, 3])' '-1')
		('std.__array_less([1], [1, 2])' 'true')
		('std.__array_less_or_equal([1], [1])' 'true')
		('std.__array_greater([2], [1, 9])' 'true')
		('std.__array_greater_or_equal([1], [1, 2])' 'false')
	)
]

{ #category : 'examples' }
JsonnetStandardLibraryTest >> unsupportedNames [

	^ #( 'sha1' 'sha256' 'sha512' 'sha3' )
]
