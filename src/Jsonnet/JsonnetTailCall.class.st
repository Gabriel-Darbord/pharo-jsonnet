"
I am a call that waits until the function that ends with it is gone. See JsonnetClosure>>#run:on:.
"
Class {
	#name : 'JsonnetTailCall',
	#superclass : 'Object',
	#instVars : [
		'closure',
		'scope',
		'frame'
	],
	#category : 'Jsonnet-Running',
	#package : 'Jsonnet',
	#tag : 'Running'
}

{ #category : 'accessing' }
JsonnetTailCall >> closure [

	^ closure
]

{ #category : 'accessing' }
JsonnetTailCall >> closure: aClosure [

	closure := aClosure
]

{ #category : 'evaluating' }
JsonnetTailCall >> evaluate [
	"Answer the value, or nil when this call leaves another one waiting."

	^ closure node body evaluateIn: scope frame: frame
]

{ #category : 'accessing' }
JsonnetTailCall >> frame [

	^ frame
]

{ #category : 'accessing' }
JsonnetTailCall >> frame: aFrame [

	frame := aFrame
]

{ #category : 'accessing' }
JsonnetTailCall >> scope [

	^ scope
]

{ #category : 'accessing' }
JsonnetTailCall >> scope: aScope [

	scope := aScope
]
