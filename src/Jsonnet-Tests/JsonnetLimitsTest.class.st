"
I test that a run stops at each of its limits, and that a value which is used many times is computed once. I count steps and not seconds, so that my answer is the same on every computer.
"
Class {
	#name : 'JsonnetLimitsTest',
	#superclass : 'JsonnetTestCase',
	#category : 'Jsonnet-Tests-Running',
	#package : 'Jsonnet-Tests',
	#tag : 'Running'
}

{ #category : 'accessing' }
JsonnetLimitsTest >> doubling: anExpression times: aNumber [
	"Answer locals x0 to xN, where each one is the one before added to itself."

	^ String streamContents: [ :stream |
			  stream << 'local x0 = ' << anExpression << '; '.
			  1 to: aNumber do: [ :index |
					  stream << ('local x{1} = x{2} + x{2}; ' format: {
							   index.
							   (index - 1) }) ] ]
]

{ #category : 'accessing' }
JsonnetLimitsTest >> limit: aBlock [

	| limits |
	limits := JsonnetLimits new.
	aBlock value: limits.
	interpreter limits: limits
]

{ #category : 'accessing' }
JsonnetLimitsTest >> stepsOf: aProgram [
	"Answer how many evaluations the whole result of a program takes."

	| result |
	result := interpreter run: aProgram.
	result value.
	^ result steps
]

{ #category : 'tests' }
JsonnetLimitsTest >> testCharacters [
	"The text doubles 40 times, in 40 steps."

	self assert: (self doubling: '"ab"' times: 40) , 'std.length(x40)' failsWith: 'max string characters exceeded.'.
	self limit: [ :limits | limits characters: 10 ].
	self assert: '"abcde" + "abcde"' evaluatesTo: 'abcdeabcde'.
	self assert: '"abcde" + "abcdef"' failsWith: 'max string characters exceeded.'
]

{ #category : 'tests' }
JsonnetLimitsTest >> testElements [

	self assert: (self doubling: '[1]' times: 40) , 'std.length(x40)' failsWith: 'max array elements exceeded.'.
	self assert: 'std.length(std.makeArray(1e9, function(i) i))' failsWith: 'max array elements exceeded.'.
	self assert: 'std.range(1, 1e9)[0]' failsWith: 'max array elements exceeded.'.
	self assert: 'std.length(std.repeat("ab", 1e9))' failsWith: 'max array elements exceeded.'.
	self limit: [ :limits | limits elements: 10 ].
	self assert: '[x for x in [1, 2, 3, 4]]' evaluatesTo: #( 1 2 3 4 ).
	self assert: 'std.length([1 for x in std.range(1, 6)])' failsWith: 'max array elements exceeded.'
]

{ #category : 'tests' }
JsonnetLimitsTest >> testImportedBytes [

	interpreter resolver: (JsonnetMemoryResolver new
			 at: 'small.txt' put: '12345';
			 at: 'large.txt' put: '123456';
			 yourself).
	self limit: [ :limits | limits importedBytes: 5 ].
	self assert: 'importstr "small.txt"' evaluatesTo: '12345'.
	self assert: '[importstr "small.txt", importstr "small.txt"]' evaluatesTo: #( '12345' '12345' ).
	self deny: (self errorOf: 'importstr "large.txt"') messageText isEmpty
]

{ #category : 'tests' }
JsonnetLimitsTest >> testLayers [
	"An object that is added to itself has twice as many layers."

	self assert: (self doubling: '{ a: 1 }' times: 10) , 'x10.a' evaluatesTo: 1.
	self assert: (self doubling: '{ a: 1 }' times: 40) , 'x40.a' failsWith: 'max array elements exceeded.'
]

{ #category : 'tests' }
JsonnetLimitsTest >> testLongSource [
	"The time to read a program grows with its length, and not with the square of it."

	self assert: (String new: 100000 withAll: $-) , '1' failsWith: 'Exceeded maximum parse depth limit.'.
	self assert: (String new: 100000 withAll: $[) failsWith: 'Exceeded maximum parse depth limit.'.
	self assert: (String streamContents: [ :stream | 20000 timesRepeat: [ stream << '1+' ] ]) , '1' evaluatesTo: 20001
]

{ #category : 'tests' }
JsonnetLimitsTest >> testManyNames [
	"The time to check the names of an object or of a local grows with their number, and not with the square of it: this took minutes."

	| fields locals names |
	fields := ', ' join: ((1 to: 40000) collect: [ :index | 'f{1}: 1' format: { index } ]).
	locals := ', ' join: ((1 to: 40000) collect: [ :index | 'x{1} = 1' format: { index } ]).
	names := ', ' join: ((1 to: 40000) collect: [ :index | 'x{1}' format: { index } ]).
	self
		should: [
				self assert: ('\{ {1} }.f40000' format: { fields }) evaluatesTo: 1.
				self assert: ('\{ {1}, f1: 2 }' format: { fields }) failsWith: 'duplicate field: f1'.
				self
					assert: ('local {1}; std.length([{2}])' format: {
								 locals.
								 names })
					evaluatesTo: 40000.
				self assert: ('local {1}, x1 = 2; 1' format: { locals }) failsWith: 'duplicate local var: x1' ]
		notTakeMoreThan: 20 seconds
]

{ #category : 'tests' }
JsonnetLimitsTest >> testNestedOverlays [
	"Each of the 100 overlays reads its field through super. A new overlay adds the same number of steps each time."

	| programs steps |
	programs := #( 0 50 100 ) collect: [ :count |
			            String streamContents: [ :stream |
					            stream << '{ n: 0, twice: self.n * 2, deep: { n: 0 } }'.
					            count timesRepeat: [ stream << ' + { n: super.n + 1, deep+: { n+: 1 } }' ] ] ].
	self assert: (interpreter evaluate: programs last) equals: (OrderedDictionary newFrom: {
				 ('deep' -> (OrderedDictionary with: 'n' -> 100)).
				 ('n' -> 100).
				 ('twice' -> 200) }).
	steps := programs collect: [ :each | self stepsOf: each ].
	self assert: steps third - steps second equals: steps second - steps first
]

{ #category : 'tests' }
JsonnetLimitsTest >> testOutput [
	"A small program can have a large result: 2 to the power of 40 numbers."

	| program |
	program := String streamContents: [ :stream |
			           stream << 'local x0 = [1]; '.
			           1 to: 40 do: [ :index |
					           stream << ('local x{1} = [x{2}, x{2}]; ' format: {
							            index.
							            (index - 1) }) ].
			           stream << 'x40' ].
	self limit: [ :limits | limits output: 100000 ].
	self assert: program failsWith: 'max output size exceeded.'.
	self should: [ interpreter evaluate: program ] raise: JsonnetLimitExceeded.
	self assert: 'std.toString(' , program , ')' failsWith: 'max output size exceeded.'
]

{ #category : 'tests' }
JsonnetLimitsTest >> testRepeatedReferencesShareWork [
	"The function adds 100 numbers. 50 more references to its result cost 2 steps each at most, and the trace shows that it ran once."

	| program one many lines |
	program := 'local slow = std.trace("slow", std.foldl(function(a, b) a + b, std.range(1, 100), 0)); '.
	one := self stepsOf: program , '[slow]'.
	many := self stepsOf: program , '[' , (', ' join: (Array new: 51 withAll: 'slow')) , ']'.
	self assert: one > 100.
	self assert: many - one <= 100.
	lines := OrderedCollection new.
	interpreter traceDo: [ :line | lines add: line ].
	self assert: program , '{ a: slow, b: self.a + slow, c: self.a }.b' evaluatesTo: 10100.
	self assert: lines size equals: 1
]

{ #category : 'tests' }
JsonnetLimitsTest >> testSharedFields [
	"Each field reads the one before it twice. Without a cache, the last one needs 2 to the power of 40 evaluations."

	| program |
	program := String streamContents: [ :stream |
			           stream << '{ f0:: 1, '.
			           1 to: 40 do: [ :index |
					           stream << ('f{1}:: self.f{2} + self.f{2}, ' format: {
							            index.
							            (index - 1) }) ].
			           stream << 'last: self.f40 }.last' ].
	self assert: program evaluatesTo: (2 raisedTo: 40).
	self assert: (self stepsOf: program) < 200
]

{ #category : 'tests' }
JsonnetLimitsTest >> testStack [

	self assert: 'local f(x) = 1 + f(x); f(1)' failsWith: 'max stack frames exceeded.'.
	self assert: '{ a: self.b, b: self.a }.a' failsWith: 'max stack frames exceeded.'.
	self assert: 'local a = [a]; a' failsWith: 'max stack frames exceeded.'
]

{ #category : 'tests' }
JsonnetLimitsTest >> testStackAsInTheReference [
	"The programs that fit into a stack are those that fit into the stack of the reference implementation, and a trace of a full stack is as long."

	| program trace |
	program := 'local f(n) = if n <= 0 then 0 else 1 + f(n - 1); f({1})'.
	self assert: (program format: { 497 }) evaluatesTo: 497.
	self assert: (program format: { 498 }) failsWith: 'max stack frames exceeded.'.
	self limit: [ :limits | limits stack: 5 ].
	self assert: (program format: { 2 }) evaluatesTo: 2.
	trace := (self errorOf: (program format: { 3 })) trace.
	self assert: trace size equals: 5.
	self limit: [ :limits | limits stack: 1 ].
	#( '1 + 1' 'function(x=1 + 1) local y = x; y' ) do: [ :each | self assert: each evaluatesTo: 2 ].
	self assert: '[[[1 + 1]]]' evaluatesTo: #( #( #( 2 ) ) ).
	#( 'local x = 1 + 1; x' '({ a: 1 }).a' '[[[[1 + 1]]]]' ) do: [ :each | self assert: each failsWith: 'max stack frames exceeded.' ]
]

{ #category : 'tests' }
JsonnetLimitsTest >> testSteps [
	"The function needs no stack and the comprehension makes no element, so only the number of steps can stop them."

	self limit: [ :limits | limits steps: 1000 ].
	self assert: 'local f(x) = f(x + 1) tailstrict; f(0)' failsWith: 'max evaluation steps exceeded.'.
	self assert: 'local r = std.range(1, 100); [1 for x in r for y in r if false]' failsWith: 'max evaluation steps exceeded.'
]
