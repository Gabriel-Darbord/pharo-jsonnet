"
I take all the arguments of a command as they are, those with a dash too. JsonnetOptions reads them: Clap accepts an option only once, and `--ext-str` can come many times.
"
Class {
	#name : 'JsonnetArgumentsSpec',
	#superclass : 'ClapPositional',
	#category : 'Jsonnet-CommandLine-Commands',
	#package : 'Jsonnet-CommandLine',
	#tag : 'Commands'
}

{ #category : 'matching - testing' }
JsonnetArgumentsSpec >> canMatchWith: aString [

	^ true
]

{ #category : 'initialization' }
JsonnetArgumentsSpec >> initialize [

	super initialize.
	self multiple: true
]
