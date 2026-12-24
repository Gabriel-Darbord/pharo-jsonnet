"
I come from an object comprehension. For each field I have the element of the array that holds its variables.
"
Class {
	#name : 'JsonnetComprehensionLayer',
	#superclass : 'JsonnetLayer',
	#instVars : [
		'node',
		'scope',
		'elements'
	],
	#category : 'Jsonnet-Values',
	#package : 'Jsonnet',
	#tag : 'Values'
}

{ #category : 'accessing' }
JsonnetComprehensionLayer >> elements [

	^ elements
]

{ #category : 'accessing' }
JsonnetComprehensionLayer >> elements: aDictionary [

	elements := aDictionary
]

{ #category : 'tracing' }
JsonnetComprehensionLayer >> freeNames [

	^ node freeNames
]

{ #category : 'fields' }
JsonnetComprehensionLayer >> hasField: aString [

	^ elements includesKey: aString
]

{ #category : 'accessing' }
JsonnetComprehensionLayer >> locationOf: aString or: aLocation [

	^ node value location
]

{ #category : 'accessing' }
JsonnetComprehensionLayer >> node [

	^ node
]

{ #category : 'accessing' }
JsonnetComprehensionLayer >> node: aNode [

	node := aNode
]

{ #category : 'fields' }
JsonnetComprehensionLayer >> originOf: aString [

	^ JsonnetOrigin location: node value location visibility: #inherited isAdditive: false
]

{ #category : 'tracing' }
JsonnetComprehensionLayer >> outerScope [

	^ scope
]

{ #category : 'accessing' }
JsonnetComprehensionLayer >> scope [

	^ scope
]

{ #category : 'accessing' }
JsonnetComprehensionLayer >> scope: aScope [

	scope := aScope
]

{ #category : 'fields' }
JsonnetComprehensionLayer >> valueOf: aString in: anObject at: index frame: aFrame [

	| inner |
	inner := JsonnetScope parent: scope names: node class elementNames.
	inner setObject: anObject layer: index.
	inner at: 1 put: (elements at: aString).
	^ node value evaluateIn: inner frame: aFrame
]

{ #category : 'fields' }
JsonnetComprehensionLayer >> visibilitiesDo: aBlock [

	elements keysDo: [ :each | aBlock value: each value: #inherited ]
]
