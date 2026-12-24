"
I am the command `jsonnet` of a headless image. I evaluate a program and write its result.

```
pharo Pharo.image jsonnet --ext-str stage=production service.jsonnet
```

The result goes to the standard output, and nothing else does. The lines of std.trace, and the report of an error, go to the standard error. After an error the exit status is 1 and the standard output is empty.

A program can import the files below the root, which is the working directory unless `--root` names another one, and those below the directories of `--jpath`. The file of the program is relative to the root too. I read no environment variable, and I write no file: `--multi` answers the files of the program as one JSON object.
"
Class {
	#name : 'JsonnetCommand',
	#superclass : 'ClapPharoApplication',
	#instVars : [
		'options'
	],
	#category : 'Jsonnet-CommandLine-Commands',
	#package : 'Jsonnet-CommandLine',
	#tag : 'Commands'
}

{ #category : 'command line' }
JsonnetCommand class >> commandSpecification [

	<commandline>
	^ (ClapCommandSpec id: #jsonnet)
		  description: 'Evaluate a Jsonnet program and write its result. See jsonnet --help';
		  commandClass: self;
		  add: ((JsonnetArgumentsSpec id: #ARGUMENTS)
				   description: 'The options and the file of the program';
				   defaultValue: [ #(  ) ];
				   yourself);
		  yourself
]

{ #category : 'accessing' }
JsonnetCommand >> arguments [
	"The arguments come as bytes."

	^ (self positional: #ARGUMENTS) collect: [ :each | each asByteArray utf8Decoded ] as: Array
]

{ #category : 'executing' }
JsonnetCommand >> documents [

	^ self isString
		  ifTrue: [ self result stringDocuments ]
		  ifFalse: [ self result documents ]
]

{ #category : 'execution' }
JsonnetCommand >> execute [

	| text lines |
	lines := JsonnetRuntimeError maximumLines.
	text := [
	        options := JsonnetOptions from: self arguments.
	        lines := options numberOf: '--max-trace' ifAbsent: [ lines ].
	        self text ]
		        on: JsonnetCommandError , JsonnetError
		        do: [ :error |
				        self write: (error reportWithLines: lines) on: self context binaryStderr.
				        self context exitFailure ].
	self write: text on: self context binaryStdout
]

{ #category : 'executing' }
JsonnetCommand >> files [

	^ self isString
		  ifTrue: [ self result stringFiles ]
		  ifFalse: [ self result files ]
]

{ #category : 'testing' }
JsonnetCommand >> isString [

	^ options hasFlag: '--string'
]

{ #category : 'executing' }
JsonnetCommand >> result [

	| interpreter |
	interpreter := options interpreter.
	interpreter traceDo: [ :line | self write: line , String lf on: self context binaryStderr ].
	(options hasFlag: '--exec') ifTrue: [ ^ interpreter run: options file named: '<cmdline>' ].
	^ options file = '-'
		  ifTrue: [ interpreter run: self context stdin upToEnd named: '<stdin>' ]
		  ifFalse: [ interpreter runFile: options file ]
]

{ #category : 'executing' }
JsonnetCommand >> text [
	"Answer the whole output, so that an error leaves none of it."

	(options hasFlag: '--help') ifTrue: [ ^ JsonnetOptions help ].
	(options hasFlag: '--multi') ifTrue: [ ^ self textOfFiles: self files ].
	(options hasFlag: '--yaml-stream') ifTrue: [ ^ self textOfDocuments: self documents ].
	^ self textOf: self result
]

{ #category : 'executing' }
JsonnetCommand >> textOf: aResult [

	^ (self isString
		   ifTrue: [ aResult string ]
		   ifFalse: [ aResult json ]) , String lf
]

{ #category : 'executing' }
JsonnetCommand >> textOfDocuments: texts [

	texts ifEmpty: [ ^ '' ].
	^ String streamContents: [ :stream |
			  texts do: [ :each |
					  stream
						  << '---';
						  lf;
						  << each;
						  lf ].
			  stream
				  << '...';
				  lf ]
]

{ #category : 'executing' }
JsonnetCommand >> textOfFiles: files [
	"Answer an object with the text of each file under its name."

	^ String streamContents: [ :stream |
		  stream nextPut: ${.
		  files associations
			  do: [ :each |
					  stream
						  lf;
						  space: 3.
					  JsonnetJSONWriter write: each key on: stream.
					  stream << ': '.
					  JsonnetJSONWriter write: each value on: stream ]
			  separatedBy: [ stream nextPut: $, ].
		  stream
			  lf;
			  nextPut: $};
			  lf ]
]

{ #category : 'private' }
JsonnetCommand >> write: aString on: aBinaryStream [
	"The ends of lines stay as they are."

	aBinaryStream
		nextPutAll: aString utf8Encoded;
		flush
]
