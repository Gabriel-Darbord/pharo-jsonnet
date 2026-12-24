"
I check what `std.parseJson` and `std.parseYaml` read and refuse.

The answers and the messages come from the C++ interpreter, version 0.22.0. `testUnsupportedYAML` has the documents that this reader refuses on purpose, because the C++ interpreter loses a part of them.
"
Class {
	#name : 'JsonnetParsingTest',
	#superclass : 'JsonnetTestCase',
	#category : 'Jsonnet-Tests-Evaluation',
	#package : 'Jsonnet-Tests',
	#tag : 'Evaluation'
}

{ #category : 'asserting' }
JsonnetParsingTest >> assertDocuments: rows [

	self assertExamples: (rows collect: [ :each | { ('std.manifestJsonMinified(' , each first , ')'). each last } ])
]

{ #category : 'examples' }
JsonnetParsingTest >> jsonErrors [

	^ #(
		('std.parseJson("")' '[json.exception.parse_error.101] parse error at line 1, column 1: syntax error while parsing value - unexpected end of input; expected ''['', ''{'', or a literal')
		('std.parseJson(" ")' '[json.exception.parse_error.101] parse error at line 1, column 2: syntax error while parsing value - unexpected end of input; expected ''['', ''{'', or a literal')
		('std.parseJson("x")' '[json.exception.parse_error.101] parse error at line 1, column 1: syntax error while parsing value - invalid literal; last read: ''x''')
		('std.parseJson("[1,")' '[json.exception.parse_error.101] parse error at line 1, column 4: syntax error while parsing value - unexpected end of input; expected ''['', ''{'', or a literal')
		('std.parseJson("[1 2]")' '[json.exception.parse_error.101] parse error at line 1, column 4: syntax error while parsing array - unexpected number literal; expected '']''')
		('std.parseJson("{\"a\" 1}")' '[json.exception.parse_error.101] parse error at line 1, column 6: syntax error while parsing object separator - unexpected number literal; expected '':''')
		('std.parseJson("{a:1}")' '[json.exception.parse_error.101] parse error at line 1, column 2: syntax error while parsing object key - invalid literal; last read: ''{a''; expected string literal')
		('std.parseJson("{\"a\":1,}")' '[json.exception.parse_error.101] parse error at line 1, column 8: syntax error while parsing object key - unexpected ''}''; expected string literal')
		('std.parseJson("1 2")' '[json.exception.parse_error.101] parse error at line 1, column 3: syntax error while parsing value - unexpected number literal; expected end of input')
		('std.parseJson("tru")' '[json.exception.parse_error.101] parse error at line 1, column 4: syntax error while parsing value - invalid literal; last read: ''tru''')
		('std.parseJson("nul,")' '[json.exception.parse_error.101] parse error at line 1, column 4: syntax error while parsing value - invalid literal; last read: ''nul,''')
		('std.parseJson("01")' '[json.exception.parse_error.101] parse error at line 1, column 2: syntax error while parsing value - unexpected number literal; expected end of input')
		('std.parseJson("1.")' '[json.exception.parse_error.101] parse error at line 1, column 3: syntax error while parsing value - invalid number; expected digit after ''.''; last read: ''1.''')
		('std.parseJson("1e")' '[json.exception.parse_error.101] parse error at line 1, column 3: syntax error while parsing value - invalid number; expected ''+'', ''-'', or digit after exponent; last read: ''1e''')
		('std.parseJson("-")' '[json.exception.parse_error.101] parse error at line 1, column 2: syntax error while parsing value - invalid number; expected digit after ''-''; last read: ''-''')
		('std.parseJson("-x")' '[json.exception.parse_error.101] parse error at line 1, column 2: syntax error while parsing value - invalid number; expected digit after ''-''; last read: ''-x''')
		('std.parseJson("\"abc")' '[json.exception.parse_error.101] parse error at line 1, column 5: syntax error while parsing value - invalid string: missing closing quote; last read: ''"abc''')
		('std.parseJson("\"a\\x\"")' '[json.exception.parse_error.101] parse error at line 1, column 4: syntax error while parsing value - invalid string: forbidden character after backslash; last read: ''"a\x''')
		('std.parseJson("\"\\u12\"")' '[json.exception.parse_error.101] parse error at line 1, column 6: syntax error while parsing value - invalid string: ''\u'' must be followed by 4 hex digits; last read: ''"\u12"''')
		('std.parseJson("\"\\ud800\"")' '[json.exception.parse_error.101] parse error at line 1, column 8: syntax error while parsing value - invalid string: surrogate U+DC00..U+DFFF must be followed by U+DC00..U+DFFF; last read: ''"\ud800"''')
		('std.parseJson("\"\\ud800a\"")' '[json.exception.parse_error.101] parse error at line 1, column 8: syntax error while parsing value - invalid string: surrogate U+DC00..U+DFFF must be followed by U+DC00..U+DFFF; last read: ''"\ud800a''')
		('std.parseJson("\"\\udc00\"")' '[json.exception.parse_error.101] parse error at line 1, column 7: syntax error while parsing value - invalid string: surrogate U+DC00..U+DFFF must follow U+D800..U+DBFF; last read: ''"\udc00''')
		('std.parseJson("\"a\u0009b\"")' '[json.exception.parse_error.101] parse error at line 1, column 3: syntax error while parsing value - invalid string: control character U+0009 (HT) must be escaped to \u0009 or \t; last read: ''"a<U+0009>''')
		('std.parseJson("[1,\n2,\n }")' '[json.exception.parse_error.101] parse error at line 3, column 2: syntax error while parsing value - unexpected ''}''; expected ''['', ''{'', or a literal')
		('std.parseJson("{\"a\":1")' '[json.exception.parse_error.101] parse error at line 1, column 7: syntax error while parsing object - unexpected end of input; expected ''}''')
		('std.parseJson("{")' '[json.exception.parse_error.101] parse error at line 1, column 2: syntax error while parsing object key - unexpected end of input; expected string literal')
		('std.parseJson("[")' '[json.exception.parse_error.101] parse error at line 1, column 2: syntax error while parsing value - unexpected end of input; expected ''['', ''{'', or a literal')
		('std.parseJson("]")' '[json.exception.parse_error.101] parse error at line 1, column 1: syntax error while parsing value - unexpected '']''; expected ''['', ''{'', or a literal')
		('std.parseJson("{\"a\":}")' '[json.exception.parse_error.101] parse error at line 1, column 6: syntax error while parsing value - unexpected ''}''; expected ''['', ''{'', or a literal')
		('std.parseJson("/*")' '[json.exception.parse_error.101] parse error at line 1, column 1: syntax error while parsing value - invalid literal; last read: ''/''')
		('std.parseJson("// x")' '[json.exception.parse_error.101] parse error at line 1, column 1: syntax error while parsing value - invalid literal; last read: ''/''')
		('std.parseJson("[1,2]]")' '[json.exception.parse_error.101] parse error at line 1, column 6: syntax error while parsing value - unexpected '']''; expected end of input')
		('std.parseJson(".5")' '[json.exception.parse_error.101] parse error at line 1, column 1: syntax error while parsing value - invalid literal; last read: ''.''')
		('std.parseJson("+1")' '[json.exception.parse_error.101] parse error at line 1, column 1: syntax error while parsing value - invalid literal; last read: ''+''')
		('std.parseJson("{\"a\":1 \"b\":2}")' '[json.exception.parse_error.101] parse error at line 1, column 10: syntax error while parsing object - unexpected string literal; expected ''}''')
		('std.parseJson("\"\u0001\"")' '[json.exception.parse_error.101] parse error at line 1, column 2: syntax error while parsing value - invalid string: control character U+0001 (SOH) must be escaped to \u0001; last read: ''"<U+0001>''')
		('std.parseJson("nan")' '[json.exception.parse_error.101] parse error at line 1, column 2: syntax error while parsing value - invalid literal; last read: ''na''')
		('std.parseJson("[1,]")' '[json.exception.parse_error.101] parse error at line 1, column 4: syntax error while parsing value - unexpected '']''; expected ''['', ''{'', or a literal')
		('std.parseJson("truee")' '[json.exception.parse_error.101] parse error at line 1, column 5: syntax error while parsing value - invalid literal; last read: ''truee''; expected end of input')
		('std.parseJson("{,}")' '[json.exception.parse_error.101] parse error at line 1, column 2: syntax error while parsing object key - unexpected '',''; expected string literal')
		('std.parseJson("{\"a\",")' '[json.exception.parse_error.101] parse error at line 1, column 5: syntax error while parsing object separator - unexpected '',''; expected '':''')
		('std.parseJson("1.x")' '[json.exception.parse_error.101] parse error at line 1, column 3: syntax error while parsing value - invalid number; expected digit after ''.''; last read: ''1.x''')
		('std.parseJson("1e+")' '[json.exception.parse_error.101] parse error at line 1, column 4: syntax error while parsing value - invalid number; expected digit after exponent sign; last read: ''1e+''')
		('std.parseJson("1ex")' '[json.exception.parse_error.101] parse error at line 1, column 3: syntax error while parsing value - invalid number; expected ''+'', ''-'', or digit after exponent; last read: ''1ex''')
		('std.parseJson("\"\\u00zz\"")' '[json.exception.parse_error.101] parse error at line 1, column 6: syntax error while parsing value - invalid string: ''\u'' must be followed by 4 hex digits; last read: ''"\u00z''')
		('std.parseJson("\"\\ud800\\u0041\"")' '[json.exception.parse_error.101] parse error at line 1, column 13: syntax error while parsing value - invalid string: surrogate U+DC00..U+DFFF must be followed by U+DC00..U+DFFF; last read: ''"\ud800\u0041''')
		('std.parseJson("\"\\")' '[json.exception.parse_error.101] parse error at line 1, column 3: syntax error while parsing value - invalid string: forbidden character after backslash; last read: ''"\''')
		('std.parseJson("\"\\ud800\\n\"")' '[json.exception.parse_error.101] parse error at line 1, column 9: syntax error while parsing value - invalid string: surrogate U+DC00..U+DFFF must be followed by U+DC00..U+DFFF; last read: ''"\ud800\n''')
		('std.parseJson("\"\u000d\"")' '[json.exception.parse_error.101] parse error at line 1, column 2: syntax error while parsing value - invalid string: control character U+000D (CR) must be escaped to \u000D or \r; last read: ''"<U+000D>''')
	)
]

{ #category : 'examples' }
JsonnetParsingTest >> jsonExamples [

	^ #(
		('std.parseJson("1E5")' '100000')
		('std.parseJson("-0")' '0')
		('std.parseJson("12345678901234567890123")' '12345678901234567741440')
		('std.parseJson("{\"a\":1,\"a\":2}")' '{"a":2}')
		('std.parseJson("-0.0")' '-0')
		('std.parseJson("\ufeff1")' '1')
		('std.parseJson("\"\u007f\"")' '"\u007f"')
		('std.parseJson("9007199254740993")' '9007199254740992')
		('std.parseJson("18446744073709551616")' '18446744073709551616')
		('std.parseJson("-9223372036854775809")' '-9223372036854775808')
	)
]

{ #category : 'tests' }
JsonnetParsingTest >> testDepth [
	"A text with too many levels is refused before the stack of the image grows."

	#( 'parseJson' 'parseYaml' ) do: [ :each |
		self
			should: [ (interpreter run: 'std.' , each , '(std.repeat("[", 100000))') json ]
			raise: JsonnetRuntimeError ]
]

{ #category : 'tests' }
JsonnetParsingTest >> testHalfOfASurrogatePair [
	"A string of a program can have one, and a JSON text cannot."

	self assert: 'std.parseJson("\"" + std.char(55295) + "\"") == std.char(55295)' evaluatesTo: true.
	#( 'std.char(55296)' 'std.char(57343)' ) do: [ :each |
			| message |
			message := (self errorOf: 'local half = ' , each , '; std.parseJson("\"" + half + "\"")') messageText.
			self
				assert: (message copyUpTo: $;)
				equals:
				'[json.exception.parse_error.101] parse error at line 1, column 3: syntax error while parsing value - invalid string: ill-formed UTF-8 byte' ]
]

{ #category : 'tests' }
JsonnetParsingTest >> testJSON [

	self assertDocuments: self jsonExamples
]

{ #category : 'tests' }
JsonnetParsingTest >> testJSONErrors [

	self assertErrors: self jsonErrors
]

{ #category : 'tests' }
JsonnetParsingTest >> testUnsupportedYAML [

	#( '&a 1' '*a' '!a 1' '? a' 'a: ]' 'a: - 1' '@a' ) do: [ :each |
		self should: [ (interpreter run: 'std.parseYaml("' , each , '")') json ] raise: JsonnetRuntimeError ]
]

{ #category : 'tests' }
JsonnetParsingTest >> testYAML [

	self
		assertDocuments: self yamlLineExamples;
		assertDocuments: self yamlBlockExamples;
		assertDocuments: self yamlFlowExamples
]

{ #category : 'tests' }
JsonnetParsingTest >> testYAMLErrors [

	self assertErrors: self yamlErrors
]

{ #category : 'examples' }
JsonnetParsingTest >> yamlBlockExamples [

	^ #(
		('std.parseYaml("a: 1\nb: 2")' '{"a":1,"b":2}')
		('std.parseYaml("a:\n  b: 1")' '{"a":{"b":1}}')
		('std.parseYaml("a:\n- 1\n- 2")' '{"a":[1,2]}')
		('std.parseYaml("a:\n  - 1\n  - 2\nb: 3")' '{"a":[1,2],"b":3}')
		('std.parseYaml("- - 1\n  - 2\n- 3")' '[[1,2],3]')
		('std.parseYaml("- a: 1\n  b: 2\n- c")' '[{"a":1,"b":2},"c"]')
		('std.parseYaml("a: b\n  c\n  d")' '{"a":"b c d"}')
		('std.parseYaml("a: \"x\n  y\"")' '{"a":"x y"}')
		('std.parseYaml("a: ''x\n\n  y''")' '{"a":"x\ny"}')
		('std.parseYaml("a: |\n  x\n   y\n\n  z\n\n")' '{"a":"x\n y\n\nz\n"}')
		('std.parseYaml("a: |-\n  x\n")' '{"a":"x"}')
		('std.parseYaml("a: |+\n  x\n\n\n")' '{"a":"x\n\n\n"}')
		('std.parseYaml("a: >\n  x\n  y\n\n  z\n    w\n  v\n")' '{"a":"x y\nz\n  w\nv\n"}')
		('std.parseYaml("a: >-\n  x\n  y\n")' '{"a":"x y"}')
		('std.parseYaml("a: |2\n   x\n")' '{"a":" x\n"}')
		('std.parseYaml("[1,\n 2]")' '[1,2]')
		('std.parseYaml("---\na: 1")' '[{"a":1}]')
		('std.parseYaml("---\n1\n")' '[1]')
		('std.parseYaml("---\n---\n1")' '[null,1]')
		('std.parseYaml("1\n---\n2")' '[1,2]')
		('std.parseYaml("1\n...\n")' '1')
		('std.parseYaml("1\n...\n2")' '[1,2]')
		('std.parseYaml("--- |\n x\n")' '["x\n"]')
		('std.parseYaml("# c\na: 1 # d\n")' '{"a":1}')
		('std.parseYaml("a: 1\na: 2")' '{"a":2}')
		('std.parseYaml("a:\nb:")' '{"a":null,"b":null}')
		('std.parseYaml("- \n- 1")' '[null,1]')
		('std.parseYaml("- a:\n- b:")' '[{"a":null},{"b":null}]')
		('std.parseYaml("%YAML 1.2\n---\na: 1")' '[{"a":1}]')
		('std.parseYaml("a: |\n")' '{"a":""}')
		('std.parseYaml("a: |\nb: 1")' '{"a":"","b":1}')
		('std.parseYaml("\n")' 'null')
		('std.parseYaml("|\n  x\n")' '"x\n"')
		('std.parseYaml("a:   \n  - x: 1\n    y: 2\n  -  z: 3\n     w: 4\n")' '{"a":[{"x":1,"y":2},{"w":4,"z":3}]}')
		('std.parseYaml("a: b\u000d\nc: d\u000d\n")' '{"a":"b","c":"d"}')
		('std.parseYaml("key: >\n\n  x\n\n\n  y\n")' '{"key":"\nx\n\ny\n"}')
		('std.parseYaml("a: [x y, z\n w]")' '{"a":["x y","z w"]}')
		('std.parseYaml("- \"a\": 1\n  ''b'': 2")' '[{"a":1,"b":2}]')
		('std.parseYaml("- [a, b]\n- {c: d}")' '[["a","b"],{"c":"d"}]')
		('std.parseYaml("a: \n\n  b: 1\n\n  c: 2\n")' '{"a":{"b":1,"c":2}}')
		('std.parseYaml("a: x\n# c\nb: y")' '{"a":"x","b":"y"}')
		('std.parseYaml("- |\n x\n- y")' '["x\n","y"]')
		('std.parseYaml("- >\n x\n y")' '["x y\n"]')
		('std.parseYaml("a: \"\\\n  b\"")' '{"a":"b"}')
		('std.parseYaml("a:\n  \n  - 1")' '{"a":[1]}')
		('std.parseYaml("a: ''b\\n''")' '{"a":"b\\n"}')
	)
]

{ #category : 'examples' }
JsonnetParsingTest >> yamlErrors [

	^ #(
		('std.parseYaml("a: ''x")' 'YAML error: 2:1: ERROR: reached end of file while looking for closing quote\n')
		('std.parseYaml("a: b: c")' 'YAML error: 1:6: ERROR: two colons on same line\n1:6: a: b: c  (size=7)\n          ^~  (cols 6-8)\n')
		('std.parseYaml("a: ''b'' c")' 'YAML error: 1:8: ERROR: parse error\n1:8: a: ''b'' c  (size=8)\n            ^  (cols 8-9)\n')
		('std.parseYaml("a: x\n  # c\n  y")' 'YAML error: 3:3: ERROR: parse error\n3:3:   y  (size=3)\n       ^  (cols 3-4)\n')
	)
]

{ #category : 'examples' }
JsonnetParsingTest >> yamlFlowExamples [

	^ #(
		('std.parseYaml("[1, 2, [3], {a: 1}]")' '[1,2,[3],{"a":1}]')
		('std.parseYaml("{a: 1, b: [x, ''y''], c}")' '{"a":1,"b":["x","y"],"c":null}')
		('std.parseYaml("{a, b: }")' '{"a":null,"b":null}')
		('std.parseYaml("[1, 2,]")' '[1,2]')
		('std.parseYaml("[a: 1]")' '[{"a":1}]')
		('std.parseYaml("{\"a\":1}")' '{"a":1}')
		('std.parseYaml("{a:1}")' '{"a:1":null}')
		('std.parseYaml("<<: {a: 1}")' '{"<<":{"a":1}}')
		('std.parseYaml("a: {b: c d}")' '{"a":{"b":"c d"}}')
		('std.parseYaml("a: [\"x\", ''y'' ]")' '{"a":["x","y"]}')
	)
]

{ #category : 'examples' }
JsonnetParsingTest >> yamlLineExamples [

	^ #(
		('std.parseYaml("~")' '"~"')
		('std.parseYaml("null")' 'null')
		('std.parseYaml("Null")' '"Null"')
		('std.parseYaml("NULL")' '"NULL"')
		('std.parseYaml("nUll")' '"nUll"')
		('std.parseYaml("true")' 'true')
		('std.parseYaml("True")' '"True"')
		('std.parseYaml("TRUE")' '"TRUE"')
		('std.parseYaml("yes")' '"yes"')
		('std.parseYaml("no")' '"no"')
		('std.parseYaml("on")' '"on"')
		('std.parseYaml("false")' 'false')
		('std.parseYaml("False")' '"False"')
		('std.parseYaml("0x1F")' '"0x1F"')
		('std.parseYaml("0X1F")' '"0X1F"')
		('std.parseYaml("0o17")' '"0o17"')
		('std.parseYaml("017")' '"017"')
		('std.parseYaml("0b101")' '"0b101"')
		('std.parseYaml("1_000")' '"1_000"')
		('std.parseYaml("-1")' '-1')
		('std.parseYaml("1e3")' '1000')
		('std.parseYaml("1E+3")' '1000')
		('std.parseYaml("1e-3")' '0.001')
		('std.parseYaml("1.5e3")' '1500')
		('std.parseYaml(".inf")' '".inf"')
		('std.parseYaml("-.inf")' '"-.inf"')
		('std.parseYaml(".nan")' '".nan"')
		('std.parseYaml(".NaN")' '".NaN"')
		('std.parseYaml("01")' '"01"')
		('std.parseYaml("00")' '"00"')
		('std.parseYaml("0")' '0')
		('std.parseYaml("-0")' '0')
		('std.parseYaml("-")' '[null]')
		('std.parseYaml("1-2")' '"1-2"')
		('std.parseYaml("1.2.3")' '"1.2.3"')
		('std.parseYaml("12:30")' '"12:30"')
		('std.parseYaml("2020-01-01")' '"2020-01-01"')
		('std.parseYaml("a.b")' '"a.b"')
		('std.parseYaml("#x")' 'null')
		('std.parseYaml("a#b")' '"a#b"')
		('std.parseYaml("-a")' '"-a"')
		('std.parseYaml("?a")' '"?a"')
		('std.parseYaml(":a")' '":a"')
		('std.parseYaml("a:")' '{"a":null}')
		('std.parseYaml("=a")' '"=a"')
		('std.parseYaml("<<")' '"<<"')
		('std.parseYaml("a #c")' '"a"')
		('std.parseYaml("a: 1")' '{"a":1}')
		('std.parseYaml("a: b c d")' '{"a":"b c d"}')
		('std.parseYaml("a: ''x''''y''")' '{"a":"x''y"}')
		('std.parseYaml("--- a")' '["a"]')
		('std.parseYaml("1: 2")' '{"1":2}')
		('std.parseYaml("null: 1")' '{"null":1}')
		('std.parseYaml("~: 1")' '{"~":1}')
		('std.parseYaml("true: x")' '{"true":"x"}')
		('std.parseYaml("''a'': 1")' '{"a":1}')
		('std.parseYaml("\"a b\": 1")' '{"a b":1}')
		('std.parseYaml("a b: 1")' '{"a b":1}')
		('std.parseYaml("a:")' '{"a":null}')
		('std.parseYaml("-")' '[null]')
		('std.parseYaml("")' 'null')
		('std.parseYaml("# c")' 'null')
		('std.parseYaml("a: http://x.y/z")' '{"a":"http://x.y/z"}')
		('std.parseYaml("a: x#y")' '{"a":"x#y"}')
		('std.parseYaml("a: x #y")' '{"a":"x"}')
		('std.parseYaml("a: 1.0")' '{"a":1}')
		('std.parseYaml("a: 100000000000000000000")' '{"a":100000000000000000000}')
		('std.parseYaml("a:  1  ")' '{"a":1}')
		('std.parseYaml("''a''")' '"a"')
		('std.parseYaml("\"a\"")' '"a"')
		('std.parseYaml("a: \"b\" #c")' '{"a":"b"}')
		('std.parseYaml("- - - 1")' '[[[1]]]')
		('std.parseYaml("a: 0.1e")' '{"a":"0.1e"}')
		('std.parseYaml("a: 1e")' '{"a":"1e"}')
		('std.parseYaml("a: 0x")' '{"a":"0x"}')
		('std.parseYaml("a: 1 2")' '{"a":"1 2"}')
		('std.parseYaml("a: ''''")' '{"a":""}')
		('std.parseYaml("a: \"\"")' '{"a":""}')
		('std.parseYaml("a: '' x ''")' '{"a":" x "}')
	)
]
