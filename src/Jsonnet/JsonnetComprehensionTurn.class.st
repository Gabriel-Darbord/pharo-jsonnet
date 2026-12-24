"
I am a turn of a comprehension that comes after an element was added. The language defines a comprehension by functions that call themselves, and the trace of an error in a condition shows one of them after such a turn. The variables are those of the frame around the comprehension.
"
Class {
	#name : 'JsonnetComprehensionTurn',
	#superclass : 'Object',
	#instVars : [
		'name',
		'frame'
	],
	#category : 'Jsonnet-Running',
	#package : 'Jsonnet',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JsonnetComprehensionTurn class >> named: aString in: aFrame [

	^ self new
		  setName: aString frame: aFrame;
		  yourself
]

{ #category : 'tracing' }
JsonnetComprehensionTurn >> freeNames [

	^ frame freeNames
]

{ #category : 'tracing' }
JsonnetComprehensionTurn >> outerScope [

	^ frame outerScope
]

{ #category : 'initialization' }
JsonnetComprehensionTurn >> setName: aString frame: aFrame [

	name := aString.
	frame := aFrame
]

{ #category : 'tracing' }
JsonnetComprehensionTurn >> traceNameIn: aFrame [

	^ 'function <{1}>' format: { name }
]
