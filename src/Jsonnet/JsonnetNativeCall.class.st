"
I run a function of the standard library that is written in Pharo. My arguments are evaluated.

A method of mine with the pragma `<jsonnetFunction:parameters:>` is such a function. Its arguments come in the order of the pragma. A new function needs nothing else: JsonnetStandardLibrary finds it by the pragma.
"
Class {
	#name : 'JsonnetNativeCall',
	#superclass : 'Object',
	#instVars : [
		'name',
		'location',
		'frame',
		'scope'
	],
	#category : 'Jsonnet-Library',
	#package : 'Jsonnet',
	#tag : 'Library'
}

{ #category : 'evaluating' }
JsonnetNativeCall >> apply: aFunction to: thunks [

	^ aFunction applyTo: thunks on: (frame callAt: location context: aFunction from: scope)
]

{ #category : 'numbers' }
JsonnetNativeCall >> arcCosine: x [

	<jsonnetFunction: 'acos' parameters: 'x' types: 'number'>
	^ self number: (JsonnetMath arcCosine: x)
]

{ #category : 'numbers' }
JsonnetNativeCall >> arcSine: x [

	<jsonnetFunction: 'asin' parameters: 'x' types: 'number'>
	^ self number: (JsonnetMath arcSine: x)
]

{ #category : 'numbers' }
JsonnetNativeCall >> arcTangent: x [

	<jsonnetFunction: 'atan' parameters: 'x' types: 'number'>
	^ JsonnetMath arcTangent: x
]

{ #category : 'numbers' }
JsonnetNativeCall >> arcTangentOf: y over: x [

	<jsonnetFunction: 'atan2' parameters: 'y x' types: 'number number'>
	^ JsonnetMath arcTangentOf: y over: x
]

{ #category : 'answering' }
JsonnetNativeCall >> arrayOf: values [
	"Answer the array with an element for each of values, which are strings or numbers."

	self countElements: values size.
	^ values collect: [ :each | JsonnetThunk element: each ] as: Array
]

{ #category : 'strings' }
JsonnetNativeCall >> asciiLowercase: aString [

	<jsonnetFunction: 'asciiLower' parameters: 'str' types: 'string'>
	^ self string: (aString collect: [ :each |
				   (each between: $A and: $Z)
					   ifTrue: [ each asLowercase ]
					   ifFalse: [ each ] ])
]

{ #category : 'strings' }
JsonnetNativeCall >> asciiUppercase: aString [

	<jsonnetFunction: 'asciiUpper' parameters: 'str' types: 'string'>
	^ self string: (aString collect: [ :each |
				   (each between: $a and: $z)
					   ifTrue: [ each asUppercase ]
					   ifFalse: [ each ] ])
]

{ #category : 'strings' }
JsonnetNativeCall >> byteFrom: aValue at: index [

	aValue isFloat ifFalse: [ self fail: ('Element {1} of the provided array was not a number' format: { index }) ].
	((aValue between: 0.0 and: 255.0) and: [ aValue fractionPart = 0.0 ]) ifFalse: [
		self fail: ('Element {1} of the provided array was not an integer in range [0,255]' format: { index }) ].
	^ aValue truncated
]

{ #category : 'numbers' }
JsonnetNativeCall >> ceiling: x [

	<jsonnetFunction: 'ceil' parameters: 'x' types: 'number'>
	^ JsonnetMath ceiling: x
]

{ #category : 'strings' }
JsonnetNativeCall >> character: aFloat [

	<jsonnetFunction: 'char' parameters: 'n' types: 'number'>
	| code |
	code := JsonnetNumber toLong: aFloat.
	code < 0 ifTrue: [ self fail: ('codepoints must be >= 0, got {1}' format: { code }) ].
	code >= 16r110000 ifTrue: [ self fail: ('invalid unicode codepoint, got {1}' format: { code }) ].
	^ (Character value: code) asString
]

{ #category : 'strings' }
JsonnetNativeCall >> codePointOf: aString [

	<jsonnetFunction: 'codepoint' parameters: 'str' types: 'string'>
	aString size = 1 ifFalse: [ self fail: ('codepoint takes a string of length 1, got length {1}' format: { aString size }) ].
	^ aString first asInteger asFloat
]

{ #category : 'numbers' }
JsonnetNativeCall >> cosine: x [

	<jsonnetFunction: 'cos' parameters: 'x' types: 'number'>
	^ JsonnetMath cosine: x
]

{ #category : 'answering' }
JsonnetNativeCall >> countElements: aNumber [

	frame machine countElements: aNumber at: location in: frame
]

{ #category : 'strings' }
JsonnetNativeCall >> decodeUTF8: anArray [

	<jsonnetFunction: 'decodeUTF8' parameters: 'arr' types: 'array'>
	| bytes |
	bytes := ByteArray new: anArray size.
	anArray withIndexDo: [ :each :index | bytes at: index put: (self byteFrom: (self valueOfThunk: each) at: index - 1) ].
	^ self string: (JsonnetText decode: bytes)
]

{ #category : 'strings' }
JsonnetNativeCall >> encodeUTF8: aString [

	<jsonnetFunction: 'encodeUTF8' parameters: 'str' types: 'string'>
	^ self arrayOf: ((JsonnetText encode: aString) collect: [ :each | each asFloat ] as: Array)
]

{ #category : 'numbers' }
JsonnetNativeCall >> exponent: n [

	<jsonnetFunction: 'exponent' parameters: 'n' types: 'number'>
	^ JsonnetMath exponentOf: n
]

{ #category : 'numbers' }
JsonnetNativeCall >> exponential: n [

	<jsonnetFunction: 'exp' parameters: 'n' types: 'number'>
	^ self number: (JsonnetMath exponential: n)
]

{ #category : 'run' }
JsonnetNativeCall >> externalVariable: aString [

	<jsonnetFunction: 'extVar' parameters: 'x' types: 'string'>
	^ frame machine externalVariable: aString frame: frame ifAbsent: [ self fail: 'undefined external variable: ' , aString ]
]

{ #category : 'answering' }
JsonnetNativeCall >> fail: aString [

	frame fail: aString at: location
]

{ #category : 'objects' }
JsonnetNativeCall >> fieldsOf: anObject withHidden: aBoolean [

	<jsonnetFunction: 'objectFieldsEx' parameters: 'obj inc_hidden' types: 'object boolean'>
	^ self arrayOf: (anObject fieldNamesWithHidden: aBoolean)
]

{ #category : 'arrays' }
JsonnetNativeCall >> filter: aFunction in: anArray [

	<jsonnetFunction: 'filter' parameters: 'func arr' types: 'function array'>
	aFunction arity = 1 ifFalse: [ self fail: 'filter function takes 1 parameter.' ].
	^ anArray select: [ :each |
			  | isKept |
			  isKept := self apply: aFunction to: { each }.
			  isKept jsonnetType == #boolean ifFalse: [ self fail: 'filter function must return boolean, got: ' , isKept jsonnetType ].
			  isKept ]
]

{ #category : 'numbers' }
JsonnetNativeCall >> floor: x [

	<jsonnetFunction: 'floor' parameters: 'x' types: 'number'>
	^ JsonnetMath floor: x
]

{ #category : 'accessing' }
JsonnetNativeCall >> frame [

	^ frame
]

{ #category : 'accessing' }
JsonnetNativeCall >> frame: aFrame [

	frame := aFrame
]

{ #category : 'objects' }
JsonnetNativeCall >> from: anObject remove: aString [

	<jsonnetFunction: 'objectRemoveKey' parameters: 'obj key' types: 'object string'>
	^ anObject without: aString
]

{ #category : 'numbers' }
JsonnetNativeCall >> hypotenuseOf: a with: b [

	<jsonnetFunction: 'hypot' parameters: 'a b' types: 'number number'>
	^ self number: (JsonnetMath hypotenuseOf: a with: b)
]

{ #category : 'strings' }
JsonnetNativeCall >> indexOf: part in: aString from: start [
	"An empty part is found everywhere but after the end."

	part ifEmpty: [
			^ start <= aString size
				  ifTrue: [ start ]
				  ifFalse: [ 0 ] ].
	^ aString findString: part startingAt: start caseSensitive: true
]

{ #category : 'arrays' }
JsonnetNativeCall >> join: separator elements: anArray [

	<jsonnetFunction: 'join' parameters: 'sep arr' types: ''>
	| type |
	type := separator jsonnetType.
	(type == #string or: [ type == #array ]) ifFalse: [ self fail: 'join first parameter should be string or array, got ' , type ].
	anArray jsonnetType == #array ifFalse: [ self fail: 'join second parameter should be array, got ' , anArray jsonnetType ].
	^ type == #string
		  ifTrue: [ self joinStrings: anArray with: separator ]
		  ifFalse: [ self joinArrays: anArray with: separator ]
]

{ #category : 'arrays' }
JsonnetNativeCall >> joinArrays: anArray with: separator [

	^ Array streamContents: [ :stream |
			  self
				  joinedValuesOf: anArray
				  type: #array
				  separatedBy: separator
				  do: [ :each |
						  self countElements: each size.
						  stream nextPutAll: each ] ]
]

{ #category : 'arrays' }
JsonnetNativeCall >> joinStrings: anArray with: separator [

	^ String streamContents: [ :stream |
			  self
				  joinedValuesOf: anArray
				  type: #string
				  separatedBy: separator
				  do: [ :each | stream nextPutAll: (self string: each) ] ]
]

{ #category : 'arrays' }
JsonnetNativeCall >> joinedValuesOf: anArray type: type separatedBy: separator do: aBlock [
	"Evaluate aBlock with the elements of anArray and the separators between them. A null is left out."

	| isFirst |
	isFirst := true.
	anArray withIndexDo: [ :each :index |
			(self valueOfThunk: each) ifNotNil: [ :value |
					value jsonnetType == type ifFalse: [
							self fail: ('expected {1} but arr[{2}] was {3}' format: {
										 type.
										 (index - 1).
										 value jsonnetType }) ].
					isFirst ifFalse: [ aBlock value: separator ].
					isFirst := false.
					aBlock value: value ] ]
]

{ #category : 'values' }
JsonnetNativeCall >> lengthOf: aValue [

	<jsonnetFunction: 'length' parameters: 'x' types: ''>
	| type |
	type := aValue jsonnetType.
	(type == #string or: [ type == #array ]) ifTrue: [ ^ aValue size asFloat ].
	type == #object ifTrue: [ ^ (aValue fieldNamesWithHidden: false) size asFloat ].
	type == #function ifTrue: [ ^ aValue arity asFloat ].
	self fail: 'length operates on strings, objects, and arrays, got ' , type
]

{ #category : 'accessing' }
JsonnetNativeCall >> location [

	^ location
]

{ #category : 'accessing' }
JsonnetNativeCall >> location: aLocation [

	location := aLocation
]

{ #category : 'numbers' }
JsonnetNativeCall >> logarithm: n [

	<jsonnetFunction: 'log' parameters: 'n' types: 'number'>
	^ self number: (JsonnetMath logarithm: n)
]

{ #category : 'arrays' }
JsonnetNativeCall >> makeArray: size with: aFunction [

	<jsonnetFunction: 'makeArray' parameters: 'sz func' types: 'number function'>
	| count |
	count := JsonnetNumber toLong: size.
	count < 0 ifTrue: [ self fail: ('makeArray requires size >= 0, got {1}' format: { count }) ].
	aFunction arity = 1 ifFalse: [ self fail: ('makeArray function must take 1 param, got: {1}' format: { aFunction arity }) ].
	self countElements: count.
	^ (0 to: count - 1) collect: [ :index |
			  aFunction
				  thunkNamed: JsonnetThunk elementName
				  applyingTo: { (JsonnetThunk named: aFunction parameterNames first value: index asFloat) } ]
]

{ #category : 'numbers' }
JsonnetNativeCall >> mantissa: n [

	<jsonnetFunction: 'mantissa' parameters: 'n' types: 'number'>
	^ JsonnetMath mantissaOf: n
]

{ #category : 'strings' }
JsonnetNativeCall >> md5: aString [

	<jsonnetFunction: 'md5' parameters: 'str' types: 'string'>
	^ (MD5 hashMessage: (JsonnetText encode: aString)) hex
]

{ #category : 'numbers' }
JsonnetNativeCall >> modulo: a by: b [

	<jsonnetFunction: 'modulo' parameters: 'a b' types: 'number number'>
	b = 0.0 ifTrue: [ self fail: 'division by zero.' ].
	^ JsonnetMath remainderOf: a by: b
]

{ #category : 'accessing' }
JsonnetNativeCall >> name [

	^ name
]

{ #category : 'accessing' }
JsonnetNativeCall >> name: aString [

	name := aString
]

{ #category : 'run' }
JsonnetNativeCall >> nativeFunction: aString [
	"There are no functions to register, so every name is unknown."

	<jsonnetFunction: 'native' parameters: 'name' types: 'string'>
	^ nil
]

{ #category : 'answering' }
JsonnetNativeCall >> number: aFloat [

	^ frame number: aFloat at: location
]

{ #category : 'objects' }
JsonnetNativeCall >> object: anObject has: aString withHidden: aBoolean [

	<jsonnetFunction: 'objectHasEx' parameters: 'obj f inc_hidden' types: 'object string boolean'>
	(anObject indexOfLayerWith: aString from: 1) = 0 ifTrue: [ ^ false ].
	^ aBoolean or: [ (anObject visibilities at: aString) ~~ #hidden ]
]

{ #category : 'strings' }
JsonnetNativeCall >> parseJSON: aString [

	<jsonnetFunction: 'parseJson' parameters: 'str' types: 'string'>
	^ JsonnetJSONReader read: aString at: location ifError: [ :message | self fail: message ]
]

{ #category : 'strings' }
JsonnetNativeCall >> parseYAML: aString [

	<jsonnetFunction: 'parseYaml' parameters: 'str' types: 'string'>
	^ JsonnetYAMLReader read: aString at: location ifError: [ :message | self fail: message ]
]

{ #category : 'numbers' }
JsonnetNativeCall >> power: x exponent: n [

	<jsonnetFunction: 'pow' parameters: 'x n' types: 'number number'>
	^ self number: (JsonnetMath raise: x to: n)
]

{ #category : 'values' }
JsonnetNativeCall >> primitive: a equals: b [

	<jsonnetFunction: 'primitiveEquals' parameters: 'a b' types: ''>
	| type |
	type := a jsonnetType.
	type == b jsonnetType ifFalse: [ ^ false ].
	type == #function ifTrue: [ self fail: 'cannot test equality of functions' ].
	(type == #array or: [ type == #object ]) ifTrue: [ self fail: 'primitiveEquals operates on primitive types, got ' , type ].
	^ a = b
]

{ #category : 'arrays' }
JsonnetNativeCall >> rangeFrom: start to: end [

	<jsonnetFunction: 'range' parameters: 'from to' types: 'number number'>
	| first last |
	first := JsonnetNumber toLong: start.
	last := JsonnetNumber toLong: end.
	last < first ifTrue: [ ^ #(  ) ].
	self countElements: last - first + 1.
	^ (first to: last) collect: [ :each | JsonnetThunk element: each asFloat ]
]

{ #category : 'strings' }
JsonnetNativeCall >> replaceIn: aString all: old with: new [

	<jsonnetFunction: 'strReplace' parameters: 'str from to' types: 'string string string'>
	| start position |
	old ifEmpty: [ self fail: '''from'' string must not be zero length.' ].
	self string: aString.
	start := 1.
	^ String streamContents: [ :stream |
			  [ (position := self indexOf: old in: aString from: start) > 0 ] whileTrue: [
					  stream
						  nextPutAll: (aString copyFrom: start to: position - 1);
						  nextPutAll: (self string: new).
					  start := position + old size ].
			  stream nextPutAll: (aString copyFrom: start to: aString size) ]
]

{ #category : 'accessing' }
JsonnetNativeCall >> scope [

	^ scope
]

{ #category : 'accessing' }
JsonnetNativeCall >> scope: aScope [

	scope := aScope
]

{ #category : 'numbers' }
JsonnetNativeCall >> sine: x [

	<jsonnetFunction: 'sin' parameters: 'x' types: 'number'>
	^ JsonnetMath sine: x
]

{ #category : 'strings' }
JsonnetNativeCall >> split: aString at: separator limit: aFloat [

	<jsonnetFunction: 'splitLimit' parameters: 'str c maxsplits' types: 'string string number'>
	| limit parts start position |
	limit := JsonnetNumber toLong: aFloat.
	parts := OrderedCollection new.
	start := 1.
	[ (limit < 0 or: [ parts size < limit ]) and: [ (position := self indexOf: separator in: aString from: start) > 0 ] ] whileTrue: [
			self countElements: 1.
			parts add: (aString copyFrom: start to: position - 1).
			start := position + separator size ].
	parts add: (aString copyFrom: start to: aString size).
	^ self arrayOf: parts
]

{ #category : 'numbers' }
JsonnetNativeCall >> squareRoot: x [

	<jsonnetFunction: 'sqrt' parameters: 'x' types: 'number'>
	^ self number: (JsonnetMath squareRoot: x)
]

{ #category : 'answering' }
JsonnetNativeCall >> string: aString [

	frame machine countCharacters: aString size at: location in: frame.
	^ aString
]

{ #category : 'strings' }
JsonnetNativeCall >> substringOf: aString from: start count: size [

	<jsonnetFunction: 'substr' parameters: 'str from len' types: 'string number number'>
	| first count |
	first := JsonnetNumber toLong: start.
	count := JsonnetNumber toLong: size.
	first < 0 ifTrue: [ self fail: ('substr second parameter should be greater than zero, got {1}' format: { first }) ].
	count < 0 ifTrue: [ self fail: ('substr third parameter should be greater than zero, got {1}' format: { count }) ].
	first > aString size ifTrue: [ ^ '' ].
	^ self string: (aString copyFrom: first + 1 to: (first + count min: aString size))
]

{ #category : 'numbers' }
JsonnetNativeCall >> tangent: x [

	<jsonnetFunction: 'tan' parameters: 'x' types: 'number'>
	^ JsonnetMath tangent: x
]

{ #category : 'run' }
JsonnetNativeCall >> trace: aString rest: aValue [

	<jsonnetFunction: 'trace' parameters: 'str rest' types: ''>
	aString jsonnetType == #string ifFalse: [
		self fail: 'Builtin function trace expected string as first parameter but got ' , aString jsonnetType ].
	frame machine trace: ('TRACE: {1}:{2} {3}' format: {
				 location fileName.
				 location line.
				 aString }).
	^ aValue
]

{ #category : 'values' }
JsonnetNativeCall >> typeOf: aValue [

	<jsonnetFunction: 'type' parameters: 'x' types: ''>
	^ aValue jsonnetType asString
]

{ #category : 'evaluating' }
JsonnetNativeCall >> valueOfThunk: aThunk [

	^ aThunk valueAt: location in: scope frame: frame
]
