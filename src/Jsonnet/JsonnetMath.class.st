"
I compute the functions of numbers that Jsonnet has.

My answers are the doubles nearest to the exact results, on every platform. Pharo has some of these functions only with a larger error, and the results of the C library differ in the last digit from system to system. I compute with integers that stand for a number times 2 to the power of 200.

```smalltalk
JsonnetMath raise: 2.0 to: 0.5 ""1.4142135623730951""
```
"
Class {
	#name : 'JsonnetMath',
	#superclass : 'Object',
	#classInstVars : [
		'logarithmOf2',
		'scaledPi'
	],
	#category : 'Jsonnet-Library',
	#package : 'Jsonnet',
	#tag : 'Library'
}

{ #category : 'series' }
JsonnetMath class >> angleOf: y over: x [
	"Answer the angle, from 0 to a right angle, of a point whose coordinates are rational and not negative."

	| ratio |
	y > x ifTrue: [ ^ self pi / 2 - (self angleOf: x over: y) ].
	ratio := y / x.
	ratio < (1 / 1000000000) ifTrue: [ ^ ratio - (ratio squared * ratio / 3) ].
	^ (self fixedArcTangentOf: ratio) / self one
]

{ #category : 'angles' }
JsonnetMath class >> arcCosine: x [

	| magnitude angle |
	x abs > 1.0 ifTrue: [ ^ Float nan ].
	magnitude := x asTrueFraction abs.
	angle := self angleOf: (self squareRootOf: 1 - magnitude squared) over: magnitude.
	^ self round: (x < 0.0
			   ifTrue: [ self pi - angle ]
			   ifFalse: [ angle ])
]

{ #category : 'angles' }
JsonnetMath class >> arcSine: x [

	| magnitude |
	x abs > 1.0 ifTrue: [ ^ Float nan ].
	x = 0.0 ifTrue: [ ^ x ].
	magnitude := x asTrueFraction abs.
	^ self round: (self angleOf: magnitude over: (self squareRootOf: 1 - magnitude squared)) * x sign
]

{ #category : 'angles' }
JsonnetMath class >> arcTangent: x [

	^ self arcTangentOf: x over: 1.0
]

{ #category : 'angles' }
JsonnetMath class >> arcTangentOf: y over: x [
	"Answer the angle of the point x, y. The zeros count with their signs."

	| angle |
	(y = 0.0 and: [ x signBit = 0 ]) ifTrue: [ ^ y ].
	angle := self angleOf: y asTrueFraction abs over: x asTrueFraction abs.
	x signBit = 1 ifTrue: [ angle := self pi - angle ].
	^ self round: (y signBit = 1
			   ifTrue: [ angle negated ]
			   ifFalse: [ angle ])
]

{ #category : 'arithmetic' }
JsonnetMath class >> binaryExponentOf: x [
	"Answer the integer e so that |x| is less than 2^e and at least half of it."

	^ (self logarithmFloorOf: x asTrueFraction abs) + 1
]

{ #category : 'rounding' }
JsonnetMath class >> ceiling: x [
	"The ceiling of a number between -1 and 0 is negative zero."

	x fractionPart = 0.0 ifTrue: [ ^ x ].
	(x < 0.0 and: [ x > -1.0 ]) ifTrue: [ ^ 0.0 negated ].
	^ x ceiling asFloat
]

{ #category : 'angles' }
JsonnetMath class >> cosine: x [

	^ self reduce: x do: [ :quadrant :angle | self round: (self sineAt: quadrant + 1 of: angle) / self one ]
]

{ #category : 'series' }
JsonnetMath class >> doubleArcTanh: aRational [

	| z square power sum divisor |
	z := self fixed: aRational.
	square := z * z bitShift: -200.
	power := sum := z.
	divisor := 1.
	[ (power := power * square quo: self one) = 0 ] whileFalse: [
			divisor := divisor + 2.
			sum := sum + (power quo: divisor) ].
	^ sum * 2
]

{ #category : 'arithmetic' }
JsonnetMath class >> exponentOf: x [

	x = 0.0 ifTrue: [ ^ 0.0 ].
	^ (self binaryExponentOf: x) asFloat
]

{ #category : 'powers' }
JsonnetMath class >> exponential: x [

	^ self exponentialOf: (self fixed: x asTrueFraction)
]

{ #category : 'series' }
JsonnetMath class >> exponentialOf: aFixed [
	"Answer the double nearest to e^x. The argument is divided by 2^8 for the series, and the result squared 8 times."

	| exponent rest result |
	aFixed > (720 * self one) ifTrue: [ ^ Float infinity ].
	aFixed < (-760 * self one) ifTrue: [ ^ 0.0 ].
	exponent := (aFixed / self logarithmOf2) rounded.
	rest := aFixed - (exponent * self logarithmOf2) bitShift: -8.
	result := self sumFrom: self one by: [ :term :index | (term * rest quo: self one) quo: index ].
	8 timesRepeat: [ result := result * result bitShift: -200 ].
	^ self round: result * (2 raisedTo: exponent) / self one
]

{ #category : 'fixed point' }
JsonnetMath class >> fixed: aRational [

	^ (aRational * self one) rounded
]

{ #category : 'series' }
JsonnetMath class >> fixedArcTangentOf: aRational [
	"The argument is made small first: atan t = 2 atan (t / (1 + sqrt (1 + t^2)))."

	| t square power sum divisor |
	t := self fixed: aRational.
	3 timesRepeat: [
			| root |
			root := self integerSquareRootOf: self one * self one + (t * t).
			t := t * self one // (self one + root) ].
	square := t * t bitShift: -200.
	power := sum := t.
	divisor := 1.
	[ (power := (power * square) negated quo: self one) = 0 ] whileFalse: [
			divisor := divisor + 2.
			sum := sum + (power quo: divisor) ].
	^ sum * 8
]

{ #category : 'series' }
JsonnetMath class >> fixedLogarithmOf: x [
	"Answer ln x for a positive x, by the series of the inverse hyperbolic tangent."

	| exponent fraction |
	exponent := self logarithmFloorOf: x asTrueFraction.
	fraction := x asTrueFraction / (2 raisedTo: exponent).
	fraction > (4 / 3) ifTrue: [
			fraction := fraction / 2.
			exponent := exponent + 1 ].
	^ (self doubleArcTanh: fraction - 1 / (fraction + 1)) + (exponent * self logarithmOf2)
]

{ #category : 'rounding' }
JsonnetMath class >> floor: x [

	^ x fractionPart = 0.0
		  ifTrue: [ x ]
		  ifFalse: [ x floor asFloat ]
]

{ #category : 'powers' }
JsonnetMath class >> hypotenuseOf: a with: b [

	| square |
	square := a asTrueFraction squared + b asTrueFraction squared.
	square = 0 ifTrue: [ ^ 0.0 ].
	^ self round: (self squareRootOf: square)
]

{ #category : 'fixed point' }
JsonnetMath class >> integerSquareRootOf: anInteger [
	"Newton's method from above."

	| guess next |
	guess := 1 bitShift: anInteger highBit + 1 // 2.
	[ (next := guess + (anInteger // guess) // 2) < guess ] whileTrue: [ guess := next ].
	^ guess
]

{ #category : 'constants' }
JsonnetMath class >> inverseArcTangentOf: anInteger [
	"Answer atan (1/anInteger) * 2^1420."

	| power sum divisor |
	power := (1 bitShift: 1420) // anInteger.
	sum := power.
	divisor := 1.
	[ (power := power negated quo: anInteger * anInteger) = 0 ] whileFalse: [
			divisor := divisor + 2.
			sum := sum + (power quo: divisor) ].
	^ sum
]

{ #category : 'fixed point' }
JsonnetMath class >> isTiny: x [
	"The first two terms of a series are enough for such a number."

	^ x abs < 1.0e-9
]

{ #category : 'powers' }
JsonnetMath class >> logarithm: x [

	x < 0.0 ifTrue: [ ^ Float nan ].
	x = 0.0 ifTrue: [ ^ Float infinity negated ].
	^ self round: (self fixedLogarithmOf: x) / self one
]

{ #category : 'fixed point' }
JsonnetMath class >> logarithmFloorOf: aRational [
	"Answer the greatest integer e so that 2^e is not greater than aRational."

	| exponent |
	exponent := aRational numerator highBit - aRational denominator highBit.
	^ (2 raisedTo: exponent) > aRational
		  ifTrue: [ exponent - 1 ]
		  ifFalse: [ exponent ]
]

{ #category : 'constants' }
JsonnetMath class >> logarithmOf2 [

	^ logarithmOf2 ifNil: [ logarithmOf2 := self doubleArcTanh: 1 / 3 ]
]

{ #category : 'arithmetic' }
JsonnetMath class >> mantissaOf: x [
	"Answer m, at least 1/2 and less than 1, so that x is m times a power of 2."

	x = 0.0 ifTrue: [ ^ x ].
	^ (x asTrueFraction / (2 raisedTo: (self binaryExponentOf: x))) asFloat
]

{ #category : 'fixed point' }
JsonnetMath class >> near: x times: aRational [
	"Keep the sign of a zero."

	x = 0.0 ifTrue: [ ^ x ].
	^ (x asTrueFraction * aRational) asFloat
]

{ #category : 'fixed point' }
JsonnetMath class >> one [
	"Answer the integer that stands for 1."

	^ 1 bitShift: 200
]

{ #category : 'constants' }
JsonnetMath class >> pi [

	^ self scaledPi / (1 bitShift: 1400)
]

{ #category : 'powers' }
JsonnetMath class >> raise: x to: y [
	"The special cases are those of the C library."

	| magnitude |
	(y = 0.0 or: [ x = 1.0 ]) ifTrue: [ ^ 1.0 ].
	(x < 0.0 and: [ y fractionPart ~= 0.0 ]) ifTrue: [ ^ Float nan ].
	magnitude := x = 0.0
		             ifTrue: [
				             y < 0.0
					             ifTrue: [ Float infinity ]
					             ifFalse: [ 0.0 ] ]
		             ifFalse: [ self raisePositive: x abs to: y ].
	^ (x signBit = 1 and: [ y fractionPart = 0.0 and: [ y asInteger odd ] ])
		  ifTrue: [ magnitude negated ]
		  ifFalse: [ magnitude ]
]

{ #category : 'powers' }
JsonnetMath class >> raisePositive: x to: y [
	"A small integer exponent is computed exactly."

	(y fractionPart = 0.0 and: [ y abs <= 64.0 ]) ifTrue: [ ^ (x asTrueFraction raisedTo: y asInteger) asFloat ].
	^ self exponentialOf: ((self fixedLogarithmOf: x) * y asTrueFraction) rounded
]

{ #category : 'series' }
JsonnetMath class >> reduce: x do: aBlock [
	"Evaluate aBlock with a number of right angles and the rest, at most half of one. Pi needs many digits here: x can have 1024 bits before the point."

	| scaled rightAngle quadrant |
	scaled := (x asTrueFraction * (1 bitShift: 1400)) truncated.
	rightAngle := self scaledPi bitShift: -1.
	quadrant := (scaled / rightAngle) rounded.
	^ aBlock value: (quadrant bitAnd: 3) value: (scaled - (quadrant * rightAngle) bitShift: -1200)
]

{ #category : 'arithmetic' }
JsonnetMath class >> remainderOf: a by: b [
	"Answer the exact rest of a division that is rounded toward zero. It has the sign of a."

	| rest |
	rest := (a asTrueFraction abs \\ b asTrueFraction abs) asFloat.
	^ a signBit = 1
		  ifTrue: [ rest negated ]
		  ifFalse: [ rest ]
]

{ #category : 'fixed point' }
JsonnetMath class >> round: aRational [
	"Answer the double nearest to aRational, an approximation. It is cut to 120 bits first, so that a result which is exactly between two doubles goes to the even one."

	| scale |
	aRational = 0 ifTrue: [ ^ 0.0 ].
	scale := 2 raisedTo: 120 - (self logarithmFloorOf: aRational abs).
	^ ((aRational * scale) rounded / scale) asFloat
]

{ #category : 'constants' }
JsonnetMath class >> scaledPi [
	"Answer pi * 2^1400, by the formula of Machin: pi = 16 atan (1/5) - 4 atan (1/239)."

	^ scaledPi ifNil: [ scaledPi := (self inverseArcTangentOf: 5) * 16 - ((self inverseArcTangentOf: 239) * 4) bitShift: -20 ]
]

{ #category : 'angles' }
JsonnetMath class >> sine: x [

	| square |
	(self isTiny: x) ifTrue: [
			square := x asTrueFraction squared.
			^ self near: x times: 1 - (square / 6) ].
	^ self reduce: x do: [ :quadrant :angle | self round: (self sineAt: quadrant of: angle) / self one ]
]

{ #category : 'series' }
JsonnetMath class >> sineAt: quadrant of: aFixed [
	"Answer the sine of aFixed plus quadrant right angles."

	| result square |
	square := aFixed * aFixed bitShift: -200.
	result := quadrant even
		          ifTrue: [
		          self sumFrom: aFixed by: [ :term :index | ((term * square) negated quo: self one) quo: 2 * index * (2 * index + 1) ] ]
		          ifFalse: [
		          self sumFrom: self one by: [ :term :index | ((term * square) negated quo: self one) quo: 2 * index * (2 * index - 1) ] ].
	^ (quadrant bitAnd: 2) = 0
		  ifTrue: [ result ]
		  ifFalse: [ result negated ]
]

{ #category : 'powers' }
JsonnetMath class >> squareRoot: x [

	x < 0.0 ifTrue: [ ^ Float nan ].
	^ x sqrt
]

{ #category : 'fixed point' }
JsonnetMath class >> squareRootOf: aRational [
	"Answer a rational number with at least 200 correct bits."

	| shift |
	aRational = 0 ifTrue: [ ^ 0 ].
	shift := 200 - ((self logarithmFloorOf: aRational) // 2).
	^ (self integerSquareRootOf: (aRational * (4 raisedTo: shift)) floor) / (2 raisedTo: shift)
]

{ #category : 'series' }
JsonnetMath class >> sumFrom: first by: aBlock [
	"Answer the sum of a series that starts with first, where aBlock makes each term from the one before and its index."

	| sum term index |
	sum := term := first.
	index := 1.
	[ term = 0 ] whileFalse: [
			term := aBlock value: term value: index.
			sum := sum + term.
			index := index + 1 ].
	^ sum
]

{ #category : 'angles' }
JsonnetMath class >> tangent: x [

	| square |
	(self isTiny: x) ifTrue: [
			square := x asTrueFraction squared.
			^ self near: x times: 1 + (square / 3) ].
	^ self reduce: x do: [ :quadrant :angle | self round: (self sineAt: quadrant of: angle) / (self sineAt: quadrant + 1 of: angle) ]
]
