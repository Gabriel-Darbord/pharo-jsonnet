"
I am an object as a value: a stack of layers, the one on top first. `a + b` has the layers of b on top of those of a.

A field is looked up from the top, but evaluated with me as its self. This is why a field of a lower layer sees what a higher layer overrides. A layer never changes and any number of objects share it, so an addition evaluates nothing.

I keep the value of each field once it is computed, for each layer that has the field: super can ask for those that are overridden.
"
Class {
	#name : 'JsonnetObject',
	#superclass : 'Object',
	#instVars : [
		'layers',
		'caches',
		'visibilities',
		'areAssertionsChecked'
	],
	#category : 'Jsonnet-Values',
	#package : 'Jsonnet',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JsonnetObject class >> withLayer: aLayer [

	^ self withLayers: { aLayer }
]

{ #category : 'instance creation' }
JsonnetObject class >> withLayers: anArray [
	"Answer an object with the layers of anArray, the one on top first."

	^ self new
		  setLayers: anArray;
		  yourself
]

{ #category : 'private' }
JsonnetObject >> cacheAt: index [

	^ (caches at: index) ifNil: [ caches at: index put: (Dictionary new: 5) ]
]

{ #category : 'assertions' }
JsonnetObject >> checkAssertionsAt: aLocation in: aScope frame: aFrame [
	"Evaluate my assertions, once. A field that they need does not start them again."

	areAssertionsChecked ifTrue: [ ^ self ].
	areAssertionsChecked := true.
	(layers anySatisfy: [ :each | each hasAssertions ]) ifFalse: [ ^ self ].
	[
		layers withIndexDo: [ :each :index |
			each assertionThunksIn: self at: index do: [ :thunk | thunk valueAt: aLocation in: aScope frame: aFrame ] ] ] ifCurtailed: [
		areAssertionsChecked := false ]
]

{ #category : 'private' }
JsonnetObject >> evaluate: aString at: index frame: aFrame [

	| value |
	value := (layers at: index)
		         valueOf: aString
		         in: self
		         at: index
		         frame: aFrame.
	(self cacheAt: index) at: aString put: value.
	^ value
]

{ #category : 'operations' }
JsonnetObject >> extendedWith: anObject [
	"Answer the object for `self + anObject`."

	^ self class withLayers: anObject layers , layers
]

{ #category : 'fields' }
JsonnetObject >> fieldNamed: aString from: start for: aNode in: aScope frame: aFrame [
	"Answer the value of the field aString, looked up from the layer at start, which aNode needs."

	| index |
	index := self indexOfLayerWith: aString from: start.
	index = 0 ifTrue: [ aFrame fail: 'field does not exist: ' , aString at: aNode location ].
	^ (self cacheAt: index)
		  at: aString
		  ifAbsent: [ self evaluate: aString at: index frame: (aNode frameFor: (layers at: index) in: aScope on: aFrame) ]
]

{ #category : 'fields' }
JsonnetObject >> fieldNamesWithHidden: aBoolean [
	"Answer the sorted names of my fields, without the hidden ones unless aBoolean is true."

	| names |
	names := OrderedCollection new.
	self visibilities keysAndValuesDo: [ :name :visibility | (aBoolean or: [ visibility ~~ #hidden ]) ifTrue: [ names add: name ] ].
	^ names asArray sort
]

{ #category : 'fields' }
JsonnetObject >> indexOfLayerWith: aString from: start [
	"Answer the index of the first layer from start on that has the field aString, or 0. Nothing is evaluated."

	| index layer |
	index := start.
	[ index <= layers size ] whileTrue: [
			layer := layers at: index.
			(layer hasField: aString) ifTrue: [ ^ index ].
			index := index + (layer stepFor: aString) ].
	^ 0
]

{ #category : 'fields' }
JsonnetObject >> isFieldEvaluated: aString [
	"Answer whether the value of the field aString is known. Nothing is evaluated."

	self knownValueOf: aString ifUnknown: [ ^ false ].
	^ true
]

{ #category : 'tracing' }
JsonnetObject >> isMadeOnlyOf: aLayer [

	^ layers size = 1 and: [ layers first == aLayer ]
]

{ #category : 'accessing' }
JsonnetObject >> jsonnetType [

	^ #object
]

{ #category : 'fields' }
JsonnetObject >> knownValueOf: aString ifUnknown: aBlock [
	"Answer the value of the field aString if it was evaluated already, or the value of aBlock. Nothing is evaluated."

	| index |
	index := self indexOfLayerWith: aString from: 1.
	index = 0 ifTrue: [ ^ aBlock value ].
	^ (self cacheAt: index) at: aString ifAbsent: aBlock
]

{ #category : 'accessing' }
JsonnetObject >> layers [

	^ layers
]

{ #category : 'fields' }
JsonnetObject >> originsOf: aString [
	"Answer a JsonnetOrigin for each layer that has the field aString, the one that gives its value first. Nothing is evaluated."

	| index |
	index := 0.
	^ Array streamContents: [ :stream |
			  [ (index := self indexOfLayerWith: aString from: index + 1) > 0 ] whileTrue: [
					  | origin |
					  origin := (layers at: index) originOf: aString.
					  origin name: aString layer: index isEvaluated: ((self cacheAt: index) includesKey: aString).
					  stream nextPut: origin ] ]
]

{ #category : 'initialization' }
JsonnetObject >> setLayers: anArray [

	layers := anArray.
	caches := Array new: anArray size.
	areAssertionsChecked := false
]

{ #category : 'fields' }
JsonnetObject >> valueOf: aString at: aLocation frame: aFrame do: aBlock [
	"Evaluate aBlock with the value of the field aString, where it is written, and the frame that it was evaluated in."

	| index layer frame |
	index := self indexOfLayerWith: aString from: 1.
	layer := layers at: index.
	frame := aFrame callAt: aLocation context: layer from: nil.
	aBlock
		value: ((self cacheAt: index) at: aString ifAbsent: [ self evaluate: aString at: index frame: frame ])
		value: (layer locationOf: aString or: aLocation)
		value: frame
]

{ #category : 'fields' }
JsonnetObject >> valueOf: aString at: aLocation in: aScope frame: aFrame [
	"Answer the value of the field aString, which must exist, for a function of the library or for the result."

	| index |
	index := self indexOfLayerWith: aString from: 1.
	^ (self cacheAt: index)
		  at: aString
		  ifAbsent: [ self evaluate: aString at: index frame: (aFrame callAt: aLocation context: (layers at: index) from: aScope) ]
]

{ #category : 'fields' }
JsonnetObject >> valueOf: aString at: aLocation in: aScope frame: aFrame do: aBlock [
	"Evaluate aBlock with the value of the field aString, where it is written, and the frame that it was evaluated in."

	| index layer frame |
	index := self indexOfLayerWith: aString from: 1.
	layer := layers at: index.
	frame := aFrame callAt: aLocation context: layer from: aScope.
	aBlock
		value: ((self cacheAt: index) at: aString ifAbsent: [ self evaluate: aString at: index frame: frame ])
		value: (layer locationOf: aString or: aLocation)
		value: frame
]

{ #category : 'fields' }
JsonnetObject >> visibilities [
	"Answer the visibility of all my fields by name. A layer that writes `:` keeps what a lower one says."

	| index visible |
	visibilities ifNotNil: [ ^ visibilities ].
	visible := OrderedCollection new.
	index := 1.
	[ index <= layers size ] whileTrue: [
			visible addFirst: (layers at: index).
			index := index + (layers at: index) size ].
	visibilities := Dictionary new.
	visible do: [ :each |
			each visibilitiesDo: [ :name :visibility |
				(visibility == #inherited and: [ visibilities includesKey: name ]) ifFalse: [ visibilities at: name put: visibility ] ] ].
	^ visibilities
]

{ #category : 'operations' }
JsonnetObject >> without: aString [
	"Answer an object like me whose field aString cannot be found, except by super in the layers that are above it now."

	| retained |
	retained := self visibilities copy.
	retained removeKey: aString ifAbsent: [ ^ self ].
	^ self class withLayers: { (JsonnetRestrictionLayer new
			   retained: retained;
			   hiddenSize: layers size;
			   yourself) } , layers
]
