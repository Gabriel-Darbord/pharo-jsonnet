"
I find files on disk, below the directories that I was given and nowhere else.

```smalltalk
JsonnetDirectoryResolver on: 'config' asFileReference
```

I refuse a path that leaves its directory, by `..`, by an absolute path or by a symbolic link, and I do so before the file is opened. My names are relative to my first directory. A library directory has a prefix, which is a part of the names of its files.

I check the path and then open it. A program that changes the directory at the same time could put a link there in between: I do not protect against that.
"
Class {
	#name : 'JsonnetDirectoryResolver',
	#superclass : 'JsonnetResolver',
	#instVars : [
		'directories'
	],
	#category : 'Jsonnet-Importing',
	#package : 'Jsonnet',
	#tag : 'Importing'
}

{ #category : 'instance creation' }
JsonnetDirectoryResolver class >> on: aFileReference [
	"Answer a resolver for the files below a directory, which must exist."

	^ self new
		  setDirectory: aFileReference;
		  yourself
]

{ #category : 'accessing' }
JsonnetDirectoryResolver >> addLibrary: aFileReference named: aString [
	"Look for imports in aFileReference too, before the directories that I have already. aString comes first in the names of its files."

	| prefix |
	prefix := self withSlash: aString.
	prefix ifEmpty: [ ^ self error: 'A library directory needs a name.' ].
	directories at: prefix put: (self realReferenceOf: aFileReference asFileReference asAbsolute).
	self addLibraryPath: prefix
]

{ #category : 'private' }
JsonnetDirectoryResolver >> failOutside [

	self fail: 'the path is outside of the directories that imports may read'
]

{ #category : 'resolving' }
JsonnetDirectoryResolver >> fileNamed: aString [

	| prefix segments reference |
	(aString includes: Character null) ifTrue: [ self fail: 'a path cannot have a null character' ].
	prefix := self prefixOf: aString.
	segments := self segmentsOf: (aString allButFirst: prefix size).
	reference := self referenceOf: segments below: (directories at: prefix).
	reference ifNil: [ ^ nil ].
	reference isDirectory ifTrue: [ self fail: 'attempted to import a directory' ].
	reference isRegular ifFalse: [ self fail: 'it is not a regular file' ].
	^ JsonnetSourceFile
		  named: aString
		  identity: reference fullName
		  size: reference size
		  reader: [ :limit | self read: reference atMost: limit ]
]

{ #category : 'initialization' }
JsonnetDirectoryResolver >> initialize [

	super initialize.
	directories := OrderedDictionary new
]

{ #category : 'private' }
JsonnetDirectoryResolver >> isUnsafe: aSegment [
	"On Windows a segment can name a drive or have separators of its own."

	^ OSPlatform current isWindows and: [ aSegment includesAnyOf: '\:' ]
]

{ #category : 'private' }
JsonnetDirectoryResolver >> prefixOf: aString [
	"Answer the prefix of the directory that has the file aString. The longest one wins."

	| prefixes |
	prefixes := directories keys select: [ :each | aString beginsWith: each ].
	prefixes := prefixes asSortedCollection: [ :a :b | a size >= b size ].
	(prefixes first isEmpty and: [ aString beginsWith: '/' ]) ifTrue: [ self failOutside ].
	^ prefixes first
]

{ #category : 'private' }
JsonnetDirectoryResolver >> read: aFileReference atMost: aNumber [
	"A file is read in parts, because its size does not say how much there is to read when it is a device or when it grows."

	^ [
		  aFileReference binaryReadStreamDo: [ :stream |
				  ByteArray streamContents: [ :bytes |
						  [ stream atEnd or: [ bytes position >= aNumber ] ] whileFalse: [
							  bytes nextPutAll: (stream next: (65536 min: aNumber - bytes position)) ] ] ] ]
		  on: FileException
		  do: [ self fail: 'the file cannot be read' ]
]

{ #category : 'private' }
JsonnetDirectoryResolver >> realReferenceOf: aFileReference [

	^ self realReferenceOf: aFileReference path segments from: aFileReference fileSystem root
]

{ #category : 'private' }
JsonnetDirectoryResolver >> realReferenceOf: segments from: aDirectory [
	"Follow the symbolic links one by one. aDirectory has none."

	| remaining current links |
	remaining := segments asOrderedCollection.
	current := aDirectory.
	links := 0.
	[ remaining isEmpty ] whileFalse: [
			| next |
			next := self referenceAt: remaining removeFirst in: current.
			next isSymlink
				ifFalse: [ current := next ]
				ifTrue: [
						| target |
						(links := links + 1) > 40 ifTrue: [ self fail: 'there are too many symbolic links' ].
						target := self targetOf: next.
						(target beginsWith: '/') ifTrue: [ current := current fileSystem root ].
						remaining addAllFirst: ((target splitOn: $/) reject: [ :each | each isEmpty or: [ each = '.' ] ]) ] ].
	^ current
]

{ #category : 'private' }
JsonnetDirectoryResolver >> referenceAt: aSegment in: aDirectory [

	| reference |
	aSegment = '..' ifTrue: [ ^ aDirectory parent ].
	reference := FileReference fileSystem: aDirectory fileSystem path: aDirectory path / aSegment.
	(reference isSymlink or: [ reference exists ]) ifFalse: [ FileDoesNotExistException signalWith: reference ].
	^ reference
]

{ #category : 'private' }
JsonnetDirectoryResolver >> referenceOf: segments below: aDirectory [
	"Answer the file without any symbolic link in its path, or nil when there is none."

	| real |
	real := [ self realReferenceOf: segments from: aDirectory ]
		        on: FileDoesNotExistException
		        do: [ ^ nil ].
	(aDirectory = real or: [ aDirectory contains: real ]) ifFalse: [ self failOutside ].
	^ real
]

{ #category : 'private' }
JsonnetDirectoryResolver >> segmentsOf: aPath [
	"The path must stay inside as it is written, and the links that it goes through are checked later."

	| segments |
	segments := self class normalize: aPath.
	(segments isNotEmpty and: [ segments first = '..' ]) ifTrue: [ self failOutside ].
	(segments anySatisfy: [ :each | self isUnsafe: each ]) ifTrue: [ self failOutside ].
	^ (aPath splitOn: $/) reject: [ :each | each isEmpty or: [ each = '.' ] ]
]

{ #category : 'initialization' }
JsonnetDirectoryResolver >> setDirectory: aFileReference [

	directories at: '' put: (self realReferenceOf: aFileReference asFileReference asAbsolute)
]

{ #category : 'private' }
JsonnetDirectoryResolver >> targetOf: aLink [
	"Answer the path in a symbolic link as it is written. FileReference>>targetPath makes it relative to the working directory, which is wrong."

	^ aLink symlinkEntry statAttributes first
]
