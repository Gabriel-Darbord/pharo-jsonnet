"
I read the arguments of the command `jsonnet`. The names of the options are those of the reference implementation, where both have the option.

```smalltalk
(JsonnetOptions from: #( '--ext-str' 'stage=test' 'a.jsonnet' )) files
```

I signal a JsonnetCommandError when I do not know an option or when it has no value.
"
Class {
	#name : 'JsonnetOptions',
	#superclass : 'Object',
	#instVars : [
		'flags',
		'values',
		'files'
	],
	#category : 'Jsonnet-CommandLine-Commands',
	#package : 'Jsonnet-CommandLine',
	#tag : 'Commands'
}

{ #category : 'accessing' }
JsonnetOptions class >> flagNames [
	"Answer the options that have no value."

	^ #( '--help' '--exec' '--string' '--multi' '--yaml-stream' )
]

{ #category : 'instance creation' }
JsonnetOptions class >> from: arguments [

	^ self new
		  readFrom: arguments readStream;
		  yourself
]

{ #category : 'accessing' }
JsonnetOptions class >> help [

	^ 'Evaluate a Jsonnet program and write its result.

Usage: jsonnet [options] FILE
       jsonnet [options] --exec CODE

FILE is relative to the root. With - or without FILE, the program comes from the standard input.

  -h, --help               Write this text
  -e, --exec               FILE is the text of a program

Result:
  -S, --string             Write a string as it is, not as JSON
      --multi              The program answers an object with a file in each field. Write one JSON
                           object with the text of each file. No file is written
  -y, --yaml-stream        The program answers an array. Write a YAML document for each element

Inputs:
  -V, --ext-str N=TEXT     Let std.extVar(N) answer a string
      --ext-code N=CODE    Let std.extVar(N) answer the value of an expression
  -A, --tla-str N=TEXT     Give a string to the parameter N of the program
      --tla-code N=CODE    Give the value of an expression to the parameter N
      --ext-str-file, --ext-code-file, --tla-str-file, --tla-code-file N=FILE
                           The same, with the content of a file. FILE is relative to the root

Imports:
      --root DIR           Imports read files below DIR only. Without it, below the working directory
  -J, --jpath DIR          Look for imports in DIR too. The last one given comes first

Limits:
  -s, --max-stack N        How deep the evaluation can go
      --max-steps N        How many steps the evaluation can take
  -t, --max-trace N        How many lines a stack trace shows, 0 for all
' withUnixLineEndings
]

{ #category : 'accessing' }
JsonnetOptions class >> shortNames [
	"Answer the options that have a short name too."

	^ Dictionary newFromPairs: #( '-h' '--help' '-e' '--exec' '-S' '--string' '-y' '--yaml-stream' '-J' '--jpath' '-V' '--ext-str' '-A'
		   '--tla-str' '-s' '--max-stack' '-t' '--max-trace' )
]

{ #category : 'accessing' }
JsonnetOptions class >> valueNames [
	"Answer the options that have a value."

	^ #( '--ext-str' '--ext-str-file' '--ext-code' '--ext-code-file' '--tla-str' '--tla-str-file' '--tla-code' '--tla-code-file' '--root'
	     '--jpath' '--max-stack' '--max-steps' '--max-trace' )
]

{ #category : 'private' }
JsonnetOptions >> directoryNamed: aString [

	| directory |
	directory := FileSystem disk workingDirectory resolveString: aString.
	directory isDirectory ifFalse: [ self fail: 'There is no directory {1}.' with: { aString } ].
	^ directory
]

{ #category : 'private' }
JsonnetOptions >> fail: aString with: arguments [

	JsonnetCommandError signal: (aString format: arguments)
]

{ #category : 'accessing' }
JsonnetOptions >> file [
	"Answer the only argument that belongs to no option, or `-` when there is none."

	files size > 1 ifTrue: [ self fail: 'There can be one FILE, not {1}.' with: { files size } ].
	^ files ifEmpty: [ '-' ] ifNotEmpty: #first
]

{ #category : 'accessing' }
JsonnetOptions >> files [
	"Answer the arguments that belong to no option."

	^ files
]

{ #category : 'accessing' }
JsonnetOptions >> hasFlag: aString [

	^ flags includes: aString
]

{ #category : 'private' }
JsonnetOptions >> importOf: aFileName with: aKeyword [
	"Answer an expression that imports a file."

	^ String streamContents: [ :stream |
			  stream
				  << aKeyword;
				  space.
			  JsonnetJSONWriter write: aFileName on: stream ]
]

{ #category : 'initialization' }
JsonnetOptions >> initialize [

	super initialize.
	flags := Set new.
	values := Dictionary new.
	files := OrderedCollection new
]

{ #category : 'accessing' }
JsonnetOptions >> inputsOf: aString do: aBlock [
	"Evaluate aBlock with the name and the text of each input. The reference implementation takes an input without a text from the environment, which I do not read."

	(self valuesOf: aString) do: [ :each |
			(each includes: $=) ifFalse: [ self fail: 'The option {1} needs NAME=VALUE, not {2}.' with: { aString. each } ].
			aBlock value: (each copyUpTo: $=) value: (each copyAfter: $=) ]
]

{ #category : 'accessing' }
JsonnetOptions >> interpreter [
	"Answer an interpreter with my inputs, my limits and my resolver."

	| interpreter |
	interpreter := JsonnetInterpreter new
		               limits: self limits;
		               resolver: self resolver;
		               yourself.
	self
		inputsOf: '--ext-str' do: [ :name :text | interpreter externalVariable: name string: text ];
		inputsOf: '--ext-code' do: [ :name :text | interpreter externalVariable: name code: text ];
		inputsOf: '--ext-str-file'
		do: [ :name :text | interpreter externalVariable: name code: (self importOf: text with: 'importstr') ];
		inputsOf: '--ext-code-file'
		do: [ :name :text | interpreter externalVariable: name code: (self importOf: text with: 'import') ];
		inputsOf: '--tla-str' do: [ :name :text | interpreter topLevelArgument: name string: text ];
		inputsOf: '--tla-code' do: [ :name :text | interpreter topLevelArgument: name code: text ];
		inputsOf: '--tla-str-file'
		do: [ :name :text | interpreter topLevelArgument: name code: (self importOf: text with: 'importstr') ];
		inputsOf: '--tla-code-file'
		do: [ :name :text | interpreter topLevelArgument: name code: (self importOf: text with: 'import') ].
	^ interpreter
]

{ #category : 'accessing' }
JsonnetOptions >> limits [

	| limits |
	limits := JsonnetLimits new.
	^ limits
		  stack: (self numberOf: '--max-stack' ifAbsent: [ limits stack ]);
		  steps: (self numberOf: '--max-steps' ifAbsent: [ limits steps ]);
		  yourself
]

{ #category : 'accessing' }
JsonnetOptions >> numberOf: aString ifAbsent: aBlock [

	| text |
	text := (self valuesOf: aString) ifEmpty: [ ^ aBlock value ] ifNotEmpty: #last.
	(text isNotEmpty and: [ text allSatisfy: [ :each | each between: $0 and: $9 ] ]) ifFalse: [
		self fail: 'The option {1} needs a number, not {2}.' with: { aString. text } ].
	^ text asInteger
]

{ #category : 'reading' }
JsonnetOptions >> readFrom: aStream [

	[ aStream atEnd ] whileFalse: [
			| word name |
			word := aStream next.
			name := self class shortNames at: word ifAbsent: [ word ].
			(name = '-' or: [ (name beginsWith: '-') not ])
				ifTrue: [ files add: name ]
				ifFalse: [ self readOption: name from: aStream ] ]
]

{ #category : 'reading' }
JsonnetOptions >> readOption: aString from: aStream [

	(self class flagNames includes: aString) ifTrue: [
			flags add: aString.
			^ self ].
	(self class valueNames includes: aString) ifFalse: [ self fail: 'There is no option {1}.' with: { aString } ].
	aStream atEnd ifTrue: [ self fail: 'The option {1} needs a value.' with: { aString } ].
	(values at: aString ifAbsentPut: [ OrderedCollection new ]) add: aStream next
]

{ #category : 'accessing' }
JsonnetOptions >> resolver [
	"Answer a resolver for the root and the library directories."

	| resolver |
	resolver := JsonnetDirectoryResolver on: (self directoryNamed: ((self valuesOf: '--root') ifEmpty: [ '.' ] ifNotEmpty: #last)).
	(self valuesOf: '--jpath') do: [ :each | resolver addLibrary: (self directoryNamed: each) named: each ].
	^ resolver
]

{ #category : 'accessing' }
JsonnetOptions >> valuesOf: aString [
	"Answer the values of an option, in their order."

	^ values at: aString ifAbsent: [ #(  ) ]
]
