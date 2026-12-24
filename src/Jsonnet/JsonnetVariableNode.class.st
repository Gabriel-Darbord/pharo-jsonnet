"
I am the use of a variable: x. Once resolved, I know how many scopes outwards the variable is, and its index in that scope.
"
Class {
	#name : 'JsonnetVariableNode',
	#superclass : 'JsonnetEnteringNode',
	#instVars : [
		'name',
		'depth',
		'index'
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

{ #category : 'accessing' }
JsonnetVariableNode >> depth [

	^ depth
]

{ #category : 'evaluating' }
JsonnetVariableNode >> evaluateIn: aScope frame: aFrame [

	| scope thunk |
	scope := aScope.
	1 to: depth do: [ :each | scope := scope parent ].
	thunk := scope at: index.
	thunk isEvaluated ifTrue: [ ^ thunk value ].
	^ thunk valueOn: (self frameFor: thunk in: aScope on: aFrame)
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
