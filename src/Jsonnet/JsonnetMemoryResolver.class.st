"
I find files that are in memory, for tests and for programs that come from a database.

```smalltalk
(JsonnetMemoryResolver files: { 'lib/a.libsonnet' -> '{ a: 1 }' }) resolve: 'a.libsonnet' from: 'lib/b.libsonnet'
```

My keys are paths with `/`, and my values are strings or byte arrays.
"
Class {
	#name : 'JsonnetMemoryResolver',
	#superclass : 'JsonnetResolver',
	#instVars : [
		'files'
	],
	#category : 'Jsonnet-Importing',
	#package : 'Jsonnet',
	#tag : 'Importing'
}

{ #category : 'instance creation' }
JsonnetMemoryResolver class >> files: associations [
	"Answer a resolver with a file for each association of a path and a content."

	| resolver |
	resolver := self new.
	associations associationsDo: [ :each | resolver at: each key put: each value ].
	^ resolver
]

{ #category : 'accessing' }
JsonnetMemoryResolver >> at: aPath put: aContent [
	"Add a file. aContent is a string or a byte array."

	files at: (self identityOf: aPath) put: (aContent isString
			 ifTrue: [ JsonnetText encode: aContent ]
			 ifFalse: [ aContent ])
]

{ #category : 'resolving' }
JsonnetMemoryResolver >> fileNamed: aString [

	| identity |
	identity := self identityOf: aString.
	^ files
		  at: identity
		  ifPresent: [ :bytes |
				  JsonnetSourceFile
					  named: aString
					  identity: identity
					  size: bytes size
					  reader: [ :limit | bytes first: (limit min: bytes size) ] ]
		  ifAbsent: [ nil ]
]

{ #category : 'private' }
JsonnetMemoryResolver >> identityOf: aPath [
	"An absolute path is another file than the relative one with the same segments."

	| path |
	path := '/' join: (self class normalize: aPath).
	^ (aPath beginsWith: '/')
		  ifTrue: [ '/' , path ]
		  ifFalse: [ path ]
]

{ #category : 'initialization' }
JsonnetMemoryResolver >> initialize [

	super initialize.
	files := Dictionary new
]
