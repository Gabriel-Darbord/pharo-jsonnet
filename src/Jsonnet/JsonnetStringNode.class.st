"
I am a string as it is written, with its escapes. My kind is that of its token.
"
Class {
	#name : 'JsonnetStringNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'text',
		'kind'
	],
	#category : 'Jsonnet-Syntax',
	#package : 'Jsonnet',
	#tag : 'Syntax'
}

{ #category : 'accessing' }
JsonnetStringNode >> contents [
	"Answer the string I stand for. Only a string between single or double quotes without an @ has escapes."

	^ (#( #STRING_DOUBLE #STRING_SINGLE ) includes: kind)
		  ifTrue: [ JsonnetText unescape: text at: location ]
		  ifFalse: [ text ]
]

{ #category : 'desugaring' }
JsonnetStringNode >> desugaredInObject: aBoolean [

	^ (JsonnetLiteralNode at: location)
		  value: self contents;
		  yourself
]

{ #category : 'testing' }
JsonnetStringNode >> isStringLiteral [

	^ true
]

{ #category : 'accessing' }
JsonnetStringNode >> kind [

	^ kind
]

{ #category : 'accessing' }
JsonnetStringNode >> kind: aSymbol [

	kind := aSymbol
]

{ #category : 'accessing' }
JsonnetStringNode >> text [

	^ text
]

{ #category : 'accessing' }
JsonnetStringNode >> text: aString [

	text := aString
]
