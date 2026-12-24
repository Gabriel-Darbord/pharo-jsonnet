"
I am an array: [1, x, y + 1]. Its elements are evaluated when they are needed.
"
Class {
	#name : 'JsonnetArrayNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'elements'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetArrayNode >> elements [

	^ elements
]

{ #category : 'accessing' }
JsonnetArrayNode >> elements: aCollection [

	elements := aCollection
]

{ #category : 'evaluating' }
JsonnetArrayNode >> evaluateIn: aScope frame: aFrame [

	^ elements collect: [ :each | each thunkNamed: JsonnetThunk elementName in: aScope ]
]

{ #category : 'enumerating' }
JsonnetArrayNode >> replaceNodes: aBlock [

	elements := elements collect: aBlock
]
