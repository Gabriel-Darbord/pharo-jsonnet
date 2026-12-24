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
JsonnetLimits >> characters: aCollection [

	characters := aCollection
]

{ #category : 'accessing' }
JsonnetLimits >> elements [

	^ elements
]

{ #category : 'accessing' }
JsonnetLimits >> elements: aCollection [

	elements := aCollection
]

{ #category : 'accessing' }
JsonnetLimits >> importedBytes [

	^ importedBytes
]

{ #category : 'accessing' }
JsonnetLimits >> importedBytes: aCollection [

	importedBytes := aCollection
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
JsonnetLimits >> output: aNode [

	output := aNode
]

{ #category : 'accessing' }
JsonnetLimits >> stack [

	^ stack
]

{ #category : 'accessing' }
JsonnetLimits >> stack: aNode [

	stack := aNode
]

{ #category : 'accessing' }
JsonnetLimits >> steps [

	^ steps
]

{ #category : 'accessing' }
JsonnetLimits >> steps: aCollection [

	steps := aCollection
]
