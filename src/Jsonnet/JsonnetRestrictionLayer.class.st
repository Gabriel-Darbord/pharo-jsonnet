"
I hide a field of the layers below me. std.objectRemoveKey makes me. My retained names, with their visibility, are those that can still be found, and my hiddenSize is the number of layers I apply to.
"
Class {
	#name : 'JsonnetRestrictionLayer',
	#superclass : 'JsonnetLayer',
	#instVars : [
		'retained',
		'hiddenSize'
	],
	#category : 'Jsonnet-Values',
	#package : 'Jsonnet',
	#tag : 'Values'
}

{ #category : 'fields' }
JsonnetRestrictionLayer >> hasField: aString [

	^ false
]

{ #category : 'accessing' }
JsonnetRestrictionLayer >> hiddenSize [

	^ hiddenSize
]

{ #category : 'accessing' }
JsonnetRestrictionLayer >> hiddenSize: aNumber [

	hiddenSize := aNumber
]

{ #category : 'accessing' }
JsonnetRestrictionLayer >> retained [

	^ retained
]

{ #category : 'accessing' }
JsonnetRestrictionLayer >> retained: aDictionary [

	retained := aDictionary
]

{ #category : 'accessing' }
JsonnetRestrictionLayer >> size [

	^ hiddenSize + 1
]

{ #category : 'accessing' }
JsonnetRestrictionLayer >> stepFor: aString [

	^ (retained includesKey: aString)
		  ifTrue: [ 1 ]
		  ifFalse: [ self size ]
]

{ #category : 'fields' }
JsonnetRestrictionLayer >> visibilitiesDo: aBlock [

	retained keysAndValuesDo: aBlock
]
