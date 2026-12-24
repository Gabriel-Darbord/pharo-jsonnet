"
I am an array comprehension: [x + y for x in a if x > 1 for y in b]. My clauses are JsonnetForClause and JsonnetIfClause instances; the first one is a for.
"
Class {
	#name : 'JsonnetArrayComprehensionNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'body',
		'clauses'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'testing' }
JsonnetArrayComprehensionNode >> areConditionsAfter: index [
	"Answer whether the clause at index is the last for, and conditions follow it."

	^ index < clauses size and: [
		  (clauses at: index) isFor and: [ (clauses allButFirst: index) noneSatisfy: [ :each | each isFor ] ] ]
]

{ #category : 'evaluating' }
JsonnetArrayComprehensionNode >> arrayOf: aNode in: aScope frame: aFrame [
	"Answer the array that a clause goes through. The language defines a comprehension by functions that first compare the type of this value, which an error in it shows."

	| frame array |
	frame := aFrame callAt: location context: aFrame machine equality from: aScope.
	array := (aNode thunkNamed: 'a' in: aScope) valueAt: location in: aScope frame: frame.
	array jsonnetType == #array ifFalse: [ aFrame fail: 'In comprehension, can only iterate over array.' at: location ].
	^ array
]

{ #category : 'accessing' }
JsonnetArrayComprehensionNode >> body [

	^ body
]

{ #category : 'accessing' }
JsonnetArrayComprehensionNode >> body: aNode [

	body := aNode
]

{ #category : 'accessing' }
JsonnetArrayComprehensionNode >> clauses [

	^ clauses
]

{ #category : 'accessing' }
JsonnetArrayComprehensionNode >> clauses: aCollection [

	clauses := aCollection
]

{ #category : 'evaluating' }
JsonnetArrayComprehensionNode >> collectFrom: index in: aScope frame: aFrame on: aStream [
	"Go through the clauses from the one at index, and add an element for each scope that the last one gives."

	index > clauses size ifTrue: [
			aFrame machine countElements: 1 at: location in: aFrame.
			^ aStream nextPut: (body thunkNamed: JsonnetThunk elementName in: aScope) ].
	(self areConditionsAfter: index) ifTrue: [
			^ self
				  filterFrom: index
				  in: aScope
				  frame: aFrame
				  on: aStream ].
	(clauses at: index)
		scopesIn: aScope
		of: self
		frame: aFrame
		do: [ :scope |
				self
					collectFrom: index + 1
					in: scope
					frame: aFrame
					on: aStream ]
]

{ #category : 'desugaring' }
JsonnetArrayComprehensionNode >> desugaredInObject: aBoolean [
	"The body may use $ where the clauses may not, as in the reference implementation: outside of an object, $ is then an unknown variable."

	clauses do: [ :clause | clause replaceNodes: [ :each | each desugaredInObject: aBoolean ] ].
	body := body desugaredInObject: true
]

{ #category : 'evaluating' }
JsonnetArrayComprehensionNode >> evaluateIn: aScope frame: aFrame [

	^ Array streamContents: [ :stream |
			  self
				  collectFrom: 1
				  in: aScope
				  frame: aFrame
				  on: stream ]
]

{ #category : 'evaluating' }
JsonnetArrayComprehensionNode >> filterFrom: index in: aScope frame: aFrame on: aStream [
	"Do the same for the last for. A turn that comes after an added element has a frame of its own, as in the reference implementation."

	| frame turnFrame |
	frame := aFrame.
	(clauses at: index)
		scopesIn: aScope
		of: self
		frame: aFrame
		do: [ :scope |
				| size |
				size := aStream position.
				self
					collectFrom: index + 1
					in: scope
					frame: frame
					on: aStream.
				frame := aStream position = size
					         ifTrue: [ aFrame ]
					         ifFalse: [ turnFrame ifNil: [ turnFrame := self turnFrameOn: aFrame from: aScope ] ] ]
]

{ #category : 'accessing' }
JsonnetArrayComprehensionNode >> freeNames [

	| names |
	names := body freeNames.
	clauses reverseDo: [ :each | each addFreeNamesTo: names ].
	^ names
]

{ #category : 'enumerating' }
JsonnetArrayComprehensionNode >> replaceNodes: aBlock [

	clauses do: [ :each | each replaceNodes: aBlock ].
	body := aBlock value: body
]

{ #category : 'resolving' }
JsonnetArrayComprehensionNode >> resolveIn: aStaticScope [

	| scope |
	scope := aStaticScope.
	clauses do: [ :clause |
			clause replaceNodes: [ :each | each resolveIn: scope ].
			scope := clause scopeAfter: scope ].
	body := body resolveIn: scope
]

{ #category : 'evaluating' }
JsonnetArrayComprehensionNode >> turnFrameOn: aFrame from: aScope [
	"The reference implementation finds the name of the function only when the comprehension has a single for."

	| name |
	name := self variableNames size = 1
		        ifTrue: [ '$aux_0' ]
		        ifFalse: [ 'anonymous' ].
	^ aFrame callAt: body location context: (JsonnetComprehensionTurn named: name in: aFrame) from: aScope
]

{ #category : 'accessing' }
JsonnetArrayComprehensionNode >> variableNames [

	^ clauses select: [ :each | each isFor ] thenCollect: [ :each | each name ]
]
