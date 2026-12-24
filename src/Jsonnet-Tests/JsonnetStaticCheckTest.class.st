"
I test the errors that a program has before it runs. The expected texts are those of the reference implementation.
"
Class {
	#name : 'JsonnetStaticCheckTest',
	#superclass : 'TestCase',
	#category : 'Jsonnet-Tests-Reading',
	#package : 'Jsonnet-Tests',
	#tag : 'Reading'
}

{ #category : 'asserting' }
JsonnetStaticCheckTest >> assert: aString reports: expected [

	self should: [ JsonnetProgram fromSource: aString named: 'a.jsonnet' ] raise: JsonnetStaticError withExceptionDo: [ :error |
			self assert: error report equals: ('STATIC ERROR: a.jsonnet:{1}{2}' format: {
						 expected.
						 String lf }) ]
]

{ #category : 'asserting' }
JsonnetStaticCheckTest >> assertCorrect: aString [

	self assert: (JsonnetProgram fromSource: aString named: 'a.jsonnet') root isNotNil
]

{ #category : 'tests' }
JsonnetStaticCheckTest >> testComputedImport [

	self assert: 'import "a" + "b"' reports: '1:8-17: computed imports are not allowed.'
]

{ #category : 'tests' }
JsonnetStaticCheckTest >> testDollarOutsideOfAnObject [

	self assert: '$.a' reports: '1:1: No top-level object found.'.
	self assertCorrect: '{ a: 1, b: { c: $.a } }'
]

{ #category : 'tests' }
JsonnetStaticCheckTest >> testDuplicateField [

	self assert: '{ a: 1, a: 2 }' reports: '1:9: duplicate field: a'
]

{ #category : 'tests' }
JsonnetStaticCheckTest >> testDuplicateLocal [

	self assert: 'local a = 1, a = 2; a' reports: '1:14: duplicate local var: a'
]

{ #category : 'tests' }
JsonnetStaticCheckTest >> testDuplicateParameter [

	self assert: 'function(a, b, a) 1' reports: '1:1-20: Duplicate function parameter: a'
]

{ #category : 'tests' }
JsonnetStaticCheckTest >> testErrorInAnUnusedBranch [
	"A branch that never runs is checked too."

	self assert: 'if true then 1 else x' reports: '1:21: Unknown variable: x'
]

{ #category : 'tests' }
JsonnetStaticCheckTest >> testErrorOnALaterLine [

	self
		assert: '{
  a: 1,
  b: 1 +,
}' withUnixLineEndings
		reports: '3:9: unexpected: "," while parsing terminal'
]

{ #category : 'tests' }
JsonnetStaticCheckTest >> testFieldNameDoesNotSeeTheLocalsOfItsObject [

	self assert: '{ local n = "a", [n]: 1 }' reports: '1:19: Unknown variable: n'
]

{ #category : 'tests' }
JsonnetStaticCheckTest >> testLocalsSeeEachOther [

	self assertCorrect: 'local a = b, b = 1; a'.
	self assertCorrect: 'function(a, b=a, c=d, d=1) c'
]

{ #category : 'tests' }
JsonnetStaticCheckTest >> testNameOfAnObjectComprehensionIsOutsideOfTheObject [

	self assert: '{ [self.x]: 1 for x in [1] }' reports: '1:4-8: Can''t use self outside of an object.'.
	self assertCorrect: '{ a: { [self.x]: 1 for x in [1] } }'
]

{ #category : 'tests' }
JsonnetStaticCheckTest >> testNestingLimit [
	"A source nested too deep is refused, and does not exhaust the memory."

	self assertCorrect: (String new: 100 withAll: $[) , (String new: 100 withAll: $]).
	self should: [ self assertCorrect: (String new: 5000 withAll: $[) ] raise: JsonnetStaticError
]

{ #category : 'tests' }
JsonnetStaticCheckTest >> testSelfOutsideOfAnObject [

	self assert: 'self.a' reports: '1:1-5: Can''t use self outside of an object.'
]

{ #category : 'tests' }
JsonnetStaticCheckTest >> testSuperOutsideOfAnObject [

	self assert: 'super.a' reports: '1:1-6: Can''t use super outside of an object.'.
	self assert: '"a" in super' reports: '1:1-13: Can''t use super outside of an object.'
]

{ #category : 'tests' }
JsonnetStaticCheckTest >> testUnfinishedSource [

	self assert: '{ a: ' reports: '1:6: unexpected end of file.'
]

{ #category : 'tests' }
JsonnetStaticCheckTest >> testUnknownVariable [

	self assert: 'local x = 1; y' reports: '1:14: Unknown variable: y'.
	self assert: '[x for x in [x]]' reports: '1:14: Unknown variable: x'
]

{ #category : 'tests' }
JsonnetStaticCheckTest >> testWrongEscape [

	self should: [ self assertCorrect: '"\q"' ] raise: JsonnetStaticError
]
