"
I test the operators, comparison, indexing and comprehensions.
"
Class {
	#name : 'JsonnetOperatorTest',
	#superclass : 'JsonnetTestCase',
	#category : 'Jsonnet-Tests-Evaluation',
	#package : 'Jsonnet-Tests',
	#tag : 'Evaluation'
}

{ #category : 'tests' }
JsonnetOperatorTest >> testArithmetic [

	self assert: '[1 + 2 * 3, (1 + 2) * 3, 7 / 2, 7 % 3, -7 % 3, 5.5 % 2, -(3), +3]' evaluatesTo: #( 7 9 3.5 1 -1 1.5 -3 3 ).
	self assert: '1 / 0' failsWith: 'division by zero.'.
	self assert: '1e300 * 1e300' failsWith: 'overflow'
]

{ #category : 'tests' }
JsonnetOperatorTest >> testArrayComprehension [

	self assert: '[x * y for x in [1, 2, 3] if x != 2 for y in [10, 100]]' evaluatesTo: #( 10 100 30 300 ).
	self assert: '[x for x in 1]' failsWith: 'In comprehension, can only iterate over array.'
]

{ #category : 'tests' }
JsonnetOperatorTest >> testAsserts [

	self assert: 'assert 1 < 2; 3' evaluatesTo: 3.
	self assert: 'assert 1 > 2 : "wrong"; 3' failsWith: 'wrong'.
	self assert: 'assert 1 > 2; 3' failsWith: 'Assertion failed.'
]

{ #category : 'tests' }
JsonnetOperatorTest >> testBitwiseOperators [

	self assert: '[6 & 3, 6 | 3, 6 ^ 3, ~5, 1 << 4, 256 >> 4, -8 >> 1]' evaluatesTo: #( 2 7 5 -6 16 16 -4 ).
	self assert: '1 << -1' failsWith: 'shift by negative exponent.'.
	self assert: '9007199254740992 & 1' failsWith: 'numeric value outside safe integer range for bitwise operation.'
]

{ #category : 'tests' }
JsonnetOperatorTest >> testCharactersAreCodePoints [

	self assert: 'local s = "a\ud83d\ude00b"; [std.length(s), std.codepoint(s[1]), s[2]]' evaluatesTo: #( 3 128512 'b' )
]

{ #category : 'tests' }
JsonnetOperatorTest >> testComparison [

	self
		assert: '[1 < 2, "a" < "b", "a" < "B", [1, 2] < [1, 3], [1] < [1, 0], [] <= []]'
		evaluatesTo: #( true true false true true true ).
	self assert: '1 < "a"' failsWith: 'binary operator < requires matching types, got number and string.'.
	self assert: '{} < {}' failsWith: 'binary operator < does not operate on objects.'
]

{ #category : 'tests' }
JsonnetOperatorTest >> testEqualityOfTypes [

	self
		assert: '[1 == "1", null == false, [] == {}, 1 == 1.0, 0 == -0, "a" != "b"]'
		evaluatesTo: #( false false false true true true ).
	self assert: '(function() 1) == (function() 1)' failsWith: 'cannot test equality of functions'
]

{ #category : 'tests' }
JsonnetOperatorTest >> testErrorWithAValue [

	self assert: 'error { a: 1 }' failsWith: '{"a": 1}'
]

{ #category : 'tests' }
JsonnetOperatorTest >> testIndexing [

	self assert: '[[1, 2][1], "abc"[0], { a: 3 }["a"]]' evaluatesTo: #( 2 'a' 3 ).
	self assert: '[1][1]' failsWith: 'array bounds error: 1 not within [0, 1)'.
	self assert: '"a"[-1]' failsWith: 'string bounds error: -1 not within [0, 1)'.
	self assert: '[1]["0"]' failsWith: 'attempted index an array with string "0".'.
	self assert: '{}.a' failsWith: 'field does not exist: a'
]

{ #category : 'tests' }
JsonnetOperatorTest >> testLogic [

	self assert: '[!true, true && false, false || true, true && true]' evaluatesTo: #( false false true true ).
	self assert: '1 && true' failsWith: 'binary operator && requires matching types, got number and boolean.'.
	self assert: 'if 1 then 2' failsWith: 'condition must be boolean, got number.'.
	self assert: 'if false then 2' evaluatesTo: nil
]

{ #category : 'tests' }
JsonnetOperatorTest >> testSlices [

	self
		assert: 'local a = std.range(0, 9); [a[2:4], a[8:], a[:2], a[::4], a[1:8:3], "hello"[1:3]]'
		evaluatesTo: #( #( 2 3 ) #( 8 9 ) #( 0 1 ) #( 0 4 8 ) #( 1 4 7 ) 'el' )
]

{ #category : 'tests' }
JsonnetOperatorTest >> testStrings [

	self assert: '["a" + 1, 1 + "a", "a" + [1, null], "" + { b: true }]' evaluatesTo: #( 'a1' '1a' 'a[1, null]' '{"b": true}' ).
	self assert: '"%s has %05.1f%%" % ["x", 2.25]' evaluatesTo: 'x has 002.3%'.
	self assert: '"%(a)d-%(b)s" % { a: 3, b: "z" }' evaluatesTo: '3-z'
]
