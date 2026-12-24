"
I say what is wrong with the arguments of the command `jsonnet`.
"
Class {
	#name : 'JsonnetCommandError',
	#superclass : 'Error',
	#category : 'Jsonnet-CommandLine-Commands',
	#package : 'Jsonnet-CommandLine',
	#tag : 'Commands'
}

{ #category : 'accessing' }
JsonnetCommandError >> reportWithLines: aNumber [

	^ String streamContents: [ :stream |
			  stream
				  << self messageText;
				  << ' See --help.';
				  lf ]
]
