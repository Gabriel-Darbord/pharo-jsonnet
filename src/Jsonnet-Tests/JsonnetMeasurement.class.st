"
I measure this interpreter on the programs of `tools/measure/programs`. The Go program `tools/measure` does the same with go-jsonnet, and `docs/limits.md` has the results of both.

```
JsonnetMeasurement new report ""the rows of a table""
```
"
Class {
	#name : 'JsonnetMeasurement',
	#superclass : 'Object',
	#category : 'Jsonnet-Tests-Comparison',
	#package : 'Jsonnet-Tests',
	#tag : 'Comparison'
}

{ #category : 'running' }
JsonnetMeasurement >> allocatedBytesOf: aBlock [
	"Parameter 34 is the number of bytes that the image has allocated since it started."

	| before |
	before := Smalltalk vm parameterAt: 34.
	aBlock value.
	^ (Smalltalk vm parameterAt: 34) - before
]

{ #category : 'accessing' }
JsonnetMeasurement >> directory [

	^ JsonnetRepository fileNamed: 'tools/measure/programs'
]

{ #category : 'running' }
JsonnetMeasurement >> millisecondsOf: aBlock [
	"The fastest of ten runs, with the garbage collections that a run needs."

	^ ((1 to: 10) collect: [ :run |
			   Smalltalk garbageCollect.
			   aBlock millisecondsToRun ]) min
]

{ #category : 'accessing' }
JsonnetMeasurement >> programs [

	^ (self directory files select: [ :each | each extension = 'jsonnet' ]) sorted: #basename ascending
]

{ #category : 'running' }
JsonnetMeasurement >> report [

	^ String lf join: (self programs collect: [ :each | self rowFor: each ])
]

{ #category : 'running' }
JsonnetMeasurement >> resultOf: aFileReference [
	"A run ends when its JSON is written, as the one of go-jsonnet does."

	| result |
	result := JsonnetInterpreter new
		          resolver: (JsonnetDirectoryResolver on: self directory);
		          runFile: aFileReference basename.
	result json.
	^ result
]

{ #category : 'running' }
JsonnetMeasurement >> rowFor: aFileReference [
	"The program itself is one of the files that a run reads. go-jsonnet reads it without its importer, so I do not count it."

	| result bytes milliseconds |
	result := self resultOf: aFileReference.
	milliseconds := self millisecondsOf: [ self resultOf: aFileReference ].
	bytes := self allocatedBytesOf: [ self resultOf: aFileReference ].
	^ '| {1} | {2} ms | {3} | {4} MB | {5} |' format: {
			  aFileReference basename.
			  milliseconds.
			  (result importCount - 1).
			  (bytes / 1000000 printShowingDecimalPlaces: 1).
			  result steps }
]
