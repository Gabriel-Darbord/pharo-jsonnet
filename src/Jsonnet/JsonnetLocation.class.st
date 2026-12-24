"
I say where a piece of source is: a file name and a range of lines and columns. The end column is the one after the last character. Columns count the UTF-8 bytes of a line, as both reference implementations do.

A location without a line is unset. It may still have a name, such as 'During manifestation', that a stack trace shows in the place of a file.

I print as the reference implementation prints me:

```smalltalk
(JsonnetLocation file: 'a.jsonnet' line: 1 column: 3 endLine: 1 endColumn: 9) printString ""'a.jsonnet:1:3-9'""
```
"
Class {
	#name : 'JsonnetLocation',
	#superclass : 'Object',
	#instVars : [
		'fileName',
		'line',
		'column',
		'endLine',
		'endColumn'
	],
	#classInstVars : [
		'unset'
	],
	#category : 'Jsonnet-Reading',
	#package : 'Jsonnet',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
JsonnetLocation class >> file: aFileName line: aLine column: aColumn endLine: anEndLine endColumn: anEndColumn [

	^ self new
		  setFile: aFileName
		  line: aLine
		  column: aColumn
		  endLine: anEndLine
		  endColumn: anEndColumn;
		  yourself
]

{ #category : 'instance creation' }
JsonnetLocation class >> named: aString [
	"Answer an unset location that prints as aString."

	^ self
		  file: aString
		  line: 0
		  column: 0
		  endLine: 0
		  endColumn: 0
]

{ #category : 'instance creation' }
JsonnetLocation class >> unset [
	"Answer the location of what stands nowhere in a source. A trace leaves it out."

	^ unset ifNil: [ unset := self new ]
]

{ #category : 'comparing' }
JsonnetLocation >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	^ self species = anObject species and: [
			  fileName = anObject fileName and: [
				  line = anObject line and: [
					  column = anObject column and: [ endLine = anObject endLine and: [ endColumn = anObject endColumn ] ] ] ] ]
]

{ #category : 'accessing' }
JsonnetLocation >> column [

	^ column
]

{ #category : 'accessing' }
JsonnetLocation >> endColumn [

	^ endColumn
]

{ #category : 'accessing' }
JsonnetLocation >> endLine [

	^ endLine
]

{ #category : 'accessing' }
JsonnetLocation >> fileName [

	^ fileName
]

{ #category : 'comparing' }
JsonnetLocation >> hash [

	^ (fileName hash bitXor: line hash) bitXor: column hash
]

{ #category : 'initialization' }
JsonnetLocation >> initialize [

	super initialize.
	fileName := ''.
	line := column := endLine := endColumn := 0
]

{ #category : 'testing' }
JsonnetLocation >> isSet [

	^ line > 0
]

{ #category : 'testing' }
JsonnetLocation >> isShown [
	"Answer whether a trace has a line for me."

	^ self isSet or: [ fileName isNotEmpty ]
]

{ #category : 'accessing' }
JsonnetLocation >> line [

	^ line
]

{ #category : 'printing' }
JsonnetLocation >> printOn: aStream [

	aStream nextPutAll: fileName.
	self isSet ifFalse: [ ^ self ].
	fileName ifNotEmpty: [ aStream nextPut: $: ].
	line = endLine ifFalse: [
		^ aStream << '(' << line asString << ':' << column asString << ')-(' << endLine asString << ':' << endColumn asString << ')' ].
	aStream << line asString << ':' << column asString.
	column = (endColumn - 1) ifFalse: [ aStream << '-' << endColumn asString ]
]

{ #category : 'initialization' }
JsonnetLocation >> setFile: aFileName line: aLine column: aColumn endLine: anEndLine endColumn: anEndColumn [

	fileName := aFileName.
	line := aLine.
	column := aColumn.
	endLine := anEndLine.
	endColumn := anEndColumn
]

{ #category : 'converting' }
JsonnetLocation >> to: aLocation [
	"Answer the range from my start to the end of aLocation."

	^ self class
		  file: fileName
		  line: line
		  column: column
		  endLine: aLocation endLine
		  endColumn: aLocation endColumn
]
