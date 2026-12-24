"
I find the files of the repository that are not code, such as the official suite.

```smalltalk
JsonnetRepository directory / 'conformance'
```
"
Class {
	#name : 'JsonnetRepository',
	#superclass : 'Object',
	#category : 'Jsonnet-Tests-Conformance',
	#package : 'Jsonnet-Tests',
	#tag : 'Conformance'
}

{ #category : 'accessing' }
JsonnetRepository class >> directory [
	"Loading keeps only the packages, so I look for the directory they come from: the clone when Iceberg has one, else the directory that Metacello loaded."

	| registration description |
	(IceRepository registeredRepositoryIncludingPackage: self package) ifNotNil: [ :repository |
		repository location ifNotNil: [ :directory | ^ directory asFileReference ] ].
	registration := MetacelloProjectRegistration
		                registrationForClassNamed: 'BaselineOfJsonnet'
		                ifAbsent: [ ^ self error: 'Jsonnet was not loaded with its baseline: where is its repository?' ].
	description := registration repositoryDescriptions first.
	(#( 'tonel' 'filetree' ) includes: (description copyUpTo: $:)) ifFalse: [ ^ self error: 'No directory in ' , description ].
	^ ((description copyAfter: $:) withoutPrefix: '//') asFileReference parent
]

{ #category : 'accessing' }
JsonnetRepository class >> fileNamed: aPath [

	| file |
	file := self directory resolveString: aPath.
	file exists ifFalse: [ ^ self error: 'There is no file ' , file fullName ].
	^ file
]
