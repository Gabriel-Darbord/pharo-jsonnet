"
I am what an interpreter answers for a program: the JSON that it writes, or the text of an error.

The C++ interpreter and this one must write the same text, stack trace included. go-jsonnet has other words for many errors and other positions in its traces, so I compare the reason of an error with it. `rulesForGo` says which words mean the same.

```smalltalk
(JsonnetAnswer output: '' errors: 'RUNTIME ERROR: Division by zero.') reason
```
"
Class {
	#name : 'JsonnetAnswer',
	#superclass : 'Object',
	#instVars : [
		'output',
		'errors'
	],
	#category : 'Jsonnet-Tests-Comparison',
	#package : 'Jsonnet-Tests',
	#tag : 'Comparison'
}

{ #category : 'instance creation' }
JsonnetAnswer class >> contentsOf: aFileReference [

	^ aFileReference binaryReadStreamDo: [ :stream | stream upToEnd utf8Decoded ]
]

{ #category : 'instance creation' }
JsonnetAnswer class >> fromRecord: aDictionary [

	^ self output: (aDictionary at: 'output') errors: (aDictionary at: 'errors')
]

{ #category : 'instance creation' }
JsonnetAnswer class >> output: aString errors: anotherString [

	^ self new setOutput: aString errors: anotherString
]

{ #category : 'instance creation' }
JsonnetAnswer class >> readFrom: aDirectory named: aName [
	"Read what `tools/run_reference.sh` wrote."

	^ self output: (self contentsOf: aDirectory / (aName , '.out')) errors: (self contentsOf: aDirectory / (aName , '.err'))
]

{ #category : 'accessing' }
JsonnetAnswer class >> sharedWords [
	"Answer the patterns of the messages that differ between go-jsonnet and the C++ interpreter, each with words for both. A message with no pattern must be the same text."

	^ {
		  ('[Ff]ield does not exist\: (.*)' -> 'no field {1}').
		  ('[Uu]ndefined external variable\: (.*)' -> 'no external variable {1}').
		  ('[Dd]ivision by zero\.' -> 'division by zero').
		  ('Missing argument\: (.*)' -> 'no argument for {1}').
		  ('function parameter (.*) not bound in call\.' -> 'no argument for {1}').
		  ('Index (.*) out of bounds, not within (.*)' -> 'index {1} is not within {2}').
		  ('(array|string) bounds error\: (.*) not within (.*)' -> 'index {2} is not within {3}').
		  ('Value non indexable\: \*jsonnet\.valueNull' -> 'no index in null').
		  ('can only index objects, strings, and arrays, got null\.' -> 'no index in null').
		  ('Unexpected type string, expected boolean' -> 'string instead of boolean').
		  ('unary operator ! does not operate on type string' -> 'string instead of boolean').
		  ('Unexpected type null, expected number' -> 'null instead of number').
		  ('binary operator \+ requires matching types, got number and null\.' -> 'null instead of number') }
]

{ #category : 'comparing' }
JsonnetAnswer >> = anObject [

	^ self species = anObject species and: [ output = anObject output and: [ errors = anObject errors ] ]
]

{ #category : 'comparing' }
JsonnetAnswer >> agreesWith: anAnswer [
	"Answer whether both have the same JSON, or an error for the same reason."

	^ output = anAnswer output and: [ self reason = anAnswer reason ]
]

{ #category : 'converting' }
JsonnetAnswer >> asRecord [

	^ OrderedDictionary new
		  at: 'output' put: output;
		  at: 'errors' put: errors;
		  yourself
]

{ #category : 'accessing' }
JsonnetAnswer >> errors [

	^ errors
]

{ #category : 'comparing' }
JsonnetAnswer >> hash [

	^ output hash bitXor: errors hash
]

{ #category : 'testing' }
JsonnetAnswer >> isError [

	^ errors isNotEmpty
]

{ #category : 'accessing' }
JsonnetAnswer >> output [

	^ output
]

{ #category : 'printing' }
JsonnetAnswer >> printOn: aStream [

	aStream << output << errors
]

{ #category : 'comparing' }
JsonnetAnswer >> reason [
	"Answer the message of the error, in the words that all implementations share here, or nil."

	| message |
	self isError ifFalse: [ ^ nil ].
	message := errors lines first withoutPrefix: 'RUNTIME ERROR: '.
	self class sharedWords do: [ :rule |
			| matcher |
			matcher := rule key asRegex.
			(matcher matches: message) ifTrue: [
				^ rule value format: ((2 to: matcher subexpressionCount) collect: [ :index | matcher subexpression: index ]) ] ].
	^ message
]

{ #category : 'initialization' }
JsonnetAnswer >> setOutput: aString errors: anotherString [

	output := aString trimRight.
	errors := anotherString trimRight
]

{ #category : 'evaluating' }
JsonnetAnswer >> value [
	"Answer the value of the JSON."

	^ STONJSON fromString: output
]
