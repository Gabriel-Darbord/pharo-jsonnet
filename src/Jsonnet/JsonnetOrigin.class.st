"
I say where a field of an object comes from: the place in the program, and the layer of the object that has it. Layer 1 is the one on top.

A field that is written in more than one layer has more than one origin. The first one gives the value. The others are overridden, but `super` can still ask for them, and `+:` adds to them.

```smalltalk
((JsonnetInterpreter new run: '{ a: 1 } + { a: 2 }') root originsOf: 'a') first location
```

I am made from what the object knows already, so nothing is evaluated.
"
Class {
	#name : 'JsonnetOrigin',
	#superclass : 'Object',
	#instVars : [
		'name',
		'location',
		'visibility',
		'isAdditive',
		'layer',
		'isEvaluated'
	],
	#category : 'Jsonnet-Values',
	#package : 'Jsonnet',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JsonnetOrigin class >> location: aLocation visibility: aSymbol isAdditive: aBoolean [

	^ self new
		  location: aLocation visibility: aSymbol isAdditive: aBoolean;
		  yourself
]

{ #category : 'accessing' }
JsonnetOrigin class >> separators [
	"Answer how a program writes each visibility."

	^ { (#inherited -> ':'). (#hidden -> '::'). (#visible -> ':::') } asDictionary
]

{ #category : 'accessing' }
JsonnetOrigin >> isAdditive [

	^ isAdditive
]

{ #category : 'accessing' }
JsonnetOrigin >> isEvaluated [

	^ isEvaluated
]

{ #category : 'accessing' }
JsonnetOrigin >> layer [

	^ layer
]

{ #category : 'accessing' }
JsonnetOrigin >> location [

	^ location
]

{ #category : 'initialization' }
JsonnetOrigin >> location: aLocation visibility: aSymbol isAdditive: aBoolean [

	location := aLocation.
	visibility := aSymbol.
	isAdditive := aBoolean
]

{ #category : 'accessing' }
JsonnetOrigin >> name [

	^ name
]

{ #category : 'initialization' }
JsonnetOrigin >> name: aString layer: aNumber isEvaluated: aBoolean [

	name := aString.
	layer := aNumber.
	isEvaluated := aBoolean
]

{ #category : 'printing' }
JsonnetOrigin >> printOn: aStream [

	aStream
		<< name;
		<< self separator;
		<< ' at ';
		print: location
]

{ #category : 'accessing' }
JsonnetOrigin >> separator [
	"Answer what the program wrote after the name, such as `+::`."

	| colons |
	colons := self class separators at: visibility.
	^ isAdditive
		  ifTrue: [ '+' , colons ]
		  ifFalse: [ colons ]
]

{ #category : 'accessing' }
JsonnetOrigin >> visibility [

	^ visibility
]
