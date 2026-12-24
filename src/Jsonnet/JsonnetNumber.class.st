"
I read and write the numbers of Jsonnet, which are IEEE 754 doubles. I round once, to the nearest double, whatever the number of digits.

```smalltalk
JsonnetNumber fromDecimal: '1.5e3' ""1500.0""
```
"
Class {
	#name : 'JsonnetNumber',
	#superclass : 'Object',
	#category : 'Jsonnet-Values',
	#package : 'Jsonnet',
	#tag : 'Values'
}

{ #category : 'private' }
JsonnetNumber class >> digitsOf: aRational count: count do: aBlock [
	"Evaluate aBlock with an integer of count digits and an exponent, so that `d.ddd * 10^exponent` is the nearest to aRational. A tie goes to the even digit."

	| exponent integer |
	exponent := aRational >= 1
		            ifTrue: [ aRational truncated decimalDigitLength - 1 ]
		            ifFalse: [ 0 - (1 / aRational) ceiling decimalDigitLength ].
	aRational >= (10 raisedTo: exponent + 1) ifTrue: [ exponent := exponent + 1 ].
	integer := self roundHalfEven: aRational * (10 raisedTo: count - 1 - exponent).
	integer decimalDigitLength > count ifTrue: [
			integer := integer // 10.
			exponent := exponent + 1 ].
	aBlock value: integer value: exponent
]

{ #category : 'converting' }
JsonnetNumber class >> fromDecimal: aString [
	"Answer the Float for digits with an optional fraction and exponent. A number that is too large becomes infinity."

	| parts exponent digits point |
	parts := aString asLowercase substrings: 'e'.
	exponent := parts size > 1
		            ifTrue: [ parts second asInteger ]
		            ifFalse: [ 0 ].
	digits := parts first.
	point := digits indexOf: $..
	point > 0 ifTrue: [
			exponent := exponent - (digits size - point).
			digits := (digits first: point - 1) , (digits allButFirst: point) ].
	^ self integer: digits asInteger exponent: exponent
]

{ #category : 'reading' }
JsonnetNumber class >> integer: anInteger exponent: anExponent [
	"Answer the Float nearest to anInteger * 10 to the power of anExponent. The bounds keep an absurd exponent from making an absurd integer."

	| magnitude |
	anInteger = 0 ifTrue: [ ^ 0.0 ].
	magnitude := anInteger decimalDigitLength + anExponent.
	magnitude > 310 ifTrue: [ ^ Float infinity ].
	magnitude < -330 ifTrue: [ ^ 0.0 ].
	^ anExponent < 0
		  ifTrue: [ (anInteger / (10 raisedToInteger: 0 - anExponent)) asFloat ]
		  ifFalse: [ (anInteger * (10 raisedToInteger: anExponent)) asFloat ]
]

{ #category : 'printing' }
JsonnetNumber class >> print: aFloat [
	"Answer the text of aFloat in JSON: all the digits of an integer, and 17 significant digits otherwise."

	aFloat fractionPart = 0.0 ifFalse: [ ^ self print: aFloat digits: 17 ].
	(aFloat = 0.0 and: [ aFloat signBit = 1 ]) ifTrue: [ ^ '-0' ].
	^ aFloat asInteger printString
]

{ #category : 'printing' }
JsonnetNumber class >> print: aFloat digits: count [
	"Answer aFloat with at most count significant digits and no zeros at the end, as `%g` does in C."

	| digits exponent |
	aFloat = 0.0 ifTrue: [
			^ aFloat signBit = 1
				  ifTrue: [ '-0' ]
				  ifFalse: [ '0' ] ].
	self digitsOf: aFloat abs asTrueFraction count: count do: [ :integer :power |
			digits := integer printString trimRight: [ :each | each = $0 ].
			exponent := power ].
	^ String streamContents: [ :stream |
			  aFloat < 0.0 ifTrue: [ stream nextPut: $- ].
			  (exponent between: -4 and: count - 1)
				  ifTrue: [ self writeFixed: digits exponent: exponent on: stream ]
				  ifFalse: [ self writeScientific: digits exponent: exponent on: stream ] ]
]

{ #category : 'printing' }
JsonnetNumber class >> printShort: aFloat [
	"Answer the text that a number has in an error message, with 6 significant digits."

	aFloat isNaN ifTrue: [ ^ 'nan' ].
	aFloat isInfinite ifTrue: [
			^ aFloat > 0
				  ifTrue: [ 'inf' ]
				  ifFalse: [ '-inf' ] ].
	^ self print: aFloat digits: 6
]

{ #category : 'private' }
JsonnetNumber class >> roundHalfEven: aRational [

	| floor difference |
	floor := aRational floor.
	difference := aRational - floor.
	(difference < (1 / 2) or: [ difference = (1 / 2) and: [ floor even ] ]) ifTrue: [ ^ floor ].
	^ floor + 1
]

{ #category : 'converting' }
JsonnetNumber class >> toLong: aFloat [
	"Answer the integer part of aFloat, or the nearest integer of 64 bits."

	aFloat >= 9223372036854775807.0 ifTrue: [ ^ 9223372036854775807 ].
	aFloat <= -9223372036854775808.0 ifTrue: [ ^ -9223372036854775808 ].
	aFloat isNaN ifTrue: [ ^ 0 ].
	^ aFloat truncated
]

{ #category : 'private' }
JsonnetNumber class >> writeFixed: digits exponent: exponent on: aStream [

	exponent < 0 ifTrue: [
			aStream nextPutAll: '0.'.
			aStream next: 0 - exponent - 1 put: $0.
			^ aStream nextPutAll: digits ].
	digits size <= (exponent + 1) ifTrue: [
			aStream nextPutAll: digits.
			^ aStream next: exponent + 1 - digits size put: $0 ].
	aStream
		nextPutAll: (digits first: exponent + 1);
		nextPut: $.;
		nextPutAll: (digits allButFirst: exponent + 1)
]

{ #category : 'private' }
JsonnetNumber class >> writeScientific: digits exponent: exponent on: aStream [

	aStream nextPut: digits first.
	digits size > 1 ifTrue: [
			aStream
				nextPut: $.;
				nextPutAll: digits allButFirst ].
	aStream
		nextPut: $e;
		nextPut: (exponent < 0
				 ifTrue: [ $- ]
				 ifFalse: [ $+ ]);
		nextPutAll: (exponent abs printPaddedWith: $0 to: 2)
]
