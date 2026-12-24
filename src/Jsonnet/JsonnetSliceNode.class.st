"
I am a slice: a[1:10:2]. Desugaring makes me a call of std.slice.
"
Class {
	#name : 'JsonnetSliceNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'target',
		'start',
		'end',
		'step'
	],
	#category : 'Jsonnet-Syntax',
	#package : 'Jsonnet',
	#tag : 'Syntax'
}

{ #category : 'desugaring' }
JsonnetSliceNode >> desugaredInObject: aBoolean [

	start := start ifNil: [ JsonnetLiteralNode new ].
	end := end ifNil: [ JsonnetLiteralNode new ].
	step := step ifNil: [ JsonnetLiteralNode new ].
	super desugaredInObject: aBoolean.
	^ (JsonnetCallNode at: location) ofStandard: 'slice' with: {
			  target.
			  start.
			  end.
			  step }
]

{ #category : 'accessing' }
JsonnetSliceNode >> end [

	^ end
]

{ #category : 'accessing' }
JsonnetSliceNode >> end: aNode [

	end := aNode
]

{ #category : 'enumerating' }
JsonnetSliceNode >> replaceNodes: aBlock [

	target := aBlock value: target.
	start := aBlock value: start.
	end := aBlock value: end.
	step := aBlock value: step
]

{ #category : 'accessing' }
JsonnetSliceNode >> start [

	^ start
]

{ #category : 'accessing' }
JsonnetSliceNode >> start: aNode [

	start := aNode
]

{ #category : 'accessing' }
JsonnetSliceNode >> step [

	^ step
]

{ #category : 'accessing' }
JsonnetSliceNode >> step: aNode [

	step := aNode
]

{ #category : 'accessing' }
JsonnetSliceNode >> target [

	^ target
]

{ #category : 'accessing' }
JsonnetSliceNode >> target: aNode [

	target := aNode
]
