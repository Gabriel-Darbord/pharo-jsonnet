"
I am the result of a run. The program was evaluated as far as its outermost value. What is in it is evaluated when I am asked for it, so an error in a field can still come then.

```smalltalk
(JsonnetInterpreter new run: '{ a: 1 }') json
```
"
Class {
	#name : 'JsonnetResult',
	#superclass : 'Object',
	#instVars : [
		'machine',
		'root'
	],
	#category : 'Jsonnet-Running',
	#package : 'Jsonnet',
	#tag : 'Running'
}

{ #category : 'converting' }
JsonnetResult >> documents [
	"Answer a JSON text for each element of the array."

	^ self documentsCollect: [ :value :location :frame | self jsonOf: value at: location frame: frame ]
]

{ #category : 'private' }
JsonnetResult >> documentsCollect: aBlock [
	"aBlock takes a value, its location and its frame."

	| frame |
	frame := machine rootFrame.
	root jsonnetType == #array ifFalse: [
			frame
				fail:
					('stream mode: top-level object was a {1}, should be an array whose elements hold the JSON for each document in the stream.'
						 format: { root jsonnetType })
				at: self location ].
	^ root collect: [ :each |
			  | elementFrame |
			  elementFrame := frame callAt: self location context: each from: nil.
			  aBlock value: (each valueOn: elementFrame) value: (each locationOr: self location) value: elementFrame ]
]

{ #category : 'converting' }
JsonnetResult >> files [
	"Answer an OrderedDictionary with a JSON text for each visible field of the object. The program chose the names: check them before you use one as a path."

	^ self filesCollect: [ :value :location :frame | self jsonOf: value at: location frame: frame ]
]

{ #category : 'private' }
JsonnetResult >> filesCollect: aBlock [
	"aBlock takes a value, its location and its frame."

	| frame files |
	frame := machine rootFrame.
	root jsonnetType == #object ifFalse: [
			frame
				fail:
					('multi mode: top-level object was a {1}, should be an object whose keys are filenames and values hold the JSON for that file.'
						 format: { root jsonnetType })
				at: self location ].
	root checkAssertionsAt: self location in: nil frame: frame.
	files := OrderedDictionary new.
	(root fieldNamesWithHidden: false) do: [ :name |
			root
				valueOf: name
				at: self location
				in: nil
				frame: frame
				do: [ :value :location :fieldFrame | files at: name put: (aBlock value: value value: location value: fieldFrame) ] ].
	^ files
]

{ #category : 'measuring' }
JsonnetResult >> importCount [
	"Answer how many files were read so far."

	^ machine importer readCount
]

{ #category : 'measuring' }
JsonnetResult >> importedBytes [

	^ machine importer byteCount
]

{ #category : 'converting' }
JsonnetResult >> json [
	"Answer the JSON text, in the layout of the reference implementation."

	^ self jsonOf: root at: self location frame: machine rootFrame
]

{ #category : 'private' }
JsonnetResult >> jsonOf: aValue at: aLocation frame: aFrame [

	^ JsonnetJSONWriter
		  stringOf: aValue
		  isMultiline: true
		  at: aLocation
		  frame: aFrame
]

{ #category : 'private' }
JsonnetResult >> location [

	^ JsonnetLocation named: 'During manifestation'
]

{ #category : 'accessing' }
JsonnetResult >> machine [

	^ machine
]

{ #category : 'accessing' }
JsonnetResult >> machine: aMachine [

	machine := aMachine
]

{ #category : 'accessing' }
JsonnetResult >> root [
	"Answer the outermost value as the interpreter has it, with the fields that nothing needed yet still to evaluate."

	^ root
]

{ #category : 'accessing' }
JsonnetResult >> root: aValue [

	root := aValue
]

{ #category : 'measuring' }
JsonnetResult >> steps [
	"Answer how many thunks, functions and fields were evaluated so far."

	^ machine steps
]

{ #category : 'converting' }
JsonnetResult >> string [
	"Answer the value, which must be a string, as it is."

	^ self stringOf: root at: self location frame: machine rootFrame
]

{ #category : 'converting' }
JsonnetResult >> stringDocuments [
	"The same, for an array of strings, which are answered as they are."

	^ self documentsCollect: [ :value :location :frame | self stringOf: value at: location frame: frame ]
]

{ #category : 'converting' }
JsonnetResult >> stringFiles [
	"The same, for an object whose fields are strings, which are answered as they are."

	^ self filesCollect: [ :value :location :frame | self stringOf: value at: location frame: frame ]
]

{ #category : 'private' }
JsonnetResult >> stringOf: aValue at: aLocation frame: aFrame [

	aValue jsonnetType == #string ifFalse: [ aFrame fail: 'expected string result, got: ' , aValue jsonnetType at: aLocation ].
	^ aValue
]

{ #category : 'accessing' }
JsonnetResult >> traceLines [
	"Answer the lines that std.trace wrote so far."

	^ machine traceLines asArray
]

{ #category : 'evaluating' }
JsonnetResult >> value [
	"Answer the ordinary Pharo value. An object is an OrderedDictionary, and a hidden field is left out."

	^ (JsonnetValueBuilder on: machine) valueOf: root at: self location frame: machine rootFrame
]
