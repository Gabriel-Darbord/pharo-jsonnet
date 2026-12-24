"
I test that imports stay in their directories. I use a private temporary directory on disk, because a file system in memory has no symbolic links.
"
Class {
	#name : 'JsonnetDirectoryResolverTest',
	#superclass : 'TestCase',
	#instVars : [
		'directory',
		'resolver'
	],
	#category : 'Jsonnet-Tests-Evaluation',
	#package : 'Jsonnet-Tests',
	#tag : 'Evaluation'
}

{ #category : 'asserting' }
JsonnetDirectoryResolverTest >> assert: aPath failsWith: aString [

	self
		should: [ resolver resolve: aPath from: 'main' ]
		raise: JsonnetImportError
		whoseDescriptionIncludes: aString
		description: 'The import must be refused'
]

{ #category : 'asserting' }
JsonnetDirectoryResolverTest >> assertOutside: aPath [

	self assert: aPath failsWith: 'the path is outside of the directories that imports may read'
]

{ #category : 'private' }
JsonnetDirectoryResolverTest >> ffiSymlink: aTarget to: aName [

	^ self ffiCall: #( int symlink #( String aTarget #, String aName ) ) library: LibC
]

{ #category : 'private' }
JsonnetDirectoryResolverTest >> link: aPath to: aTarget [
	"Make a symbolic link with the C library, as Pharo has no message for it. Skip the test where there is none."

	| result |
	OSPlatform current isWindows ifTrue: [ self skip: 'There is no symlink() on Windows' ].
	result := self ffiSymlink: aTarget to: (directory resolveString: aPath) fullName.
	self assert: result equals: 0
]

{ #category : 'running' }
JsonnetDirectoryResolverTest >> setUp [

	super setUp.
	directory := FileReference newTempFilePrefix: 'jsonnet' suffix: ''.
	(directory / 'root' / 'lib') ensureCreateDirectory.
	(directory / 'outside') ensureCreateDirectory.
	self write: '"secret"' to: 'outside/secret'.
	self write: 'import "lib/a"' to: 'root/main'.
	self write: '"a"' to: 'root/lib/a'.
	resolver := JsonnetDirectoryResolver on: directory / 'root'
]

{ #category : 'running' }
JsonnetDirectoryResolverTest >> tearDown [

	directory ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
JsonnetDirectoryResolverTest >> testDirectoryThatIsALink [

	self link: 'link' to: 'root'.
	resolver := JsonnetDirectoryResolver on: directory / 'link'.
	self assert: ((resolver resolve: 'lib/a' from: 'main') readAtMost: 9) asString equals: '"a"'.
	self assertOutside: '../outside/secret'
]

{ #category : 'tests' }
JsonnetDirectoryResolverTest >> testLibraryDirectory [

	(directory / 'vendor') ensureCreateDirectory.
	self write: 'std.thisFile' to: 'vendor/v'.
	self write: '"vendor"' to: 'vendor/a'.
	self write: '"other"' to: 'vendor/main'.
	resolver addLibrary: directory / 'vendor' named: 'vendor'.
	self assert: (resolver resolve: 'v' from: 'main') name equals: 'vendor/v'.
	self assert: ((resolver resolve: 'main' from: 'main') readAtMost: 99) asString equals: 'import "lib/a"'.
	self assert: ((resolver resolve: 'a' from: 'main') readAtMost: 99) asString equals: '"vendor"'.
	self assertOutside: 'vendor/../../outside/secret'
]

{ #category : 'tests' }
JsonnetDirectoryResolverTest >> testLinkToItself [

	self link: 'root/loop' to: 'loop'.
	self assert: 'loop' failsWith: 'there are too many symbolic links'
]

{ #category : 'tests' }
JsonnetDirectoryResolverTest >> testLinksInside [

	self link: 'root/alias' to: 'lib/a'.
	self link: 'root/out-and-in' to: '../root/lib'.
	self assert: (resolver resolve: 'alias' from: 'main') identity equals: (resolver resolve: 'lib/a' from: 'main') identity.
	self assert: ((resolver resolve: 'out-and-in/a' from: 'main') readAtMost: 9) asString equals: '"a"'
]

{ #category : 'tests' }
JsonnetDirectoryResolverTest >> testLinksThatLeaveTheDirectory [

	self link: 'root/file' to: '../outside/secret'.
	self link: 'root/absolute' to: (directory / 'outside' / 'secret') fullName.
	self link: 'root/folder' to: '../outside'.
	self link: 'root/chain' to: 'folder/secret'.
	#( 'file' 'absolute' 'folder/secret' 'chain' 'lib/../folder/secret' ) do: [ :each | self assertOutside: each ].
	self assert: 'folder/none' failsWith: 'no match locally'
]

{ #category : 'tests' }
JsonnetDirectoryResolverTest >> testMissingFileAndDirectory [

	self assert: 'none' failsWith: 'no match locally'.
	self assert: 'none/../lib/a' failsWith: 'no match locally'.
	self assert: 'lib' failsWith: 'attempted to import a directory'
]

{ #category : 'tests' }
JsonnetDirectoryResolverTest >> testPathsInside [

	| file |
	file := resolver resolve: './lib/../lib//a' from: 'main'.
	self assert: file name equals: './lib/../lib//a'.
	self assert: file identity equals: (resolver resolve: 'a' from: 'lib/b') identity.
	self assert: (file readAtMost: 100) asString equals: '"a"'
]

{ #category : 'tests' }
JsonnetDirectoryResolverTest >> testPathsThatLeaveTheDirectory [

	self assertOutside: '../outside/secret'.
	self assertOutside: 'lib/../../outside/secret'.
	self assertOutside: '../root/lib/a'.
	self assertOutside: (directory / 'outside' / 'secret') fullName.
	self assertOutside: (directory / 'root' / 'lib' / 'a') fullName.
	self assertOutside: '/etc/passwd'
]

{ #category : 'tests' }
JsonnetDirectoryResolverTest >> testRejectedImportOpensNothing [

	| interpreter |
	resolver := JsonnetRecordingResolver on: directory / 'root'.
	self link: 'root/link' to: '../outside/secret'.
	interpreter := JsonnetInterpreter new
		               resolver: resolver;
		               yourself.
	#( '../outside/secret' 'link' ) do: [ :each |
			self
				should: [ interpreter evaluate: ('importstr "{1}"' format: { each }) ]
				raise: JsonnetRuntimeError
				whoseDescriptionIncludes: 'the path is outside'
				description: 'The import must be refused' ].
	self assertEmpty: resolver openedFiles.
	self assert: (interpreter evaluate: 'import "main"') equals: 'a'.
	self assert: resolver openedFiles asArray equals: #( 'main' 'a' )
]

{ #category : 'tests' }
JsonnetDirectoryResolverTest >> testRunFile [

	| interpreter |
	interpreter := JsonnetInterpreter new
		               resolver: resolver;
		               yourself.
	self assert: (interpreter evaluateFile: 'main') equals: 'a'.
	self assert: (interpreter runFile: 'main') importCount equals: 2
]

{ #category : 'tests' }
JsonnetDirectoryResolverTest >> testUnreadableFile [
	"The file is there when it is resolved, and gone when it is read."

	| file |
	file := resolver resolve: 'lib/a' from: 'main'.
	(directory / 'root' / 'lib' / 'a') delete.
	self
		should: [ file readAtMost: 9 ]
		raise: JsonnetImportError
		whoseDescriptionIncludes: 'the file cannot be read'
		description: 'The import must be refused'
]

{ #category : 'private' }
JsonnetDirectoryResolverTest >> write: aString to: aPath [

	(directory resolveString: aPath) writeStreamDo: [ :stream | stream nextPutAll: aString ]
]
