"
I am an object comprehension: { [k]: v for k in ks }. My array has an element [k, ...] for each field, with the name first and then the variables of the comprehension. I evaluate the name and the value with that element in a scope of one cell.
"
Class {
	#name : 'JsonnetObjectComprehensionNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'fieldName',
		'value',
		'array'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetObjectComprehensionNode class >> elementName [
	"Answer the name of the variable that holds the element of a field. No program can write it."

	^ '$arr'
]

{ #category : 'accessing' }
JsonnetObjectComprehensionNode >> array [

	^ array
]

{ #category : 'accessing' }
JsonnetObjectComprehensionNode >> array: aNode [

	array := aNode
]

{ #category : 'accessing' }
JsonnetObjectComprehensionNode >> fieldName [

	^ fieldName
]

{ #category : 'accessing' }
JsonnetObjectComprehensionNode >> fieldName: aNode [

	fieldName := aNode
]

{ #category : 'accessing' }
JsonnetObjectComprehensionNode >> freeNames [

	^ super freeNames
		  remove: self class elementName;
		  yourself
]

{ #category : 'enumerating' }
JsonnetObjectComprehensionNode >> replaceNodes: aBlock [

	fieldName := aBlock value: fieldName.
	value := aBlock value: value.
	array := aBlock value: array
]

{ #category : 'resolving' }
JsonnetObjectComprehensionNode >> resolveIn: aStaticScope [

	| names |
	names := { self class elementName }.
	fieldName := fieldName resolveIn: (aStaticScope scopeWith: names).
	value := value resolveIn: (aStaticScope objectScopeWith: names).
	array := array resolveIn: aStaticScope
]

{ #category : 'accessing' }
JsonnetObjectComprehensionNode >> value [

	^ value
]

{ #category : 'accessing' }
JsonnetObjectComprehensionNode >> value: anObject [

	value := anObject
]
