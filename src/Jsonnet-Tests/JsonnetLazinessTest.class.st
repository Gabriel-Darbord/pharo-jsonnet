"
I test when a program evaluates what: thunks, arguments, recursion and its limits, and the traces of errors.
"
Class {
	#name : 'JsonnetLazinessTest',
	#superclass : 'JsonnetTestCase',
	#category : 'Jsonnet-Tests-Evaluation',
	#package : 'Jsonnet-Tests',
	#tag : 'Evaluation'
}

{ #category : 'tests' }
JsonnetLazinessTest >> testArguments [

	self
		assert: 'local f(a, b=a * 2, c=b + 1) = [a, b, c]; [f(1), f(1, 5), f(1, c=0), f(c=1, a=2)]'
		evaluatesTo: #( #( 1 2 3 ) #( 1 5 6 ) #( 1 2 0 ) #( 2 4 1 ) ).
	self assert: '(function(a=b, b=1) a)()' evaluatesTo: 1
]

{ #category : 'tests' }
JsonnetLazinessTest >> testErrorOfAnEarlierUseIsRaisedAgain [

	| result |
	result := interpreter run: '{ a: 1, b: error "late" }'.
	2 timesRepeat: [ self should: [ result json ] raise: JsonnetRuntimeError ]
]

{ #category : 'tests' }
JsonnetLazinessTest >> testFieldIsEvaluatedOnceForAnObject [

	| result |
	result := interpreter run: 'local o = { a: std.trace("evaluated", 1) }; [o.a, o.a, (o { b: 2 }).a]'.
	self assert: result value equals: #( 1 1 1 ).
	self assert: result traceLines size equals: 2
]

{ #category : 'tests' }
JsonnetLazinessTest >> testInnerBindingsHideOuterOnes [

	self assert: 'local x = 1; local f(y) = x + y; local x = 10; [f(1), x]' evaluatesTo: #( 2 10 )
]

{ #category : 'tests' }
JsonnetLazinessTest >> testRecursionWithoutEnd [

	self assert: 'local f(x) = f(x + 1); f(0)' failsWith: 'max stack frames exceeded.'.
	self assert: 'local x = x; x' failsWith: 'max stack frames exceeded.'.
	self assert: '{ a: self.b, b: self.a }' failsWith: 'max stack frames exceeded.'
]

{ #category : 'tests' }
JsonnetLazinessTest >> testRecursiveBindings [

	self
		assert:
		'local even(n) = if n == 0 then true else odd(n - 1), odd(n) = if n == 0 then false else even(n - 1); [even(10), odd(7), even(7)]'
		evaluatesTo: #( true true false ).
	self assert: 'local xs = [1, xs[0] + 1, xs[1] + 1]; xs' evaluatesTo: #( 1 2 3 )
]

{ #category : 'tests' }
JsonnetLazinessTest >> testSharedExpressionIsLinear [
	"Without sharing, this needs two to the power of 60 evaluations."

	| program result |
	program := String streamContents: [ :stream |
			           stream nextPutAll: 'local x0 = 1; '.
			           1 to: 60 do: [ :index |
					           stream << ('local x{1} = x{2} + x{2}; ' format: {
							            index.
							            (index - 1) }) ].
			           stream nextPutAll: 'x60' ].
	result := interpreter run: program.
	self assert: result value equals: (2 raisedTo: 60) asFloat.
	self assert: result steps < 200
]

{ #category : 'tests' }
JsonnetLazinessTest >> testStackLimitCanBeChanged [

	interpreter limits: (JsonnetLimits new
			 stack: 20;
			 yourself).
	self assert: 'local f(x) = if x == 0 then 0 else f(x - 1); f(10)' evaluatesTo: 0.
	self assert: 'local f(x) = if x == 0 then 0 else f(x - 1); f(30)' failsWith: 'max stack frames exceeded.'
]

{ #category : 'tests' }
JsonnetLazinessTest >> testTailstrictEvaluatesArgumentsFirst [

	self assert: '(function(a) 1)(error "needed")' evaluatesTo: 1.
	self assert: '(function(a) 1)(error "needed") tailstrict' failsWith: 'needed'
]

{ #category : 'tests' }
JsonnetLazinessTest >> testTailstrictNeedsNoStack [

	| sum |
	sum := 'local sum(n, total) = if n == 0 then total else sum(n - 1, total + n)'.
	self assert: sum , ' tailstrict; sum(3000, 0) tailstrict' evaluatesTo: 4501500.
	self assert: sum , '; sum(3000, 0)' failsWith: 'max stack frames exceeded.'
]

{ #category : 'tests' }
JsonnetLazinessTest >> testTraceThroughConditionOfComprehension [
	"A turn after an added element has a line of its own, and a turn after a skipped one does not."

	self
		assert: '[x for x in [1, 2] if if x == 2 then error "two" else true]'
		isReportedAs: #( 'RUNTIME ERROR: two' 'p:1:38-49 function <$aux_0>' 'p:1:2' ).
	self assert: '[x for x in [1, 2] if if x == 2 then error "two" else false]' isReportedAs: #( 'RUNTIME ERROR: two'
	   'p:1:38-49' ).
	self
		assert: '[x for x in [1] for y in [1, 2] if if y == 2 then error "two" else true]'
		isReportedAs: #( 'RUNTIME ERROR: two' 'p:1:51-62 function <anonymous>' 'p:1:2' )
]

{ #category : 'tests' }
JsonnetLazinessTest >> testTraceThroughForcedFields [

	self
		assert: 'local base = { port: error "no port", url: "x:" + self.port };
{ service: base { name: "a" } }'
		isReportedAs:
			#( 'RUNTIME ERROR: no port' 'p:1:22-37 object <base>' 'p:2:12-30 object <anonymous>'
			   'During manifestation' )
]

{ #category : 'tests' }
JsonnetLazinessTest >> testTraceThroughThunksAndFunctions [

	self
		assert: 'local half(x) = if x % 2 == 0 then x / 2 else error "odd: " + x;
local y = half(3);
[y]'
		isReportedAs: #( 'RUNTIME ERROR: odd: 3' 'p:1:47-64 function <half>' 'p:2:11-18 thunk <y>' 'p:3:2 thunk <array_element>'
			   'During manifestation' )
]

{ #category : 'tests' }
JsonnetLazinessTest >> testTraceWithoutLines [
	"A long trace has its first and its last lines in a report, and all of them as data."

	| error lines |
	error := self errorOf: 'local f(x) = f(x + 1); f(0)'.
	self assert: error trace size > 400.
	lines := error report lines.
	self assert: lines size equals: 22.
	self assert: (lines at: 12) trimBoth equals: '...'
]

{ #category : 'tests' }
JsonnetLazinessTest >> testUnusedErrors [

	self assert: 'if true then 1 else error "no"' evaluatesTo: 1.
	self assert: 'local x = error "no"; 2' evaluatesTo: 2.
	self assert: '(function(a, b) a)(3, error "no")' evaluatesTo: 3.
	self assert: '{ a: error "no", b: 4 }.b' evaluatesTo: 4.
	self assert: '[error "no", 5][1]' evaluatesTo: 5.
	self assert: 'std.length([error "no", error "no"])' evaluatesTo: 2.
	self assert: 'false && error "no"' evaluatesTo: false.
	self assert: 'true || error "no"' evaluatesTo: true
]

{ #category : 'tests' }
JsonnetLazinessTest >> testValueForcedFromTwoPlacesIsEvaluatedOnce [

	| result |
	result := interpreter run: 'local x = std.trace("evaluated", 21); { a: x, b: x, c: x + x }'.
	self assertEmpty: result traceLines.
	self assert: result value associations asArray equals: {
			('a' -> 21).
			('b' -> 21).
			('c' -> 42) }.
	self assert: result traceLines equals: #( 'TRACE: <source>:1 evaluated' )
]

{ #category : 'tests' }
JsonnetLazinessTest >> testWrongArguments [

	self assert: '(function(a) a)()' failsWith: 'function parameter a not bound in call.'.
	self assert: '(function(a) a)(1, 2)' failsWith: 'too many args, function has 1 parameter(s)'.
	self assert: '(function(a) a)(b=2)' failsWith: 'function has no parameter b'.
	self assert: '(function(a) a)(1, a=2)' failsWith: 'binding parameter a second time: a'.
	self assert: '1(2)' failsWith: 'only functions can be called, got number'
]
