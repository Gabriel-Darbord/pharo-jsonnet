"
I hold the variables of one scope while a program runs: the parameters of a call, the names of a local, or the locals of an object. Each of my cells is a JsonnetThunk.

What is defined in me keeps me alive, and I know the scope around me, so a function sees the variables of the place where it was written.

My object is what self means here. My layer is the index of the layer of that object that the code belongs to: super starts to look at the next one.
"
Class {
	#name : 'JsonnetScope',
	#superclass : 'Object',
	#type : 'variable',
	#instVars : [
		'parent',
		'names',
		'object',
		'layer'
	],
	#category : 'Jsonnet-Running',
	#package : 'Jsonnet',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JsonnetScope class >> parent: aScope names: anArray [
	"Answer a scope with an empty cell for each name."

	^ (self basicNew: anArray size) setParent: aScope names: anArray
]

{ #category : 'instance creation' }
JsonnetScope class >> root [
	"Answer the scope of a whole file."

	^ self parent: nil names: #(  )
]

{ #category : 'initialization' }
JsonnetScope >> bind: bindings [
	"Fill my cells. Every binding sees all of them."

	bindings withIndexDo: [ :each :index | self at: index put: (each expression thunkNamed: each name in: self) ]
]

{ #category : 'accessing' }
JsonnetScope >> cellNamed: aString [
	"Answer the cell of a variable that is seen here, or nil."

	| index |
	index := names indexOf: aString.
	index > 0 ifTrue: [ ^ self at: index ].
	^ parent ifNotNil: [ parent cellNamed: aString ]
]

{ #category : 'accessing' }
JsonnetScope >> layer [

	^ layer
]

{ #category : 'accessing' }
JsonnetScope >> names [

	^ names
]

{ #category : 'enumerating' }
JsonnetScope >> namesAndCellsDo: aBlock [

	names withIndexDo: [ :each :index | aBlock value: each value: (self at: index) ]
]

{ #category : 'accessing' }
JsonnetScope >> object [
	"Answer what self is here, or nil."

	^ object
]

{ #category : 'accessing' }
JsonnetScope >> parent [

	^ parent
]

{ #category : 'initialization' }
JsonnetScope >> setObject: anObject layer: anIndex [

	object := anObject.
	layer := anIndex
]

{ #category : 'initialization' }
JsonnetScope >> setParent: aScope names: anArray [

	parent := aScope.
	names := anArray.
	aScope ifNil: [ ^ self ].
	object := aScope object.
	layer := aScope layer
]
