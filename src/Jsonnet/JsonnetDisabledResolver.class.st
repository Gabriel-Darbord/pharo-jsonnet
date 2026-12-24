"
I refuse every import. I am what an interpreter has at first.
"
Class {
	#name : 'JsonnetDisabledResolver',
	#superclass : 'JsonnetResolver',
	#category : 'Jsonnet-Importing',
	#package : 'Jsonnet',
	#tag : 'Importing'
}

{ #category : 'resolving' }
JsonnetDisabledResolver >> fileNamed: aString [

	^ self fail: 'imports are not enabled.'
]

{ #category : 'resolving' }
JsonnetDisabledResolver >> resolve: aPath from: aFileName [

	^ self fail: 'imports are not enabled.'
]
