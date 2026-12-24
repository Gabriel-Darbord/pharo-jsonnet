"
I am an error that happens while a program runs, such as one it signals itself with `error`.

My trace is a collection of JsonnetTraceLine, the place of the error first. My report shows it as the reference implementation does.
"
Class {
	#name : 'JsonnetRuntimeError',
	#superclass : 'JsonnetError',
	#instVars : [
		'trace'
	],
	#category : 'Jsonnet-Running',
	#package : 'Jsonnet',
	#tag : 'Running'
}

{ #category : 'accessing' }
JsonnetRuntimeError class >> maximumLines [
	"Answer how many lines of a trace a report shows, as many as the reference implementation."

	^ 20
]

{ #category : 'signalling' }
JsonnetRuntimeError class >> signal: aString trace: lines [

	^ self new
		  trace: lines;
		  signal: aString
]

{ #category : 'accessing' }
JsonnetRuntimeError >> location [
	"Answer where the error happened."

	^ trace first location
]

{ #category : 'accessing' }
JsonnetRuntimeError >> print: lines on: aStream [

	lines do: [ :each |
			aStream
				tab;
				print: each location;
				tab;
				nextPutAll: each name;
				lf ]
]

{ #category : 'accessing' }
JsonnetRuntimeError >> report [

	^ self reportWithLines: self class maximumLines
]

{ #category : 'accessing' }
JsonnetRuntimeError >> reportWithLines: aNumber [
	"Answer the text of the error with at most aNumber lines of the trace, or all of them for 0. The lines that are left out are those in the middle."

	| above below |
	above := aNumber // 2.
	below := aNumber - above.
	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: 'RUNTIME ERROR: ';
				  nextPutAll: self messageText;
				  lf.
			  (aNumber > 0 and: [ trace size > aNumber ])
				  ifFalse: [ self print: trace on: stream ]
				  ifTrue: [
						  self print: (trace first: above) on: stream.
						  stream
							  tab;
							  nextPutAll: '...';
							  lf.
						  self print: (trace last: below) on: stream ] ]
]

{ #category : 'accessing' }
JsonnetRuntimeError >> trace [

	^ trace
]

{ #category : 'accessing' }
JsonnetRuntimeError >> trace: lines [

	trace := lines
]
