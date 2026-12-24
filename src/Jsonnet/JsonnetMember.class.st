"
I am a member of an object as it is written: a field, a local or an assertion.
"
Class {
	#name : 'JsonnetMember',
	#superclass : 'Object',
	#instVars : [
		'location',
		'body'
	],
	#category : 'Jsonnet-Syntax',
	#package : 'Jsonnet',
	#tag : 'Syntax'
}

{ #category : 'accessing' }
JsonnetMember >> body [

	^ body
]

{ #category : 'accessing' }
JsonnetMember >> body: aNode [

	body := aNode
]

{ #category : 'testing' }
JsonnetMember >> isAssertion [

	^ false
]

{ #category : 'testing' }
JsonnetMember >> isField [

	^ false
]

{ #category : 'testing' }
JsonnetMember >> isLocal [

	^ false
]

{ #category : 'accessing' }
JsonnetMember >> location [

	^ location
]

{ #category : 'accessing' }
JsonnetMember >> location: aLocation [

	location := aLocation
]
