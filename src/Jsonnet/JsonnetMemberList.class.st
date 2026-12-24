"
I collect the members of an object while the parser reads it, in their order.

I also keep the names of its fields and of its locals, so the parser finds a name that is there twice without a look at all the members before it.
"
Class {
	#name : 'JsonnetMemberList',
	#superclass : 'Object',
	#instVars : [
		'members',
		'fieldNames',
		'localNames'
	],
	#category : 'Jsonnet-Syntax',
	#package : 'Jsonnet',
	#tag : 'Syntax'
}

{ #category : 'adding' }
JsonnetMemberList >> add: aMember [

	members add: aMember
]

{ #category : 'private' }
JsonnetMemberList >> add: aString to: names ifPresent: aBlock [

	(names includes: aString) ifTrue: [ ^ aBlock value ].
	names add: aString
]

{ #category : 'adding' }
JsonnetMemberList >> addFieldName: aString ifPresent: aBlock [
	"Keep the name of a field, or evaluate aBlock when another field has it."

	self add: aString to: fieldNames ifPresent: aBlock
]

{ #category : 'adding' }
JsonnetMemberList >> addLocalName: aString ifPresent: aBlock [
	"Keep the name of a local, or evaluate aBlock when another local has it."

	self add: aString to: localNames ifPresent: aBlock
]

{ #category : 'initialization' }
JsonnetMemberList >> initialize [

	super initialize.
	members := OrderedCollection new.
	fieldNames := Set new.
	localNames := Set new
]

{ #category : 'accessing' }
JsonnetMemberList >> members [

	^ members asArray
]
