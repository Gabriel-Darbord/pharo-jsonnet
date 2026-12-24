"
I am a value that the caller gives to a program, as an external variable or a top-level argument. My text is the value itself, or a program that computes it.
"
Class {
	#name : 'JsonnetInput',
	#superclass : 'Object',
	#instVars : [
		'text'
	],
	#category : 'Jsonnet-Running',
	#package : 'Jsonnet',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JsonnetInput class >> on: aString [

	^ self new
		  text: aString;
		  yourself
]

{ #category : 'evaluating' }
JsonnetInput >> nodeForFile: aString [
	"Answer the expression for my value. aString is the name of the file that an error in it is reported in."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
JsonnetInput >> text [

	^ text
]

{ #category : 'accessing' }
JsonnetInput >> text: aString [

	text := aString
]
