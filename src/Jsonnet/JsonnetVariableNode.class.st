"
I am the use of a variable: x. Once resolved, I know how many scopes outwards the variable is, and its index in that scope.
"
Class {
	#name : 'JsonnetVariableNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'name',
		'depth',
		'index',
		'isTail'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'instance creation' }
JsonnetVariableNode class >> named: aString [
	"Answer the use of a variable that desugaring introduced."

	^ self new
		  name: aString;
		  yourself
]

{ #category : 'resolving' }
JsonnetVariableNode >> beTail [

	isTail := true
]

{ #category : 'accessing' }
JsonnetVariableNode >> depth [

	^ depth
]

{ #category : 'instance creation' }
JsonnetVariableNode >> foundAtDepth: aNumber index: anIndex [

	depth := aNumber.
	index := anIndex
]

{ #category : 'accessing' }
JsonnetVariableNode >> freeNames [

	^ Set with: name
]

{ #category : 'accessing' }
JsonnetVariableNode >> index [

	^ index
]

{ #category : 'initialization' }
JsonnetVariableNode >> initialize [

	super initialize.
	isTail := false
]

{ #category : 'testing' }
JsonnetVariableNode >> isTail [
	"Answer whether my answer is that of the function around me."

	^ isTail
]

{ #category : 'testing' }
JsonnetVariableNode >> isVariable [

	^ true
]

{ #category : 'accessing' }
JsonnetVariableNode >> name [

	^ name
]

{ #category : 'accessing' }
JsonnetVariableNode >> name: aString [

	name := aString
]

{ #category : 'resolving' }
JsonnetVariableNode >> resolveIn: aStaticScope [

	^ aStaticScope resolve: self ifAbsent: [
			  name = 'std' ifFalse: [ self fail: 'Unknown variable: ' , name ].
			  JsonnetStandardNode at: location ]
]
