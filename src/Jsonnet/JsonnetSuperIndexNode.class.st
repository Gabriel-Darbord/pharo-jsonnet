"
I get a field from the layers under the one I am written in: super.a or super[""a""].
"
Class {
	#name : 'JsonnetSuperIndexNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'index',
		'isTail'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'resolving' }
JsonnetSuperIndexNode >> beTail [

	isTail := true
]

{ #category : 'accessing' }
JsonnetSuperIndexNode >> index [

	^ index
]

{ #category : 'accessing' }
JsonnetSuperIndexNode >> index: aNode [

	index := aNode
]

{ #category : 'initialization' }
JsonnetSuperIndexNode >> initialize [

	super initialize.
	isTail := false
]

{ #category : 'testing' }
JsonnetSuperIndexNode >> isTail [
	"Answer whether my answer is that of the function around me."

	^ isTail
]

{ #category : 'enumerating' }
JsonnetSuperIndexNode >> replaceNodes: aBlock [

	index := aBlock value: index
]

{ #category : 'resolving' }
JsonnetSuperIndexNode >> resolveIn: aStaticScope [

	aStaticScope isInObject ifFalse: [ self fail: 'Can''t use super outside of an object.' ].
	^ super resolveIn: aStaticScope
]
