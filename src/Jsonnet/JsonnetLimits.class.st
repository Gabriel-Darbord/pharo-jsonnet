"
I say how much a run may use. A run that needs more stops with a JsonnetLimitExceeded.
"
Class {
	#name : 'JsonnetLimits',
	#superclass : 'Object',
	#instVars : [
		'stack',
		'steps',
		'elements',
		'characters',
		'importedBytes',
		'output'
	],
	#category : 'Jsonnet-Running',
	#package : 'Jsonnet',
	#tag : 'Running'
}

{ #category : 'accessing' }
JsonnetLimits >> characters [

	^ characters
]

{ #category : 'accessing' }
JsonnetLimits >> characters: aNumber [

	characters := aNumber
]

{ #category : 'accessing' }
JsonnetLimits >> elements [

	^ elements
]

{ #category : 'accessing' }
JsonnetLimits >> elements: aNumber [

	elements := aNumber
]

{ #category : 'accessing' }
JsonnetLimits >> frames [
	"Answer how many frames the stack can have. The reference implementation puts the program into code of its own, and allows two frames more for it."

	^ stack + 2
]

{ #category : 'accessing' }
JsonnetLimits >> importedBytes [

	^ importedBytes
]

{ #category : 'accessing' }
JsonnetLimits >> importedBytes: aNumber [

	importedBytes := aNumber
]

{ #category : 'initialization' }
JsonnetLimits >> initialize [

	super initialize.
	stack := 500.
	steps := 20000000.
	elements := 10000000.
	characters := 100000000.
	importedBytes := 50000000.
	output := 50000000
]

{ #category : 'accessing' }
JsonnetLimits >> output [

	^ output
]

{ #category : 'accessing' }
JsonnetLimits >> output: aNumber [

	output := aNumber
]

{ #category : 'accessing' }
JsonnetLimits >> stack [

	^ stack
]

{ #category : 'accessing' }
JsonnetLimits >> stack: aNumber [

	stack := aNumber
]

{ #category : 'accessing' }
JsonnetLimits >> steps [

	^ steps
]

{ #category : 'accessing' }
JsonnetLimits >> steps: aNumber [

	steps := aNumber
]
