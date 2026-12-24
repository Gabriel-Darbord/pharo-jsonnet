"
I am the superclass of what a Jsonnet program, or its input, can do wrong. Catch me around a compilation or an evaluation. #report answers the whole text, as the command line of the reference implementation prints it.

```smalltalk
[ JsonnetInterpreter new evaluate: '{ a: b }' ]
	on: JsonnetError
	do: [ :error | error report ]
```
"
Class {
	#name : 'JsonnetError',
	#superclass : 'Error',
	#category : 'Jsonnet-Errors',
	#package : 'Jsonnet',
	#tag : 'Errors'
}

{ #category : 'accessing' }
JsonnetError >> description [

	^ self report
]

{ #category : 'accessing' }
JsonnetError >> report [
	"Answer the whole text of the error, with its location or its stack trace."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
JsonnetError >> reportWithLines: aNumber [
	"Answer the same text. An error with a stack trace shows only aNumber lines of it."

	^ self report
]
