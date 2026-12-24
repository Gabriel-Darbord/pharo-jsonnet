"
I am an operator between two expressions: a + b. Each operator has its subclass.

	JsonnetBinaryNode classFor: '+'
"
Class {
	#name : 'JsonnetBinaryNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'left',
		'right'
	],
	#classInstVars : [
		'classes'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetBinaryNode class >> classFor: aString [

	classes ifNil: [
		classes := (self allSubclasses reject: [ :each | each hasSubclasses ]) collect: [ :each | each operator -> each ] as: Dictionary ].
	^ classes at: aString
]

{ #category : 'accessing' }
JsonnetBinaryNode class >> operator [
	"Answer how I am written."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
JsonnetBinaryNode >> left [

	^ left
]

{ #category : 'accessing' }
JsonnetBinaryNode >> left: aNode [

	left := aNode
]

{ #category : 'enumerating' }
JsonnetBinaryNode >> replaceNodes: aBlock [

	left := aBlock value: left.
	right := aBlock value: right
]

{ #category : 'accessing' }
JsonnetBinaryNode >> right [

	^ right
]

{ #category : 'accessing' }
JsonnetBinaryNode >> right: aNode [

	right := aNode
]
