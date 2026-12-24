"
I am a local of an object: { local a = 1 }.
"
Class {
	#name : 'JsonnetLocalMember',
	#superclass : 'JsonnetMember',
	#instVars : [
		'name'
	],
	#category : 'Jsonnet-Syntax',
	#package : 'Jsonnet',
	#tag : 'Syntax'
}

{ #category : 'desugaring' }
JsonnetLocalMember >> binding [

	^ JsonnetBinding new
		  name: name;
		  expression: (body desugaredInObject: true);
		  yourself
]

{ #category : 'testing' }
JsonnetLocalMember >> isLocal [

	^ true
]

{ #category : 'accessing' }
JsonnetLocalMember >> name [

	^ name
]

{ #category : 'accessing' }
JsonnetLocalMember >> name: aString [

	name := aString
]
