"
I am one run of a program. Everything that a run changes is in me or belongs to me, so two runs share nothing but the program.
"
Class {
	#name : 'JsonnetMachine',
	#superclass : 'Object',
	#instVars : [
		'limits',
		'steps',
		'pendingCall',
		'libraries',
		'equality',
		'comparisons',
		'elements',
		'characters',
		'importer',
		'externalVariables',
		'externalValues',
		'traceLines',
		'traceBlock'
	],
	#category : 'Jsonnet-Running',
	#package : 'Jsonnet',
	#tag : 'Running'
}

{ #category : 'private' }
JsonnetMachine >> callWith: arguments [
	"Answer the call of the function that a program answered."

	^ (JsonnetCallNode at: (JsonnetLocation named: 'Top-level function'))
		  arguments: arguments;
		  isTailStrict: false;
		  yourself
]

{ #category : 'limits' }
JsonnetMachine >> checkOutput: aNumber at: aLocation in: aFrame [
	"Signal a JsonnetLimitExceeded when a text with aNumber characters so far is too long."

	aNumber > limits output ifTrue: [ self exceed: 'max output size exceeded.' at: aLocation in: aFrame ]
]

{ #category : 'library' }
JsonnetMachine >> compareArrays: thunks with: aString at: aLocation in: aScope frame: aFrame [
	"Answer the answer of the function aString of the library. The first use of each one in a run is reported at the function, as in the reference implementation."

	| function location |
	location := aLocation.
	function := comparisons at: aString ifAbsentPut: [
			            | found |
			            found := self libraryFunctionNamed: aString.
			            location := found node location.
			            found ].
	^ function applyTo: thunks on: (aFrame callAt: location context: function from: aScope)
]

{ #category : 'limits' }
JsonnetMachine >> countCharacters: aNumber at: aLocation in: aFrame [
	"Signal a JsonnetLimitExceeded when a run makes too much text."

	characters := characters + aNumber.
	characters > limits characters ifTrue: [ self exceed: 'max string characters exceeded.' at: aLocation in: aFrame ]
]

{ #category : 'limits' }
JsonnetMachine >> countElements: aNumber at: aLocation in: aFrame [
	"Signal a JsonnetLimitExceeded when a run makes too many elements of arrays. A function that knows the size asks before it makes the array."

	elements := elements + aNumber.
	elements > limits elements ifTrue: [ self exceed: 'max array elements exceeded.' at: aLocation in: aFrame ]
]

{ #category : 'limits' }
JsonnetMachine >> countStepAt: aLocation in: aFrame [
	"Signal a JsonnetLimitExceeded when a run takes too long. A call, a delayed value and one turn of a comprehension are a step."

	steps := steps + 1.
	steps > limits steps ifTrue: [ self exceed: 'max evaluation steps exceeded.' at: aLocation in: aFrame ]
]

{ #category : 'limits' }
JsonnetMachine >> enterAt: aLocation in: aFrame [
	"Signal a JsonnetLimitExceeded when aFrame cannot start another evaluation."

	aFrame depth >= limits frames ifTrue: [ self exceed: 'max stack frames exceeded.' at: aLocation in: aFrame ].
	self countStepAt: aLocation in: aFrame
]

{ #category : 'library' }
JsonnetMachine >> equality [
	"Answer the function std.equals."

	^ equality ifNil: [ equality := self libraryFunctionNamed: 'equals' ]
]

{ #category : 'limits' }
JsonnetMachine >> exceed: aString at: aLocation in: aFrame [

	JsonnetLimitExceeded signal: aString trace: (aFrame traceFrom: aLocation)
]

{ #category : 'accessing' }
JsonnetMachine >> externalVariable: aString frame: aFrame ifAbsent: aBlock [
	"Answer the value of an external variable. It is evaluated once in a run. Its evaluation has no line of its own in a trace, as in the reference implementation."

	| input thunk |
	externalValues at: aString ifPresent: [ :found |
			found isEvaluated ifFalse: [ self exceed: 'max stack frames exceeded.' at: aFrame location in: aFrame ].
			^ found value ].
	input := externalVariables at: aString ifAbsent: [ ^ aBlock value ].
	thunk := JsonnetThunk named: nil body: (input nodeForFile: ('<extvar:{1}>' format: { aString })) scope: JsonnetScope root.
	externalValues at: aString put: thunk.
	^ [ thunk valueOn: aFrame ] ifCurtailed: [ externalValues removeKey: aString ]
]

{ #category : 'accessing' }
JsonnetMachine >> externalVariables: aDictionary [

	externalVariables := aDictionary
]

{ #category : 'accessing' }
JsonnetMachine >> importer [

	^ importer
]

{ #category : 'accessing' }
JsonnetMachine >> importer: anImporter [

	importer := anImporter
]

{ #category : 'initialization' }
JsonnetMachine >> initialize [

	super initialize.
	limits := JsonnetLimits new.
	steps := 0.
	elements := 0.
	characters := 0.
	libraries := Dictionary new.
	comparisons := Dictionary new.
	externalVariables := Dictionary new.
	externalValues := Dictionary new.
	traceLines := OrderedCollection new.
	traceBlock := [ :line |  ]
]

{ #category : 'library' }
JsonnetMachine >> libraryFor: aFileName [
	"Answer the object `std` as the file aFileName sees it: std.thisFile differs from file to file."

	^ libraries at: aFileName ifAbsentPut: [ JsonnetStandardLibrary objectFor: aFileName ]
]

{ #category : 'library' }
JsonnetMachine >> libraryFunctionNamed: aString [

	^ (self libraryFor: JsonnetStandardLibrary fileName)
		  valueOf: aString
		  at: JsonnetLocation unset
		  in: nil
		  frame: (JsonnetFrame on: self)
]

{ #category : 'accessing' }
JsonnetMachine >> limits [

	^ limits
]

{ #category : 'accessing' }
JsonnetMachine >> limits: aJsonnetLimits [

	limits := aJsonnetLimits
]

{ #category : 'tail calls' }
JsonnetMachine >> pendingCall: aTailCall [

	pendingCall := aTailCall
]

{ #category : 'running' }
JsonnetMachine >> rootFrame [

	^ JsonnetFrame on: self
]

{ #category : 'running' }
JsonnetMachine >> run: aProgram with: arguments [
	"Answer the value of aProgram, or of a call of it with arguments when it is a function. The reference implementation evaluates the program inside the arguments of two functions of the library, which ask whether it is a function. The unnamed thunks below stand for them: a trace shows nothing for the program, and the stack limit counts the same frames."

	| unset argument thunk scope frame value |
	unset := JsonnetLocation unset.
	argument := JsonnetThunk named: nil value: nil.
	thunk := JsonnetThunk named: 'top_level' body: aProgram root scope: JsonnetScope root.
	scope := JsonnetScope parent: nil names: #( 'top_level' ).
	scope at: 1 put: thunk.
	frame := (self rootFrame callAt: unset context: argument from: nil) callAt: unset context: argument from: nil.
	value := thunk valueAt: unset in: scope frame: frame.
	^ value jsonnetType == #function
		  ifTrue: [ value call: (self callWith: arguments) in: scope frame: self rootFrame ]
		  ifFalse: [ value ]
]

{ #category : 'accessing' }
JsonnetMachine >> steps [
	"Answer how many thunks, functions and fields I started to evaluate."

	^ steps
]

{ #category : 'tail calls' }
JsonnetMachine >> takePendingCall [
	"Answer the call that waits until the function that ends with it is gone, or nil."

	| call |
	call := pendingCall.
	pendingCall := nil.
	^ call
]

{ #category : 'tracing' }
JsonnetMachine >> trace: aString [
	"Keep a line that std.trace wrote."

	traceLines add: aString.
	traceBlock value: aString
]

{ #category : 'accessing' }
JsonnetMachine >> traceBlock: aBlock [

	traceBlock := aBlock
]

{ #category : 'tracing' }
JsonnetMachine >> traceLines [

	^ traceLines
]
