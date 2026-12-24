"
I am a program that was read and checked: its syntax is right, its variables exist, and self, super and $ stand where they mean something.

```smalltalk
JsonnetProgram fromSource: '{ a: 1, b: self.a }' named: 'a.jsonnet'
```

Running me changes nothing in me, so any number of runs can share me. My name is the file name that the locations of errors have, and imports are relative to its directory.
"
Class {
	#name : 'JsonnetProgram',
	#superclass : 'Object',
	#instVars : [
		'name',
		'root'
	],
	#category : 'Jsonnet-Running',
	#package : 'Jsonnet',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JsonnetProgram class >> fromBytes: aByteArray named: aFileName [
	"Answer the program in aByteArray, which is UTF-8. The columns of its locations count bytes, as in the reference implementation."

	^ self new
		  name: aFileName;
		  root: (((JsonnetParser parseBytes: aByteArray file: aFileName) desugaredInObject: false) resolveIn: JsonnetStaticScope new);
		  yourself
]

{ #category : 'instance creation' }
JsonnetProgram class >> fromSource: aString named: aFileName [
	"Answer the program written in aString, or signal a JsonnetStaticError. A string in Pharo can have any line ends, and Jsonnet knows only one: a string from a method would else be a single line."

	^ self fromBytes: (JsonnetText encode: aString withUnixLineEndings) named: aFileName
]

{ #category : 'accessing' }
JsonnetProgram >> name [

	^ name
]

{ #category : 'accessing' }
JsonnetProgram >> name: aString [

	name := aString
]

{ #category : 'accessing' }
JsonnetProgram >> root [

	^ root
]

{ #category : 'accessing' }
JsonnetProgram >> root: aNode [

	root := aNode
]
