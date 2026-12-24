"
I get a field of an object, an element of an array or a character of a string: a.b, a[""b""] or a[0].
"
Class {
	#name : 'JsonnetIndexNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'target',
		'index',
		'isTail'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'resolving' }
JsonnetIndexNode >> beTail [

	isTail := true
]

{ #category : 'accessing' }
JsonnetIndexNode >> index [

	^ index
]

{ #category : 'accessing' }
JsonnetIndexNode >> index: aNode [

	index := aNode
]

{ #category : 'initialization' }
JsonnetIndexNode >> initialize [

	super initialize.
	isTail := false
]

{ #category : 'testing' }
JsonnetIndexNode >> isTail [
	"Answer whether my answer is that of the function around me."

	^ isTail
]

{ #category : 'enumerating' }
JsonnetIndexNode >> replaceNodes: aBlock [

	target := aBlock value: target.
	index := aBlock value: index
]

{ #category : 'accessing' }
JsonnetIndexNode >> target [

	^ target
]

{ #category : 'accessing' }
JsonnetIndexNode >> target: aNode [

	target := aNode
]
