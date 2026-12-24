"
I read and write the numbers of Jsonnet, which are IEEE 754 doubles. I round once, to the nearest double, whatever the number of digits.

	JsonnetNumber fromDecimal: '1.5e3' >>> 1500.0
"
Class {
	#name : 'JsonnetNumber',
	#superclass : 'Object',
	#category : 'Jsonnet-Values',
	#package : 'Jsonnet',
	#tag : 'Values'
}

{ #category : 'reading' }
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
