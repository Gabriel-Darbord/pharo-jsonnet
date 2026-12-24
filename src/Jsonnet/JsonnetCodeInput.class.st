"
My text is a Jsonnet expression. It is read when the program needs it.
"
Class {
	#name : 'JsonnetCodeInput',
	#superclass : 'JsonnetInput',
	#category : 'Jsonnet-Running',
	#package : 'Jsonnet',
	#tag : 'Running'
}

{ #category : 'evaluating' }
JsonnetCodeInput >> nodeForFile: aString [

	^ (JsonnetProgram fromSource: text named: aString) root
]
