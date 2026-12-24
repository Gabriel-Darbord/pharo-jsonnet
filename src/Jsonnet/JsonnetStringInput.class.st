"
My text is the value.
"
Class {
	#name : 'JsonnetStringInput',
	#superclass : 'JsonnetInput',
	#category : 'Jsonnet-Running',
	#package : 'Jsonnet',
	#tag : 'Running'
}

{ #category : 'evaluating' }
JsonnetStringInput >> nodeForFile: aString [

	^ JsonnetLiteralNode new
		  value: text;
		  yourself
]
