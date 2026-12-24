"
I am an object that extends the expression before it: a { b: 1 }. Desugaring makes it a + { b: 1 }.
"
Class {
	#name : 'JsonnetExtensionNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'left',
		'right'
	],
	#category : 'Jsonnet-Syntax',
	#package : 'Jsonnet',
	#tag : 'Syntax'
}

{ #category : 'desugaring' }
JsonnetExtensionNode >> desugaredInObject: aBoolean [
	"a { b: 1 } is a + { b: 1 }."

	super desugaredInObject: aBoolean.
	^ (JsonnetAdditionNode at: location)
		  left: left;
		  right: right;
		  yourself
]

{ #category : 'accessing' }
JsonnetExtensionNode >> left [

	^ left
]

{ #category : 'accessing' }
JsonnetExtensionNode >> left: aNode [

	left := aNode
]

{ #category : 'enumerating' }
JsonnetExtensionNode >> replaceNodes: aBlock [

	left := aBlock value: left.
	right := aBlock value: right
]

{ #category : 'accessing' }
JsonnetExtensionNode >> right [

	^ right
]

{ #category : 'accessing' }
JsonnetExtensionNode >> right: aNode [

	right := aNode
]
