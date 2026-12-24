"
I find the files that a program imports. Without me a program cannot import anything.

A path is looked up next to the file that imports it, and then in my library paths, the one that was added last first. I answer a JsonnetSourceFile, which has a name and an identity:

- the name is what a stack trace shows, and what the imports of the file are relative to;
- the identity says which file it is. Two names with the same identity are read once.

A subclass implements #fileNamed:. It must not open the file: a run asks for the content only when it needs it and its limits allow it.
"
Class {
	#name : 'JsonnetResolver',
	#superclass : 'Object',
	#instVars : [
		'libraryPaths'
	],
	#category : 'Jsonnet-Importing',
	#package : 'Jsonnet',
	#tag : 'Importing'
}

{ #category : 'paths' }
JsonnetResolver class >> directoryOf: aFileName [
	"Answer aFileName up to its last slash."

	^ aFileName first: (aFileName lastIndexOf: $/)
]

{ #category : 'paths' }
JsonnetResolver class >> normalize: aString [
	"Answer the segments of a path without `.`, and without `..` where a segment comes before it."

	| segments |
	segments := OrderedCollection new.
	(aString splitOn: $/) do: [ :each |
			(each isEmpty or: [ each = '.' ]) ifFalse: [
					(each = '..' and: [ segments isNotEmpty and: [ segments last ~= '..' ] ])
						ifTrue: [ segments removeLast ]
						ifFalse: [ segments add: each ] ] ].
	^ segments
]

{ #category : 'accessing' }
JsonnetResolver >> addLibraryPath: aString [
	"Look for imports in aString too, before the paths that I have already."

	libraryPaths addFirst: (self withSlash: aString)
]

{ #category : 'private' }
JsonnetResolver >> candidatesFor: aPath from: aFileName [
	"Answer the names that aPath can have."

	aPath first = $/ ifTrue: [ ^ { aPath } ].
	^ { ((self class directoryOf: aFileName) , aPath) } , (libraryPaths collect: [ :each | each , aPath ])
]

{ #category : 'private' }
JsonnetResolver >> fail: aString [

	JsonnetImportError signal: aString
]

{ #category : 'resolving' }
JsonnetResolver >> fileNamed: aString [
	"Answer the JsonnetSourceFile with this name, or nil when there is none."

	^ self subclassResponsibility
]

{ #category : 'initialization' }
JsonnetResolver >> initialize [

	super initialize.
	libraryPaths := OrderedCollection new
]

{ #category : 'accessing' }
JsonnetResolver >> libraryPaths [

	^ libraryPaths
]

{ #category : 'resolving' }
JsonnetResolver >> resolve: aPath from: aFileName [
	"Answer the JsonnetSourceFile that aPath means in the file aFileName, or signal a JsonnetImportError. Nothing is opened."

	aPath ifEmpty: [ self fail: 'the empty string is not a valid filename' ].
	(self candidatesFor: aPath from: aFileName) do: [ :each |
			each last = $/ ifTrue: [ self fail: 'attempted to import a directory' ].
			(self fileNamed: each) ifNotNil: [ :file | ^ file ] ].
	self fail: 'no match locally or in the Jsonnet library paths.'
]

{ #category : 'private' }
JsonnetResolver >> withSlash: aString [

	^ (aString isEmpty or: [ aString last = $/ ])
		  ifTrue: [ aString ]
		  ifFalse: [ aString , '/' ]
]
