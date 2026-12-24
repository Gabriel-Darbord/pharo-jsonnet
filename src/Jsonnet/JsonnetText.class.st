"
I hold the conversions between text and bytes that Jsonnet defines in its own way: UTF-8 with a replacement character for what is malformed, and the escapes of string literals.

```smalltalk
JsonnetText decode: #[195 169] ""'é'""
```
"
Class {
	#name : 'JsonnetText',
	#superclass : 'Object',
	#category : 'Jsonnet-Values',
	#package : 'Jsonnet',
	#tag : 'Values'
}

{ #category : 'utf-8' }
JsonnetText class >> characterFor: code [

	^ code < 16r110000
		  ifTrue: [ Character value: code ]
		  ifFalse: [ self replacementCharacter ]
]

{ #category : 'private - utf-8' }
JsonnetText class >> continuationsAfter: lead [
	"Answer how many bytes follow a lead byte, or 0 for one that starts no sequence."

	(lead bitAnd: 16rE0) = 16rC0 ifTrue: [ ^ 1 ].
	(lead bitAnd: 16rF0) = 16rE0 ifTrue: [ ^ 2 ].
	(lead bitAnd: 16rF8) = 16rF0 ifTrue: [ ^ 3 ].
	^ 0
]

{ #category : 'utf-8' }
JsonnetText class >> decode: bytes [
	"Answer the text of bytes, a ByteArray, or a ByteString with one character for each byte. A malformed sequence becomes the replacement character, at the place where the reference implementation puts it."

	| size index |
	(self isAscii: bytes) ifTrue: [ ^ bytes asString ].
	size := bytes size.
	index := 1.
	^ String streamContents: [ :stream |
			  [ index <= size ] whileTrue: [
					  | lead extra |
					  lead := (bytes at: index) asInteger.
					  lead < 128
						  ifTrue: [
								  stream nextPut: (Character value: lead).
								  index := index + 1 ]
						  ifFalse: [
								  extra := self continuationsAfter: lead.
								  index := (extra = 0 or: [ index + extra > size ])
									           ifTrue: [
											           stream nextPut: self replacementCharacter.
											           index + 1 ]
									           ifFalse: [
											           self
												           decode: extra
												           after: index
												           in: bytes
												           on: stream ] ] ] ]
]

{ #category : 'private - utf-8' }
JsonnetText class >> decode: extra after: start in: bytes on: aStream [
	"Decode a sequence of a lead byte and extra bytes, and answer the index after what was read."

	| code |
	code := (bytes at: start) asInteger bitAnd: (16r3F bitShift: 0 - extra).
	1 to: extra do: [ :offset |
			| byte |
			byte := (bytes at: start + offset) asInteger.
			(byte bitAnd: 16rC0) = 16r80 ifFalse: [
					aStream nextPut: self replacementCharacter.
					^ start + offset + 1 ].
			code := (code bitShift: 6) + (byte bitAnd: 16r3F) ].
	aStream nextPut: (self characterFor: code).
	^ start + extra + 1
]

{ #category : 'utf-8' }
JsonnetText class >> encode: aString [
	"Answer the UTF-8 bytes of aString."

	| stream |
	(aString isByteString and: [ self isAscii: aString ]) ifTrue: [ ^ aString asByteArray ].
	stream := WriteStream on: (ByteArray new: aString size * 2).
	aString do: [ :each | self encode: each asInteger on: stream ].
	^ stream contents
]

{ #category : 'private - utf-8' }
JsonnetText class >> encode: code on: aStream [

	code < 16r80 ifTrue: [ ^ aStream nextPut: code ].
	code < 16r800 ifTrue: [
			aStream nextPut: 16rC0 + (code bitShift: -6).
			^ aStream nextPut: 16r80 + (code bitAnd: 16r3F) ].
	code < 16r10000
		ifTrue: [ aStream nextPut: 16rE0 + (code bitShift: -12) ]
		ifFalse: [
				aStream nextPut: 16rF0 + (code bitShift: -18).
				aStream nextPut: 16r80 + ((code bitShift: -12) bitAnd: 16r3F) ].
	aStream nextPut: 16r80 + ((code bitShift: -6) bitAnd: 16r3F).
	aStream nextPut: 16r80 + (code bitAnd: 16r3F)
]

{ #category : 'testing' }
JsonnetText class >> isAscii: bytes [

	^ bytes allSatisfy: [ :each | each asInteger < 128 ]
]

{ #category : 'utf-8' }
JsonnetText class >> replacementCharacter [

	^ Character value: 16rFFFD
]

{ #category : 'escapes' }
JsonnetText class >> unescape: aString at: aLocation [
	"Answer aString, the text between the quotes of a literal, with its escapes read. Signal a JsonnetStaticError at aLocation for one that is wrong."

	(aString includes: $\) ifFalse: [ ^ aString ].
	^ String streamContents: [ :stream | (JsonnetEscapeReader on: aString at: aLocation) readOn: stream ]
]
