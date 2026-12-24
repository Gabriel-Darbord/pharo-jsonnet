"
I am an object as it is written: { local a = 1, assert a > 0, b: a }. An object comprehension has clauses, and other objects have none.
"
Class {
	#name : 'JsonnetObjectLiteralNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'members',
		'clauses'
	],
	#category : 'Jsonnet-Syntax',
	#package : 'Jsonnet',
	#tag : 'Syntax'
}

{ #category : 'accessing' }
JsonnetObjectLiteralNode >> clauses [

	^ clauses
]

{ #category : 'accessing' }
JsonnetObjectLiteralNode >> clauses: aCollection [

	clauses := aCollection
]

{ #category : 'desugaring' }
JsonnetObjectLiteralNode >> comprehensionOf: aField with: bindings inObject: aBoolean [
	"{ local a = b, [k]: v for x in xs } has a field for each element of the array [[k, x] for x in xs]. The value of a field gets its x from there."

	| body names array |
	body := aField body.
	bindings ifNotEmpty: [
			body := (JsonnetLocalNode at: body location)
				        bindings: bindings;
				        body: body;
				        yourself ].
	array := (JsonnetArrayComprehensionNode at: location)
		         clauses: clauses;
		         yourself.
	names := array variableNames.
	array body: ((JsonnetArrayNode at: location)
			 elements: { aField name } , (names collect: [ :each | JsonnetVariableNode named: each ]);
			 yourself).
	^ (JsonnetObjectComprehensionNode at: location)
		  fieldName: (self elementAt: 0);
		  value: ((JsonnetLocalNode at: location)
				   bindings: (names withIndexCollect: [ :each :index |
								    JsonnetBinding new
									    name: each;
									    expression: (self elementAt: index);
									    yourself ]);
				   body: body;
				   yourself);
		  array: (array desugaredInObject: aBoolean);
		  yourself
]

{ #category : 'desugaring' }
JsonnetObjectLiteralNode >> desugaredInObject: aBoolean [

	| bindings fields |
	bindings := members select: [ :each | each isLocal ] thenCollect: [ :each | each binding ].
	aBoolean ifFalse: [ bindings := bindings copyWith: self dollarBinding ].
	fields := members select: [ :each | each isField ] thenCollect: [ :each | each fieldAt: location inObject: aBoolean ].
	^ clauses
		  ifEmpty: [
				  (JsonnetObjectNode at: location)
					  fields: fields;
					  bindings: bindings;
					  assertions: (members select: [ :each | each isAssertion ] thenCollect: [ :each | each assertion ]);
					  yourself ]
		  ifNotEmpty: [ self comprehensionOf: fields first with: bindings inObject: aBoolean ]
]

{ #category : 'desugaring' }
JsonnetObjectLiteralNode >> dollarBinding [
	"The outermost object is what $ stands for in the objects inside it."

	^ JsonnetBinding new
		  name: '$';
		  expression: JsonnetSelfNode new;
		  yourself
]

{ #category : 'desugaring' }
JsonnetObjectLiteralNode >> elementAt: anInteger [
	"Answer the expression for an element of the array that holds the name and the variables of a field."

	^ JsonnetIndexNode new
		  target: (JsonnetVariableNode named: JsonnetObjectComprehensionNode elementName);
		  index: (JsonnetLiteralNode new
				   value: anInteger asFloat;
				   yourself);
		  yourself
]

{ #category : 'accessing' }
JsonnetObjectLiteralNode >> members [

	^ members
]

{ #category : 'accessing' }
JsonnetObjectLiteralNode >> members: aCollection [

	members := aCollection
]
