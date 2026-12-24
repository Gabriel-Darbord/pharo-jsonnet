"
I am a field of an object as it is written: a: 1, a+: 1, [""a"" + b]:: 1. My name is an expression.
"
Class {
	#name : 'JsonnetFieldMember',
	#superclass : 'JsonnetMember',
	#instVars : [
		'name',
		'visibility',
		'isAdditive',
		'isComputed'
	],
	#category : 'Jsonnet-Syntax',
	#package : 'Jsonnet',
	#tag : 'Syntax'
}

{ #category : 'desugaring' }
JsonnetFieldMember >> fieldAt: aLocation inObject: aBoolean [
	"Answer the field that is evaluated, for an object at aLocation. My name belongs to what is around the object, my body to the object."

	^ (isAdditive
		   ifTrue: [
				   JsonnetAdditiveField new
					   location: aLocation;
					   yourself ]
		   ifFalse: [ JsonnetField new ])
		  name: (name desugaredInObject: aBoolean);
		  visibility: visibility;
		  body: (body desugaredInObject: true);
		  yourself
]

{ #category : 'accessing' }
JsonnetFieldMember >> isAdditive [

	^ isAdditive
]

{ #category : 'accessing' }
JsonnetFieldMember >> isAdditive: aBoolean [

	isAdditive := aBoolean
]

{ #category : 'accessing' }
JsonnetFieldMember >> isComputed [

	^ isComputed
]

{ #category : 'accessing' }
JsonnetFieldMember >> isComputed: aBoolean [

	isComputed := aBoolean
]

{ #category : 'testing' }
JsonnetFieldMember >> isField [

	^ true
]

{ #category : 'accessing' }
JsonnetFieldMember >> name [

	^ name
]

{ #category : 'accessing' }
JsonnetFieldMember >> name: aString [

	name := aString
]

{ #category : 'accessing' }
JsonnetFieldMember >> visibility [

	^ visibility
]

{ #category : 'accessing' }
JsonnetFieldMember >> visibility: aSymbol [

	visibility := aSymbol
]
