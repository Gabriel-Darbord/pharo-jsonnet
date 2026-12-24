"
I write small Jsonnet programs, to compare two interpreters. The same seed and number always give the same program.

```smalltalk
(JsonnetProgramGenerator seed: 1 number: 7) source
```

I know the type of each expression that I write, so most programs have a value. Here and there I put a mistake, such as `error`, a missing field or an index that is too large. Many mistakes stand where a lazy evaluation never comes, so an interpreter that evaluates too early gives another answer.

A type is one of these:
- a symbol: #number, #string or #boolean;
- #array -> the type of the elements;
- a Dictionary, for an object: the type of each field by name;
- #function -> { the types of the parameters. the type of the result }.

A field uses only fields of self with a smaller name than its own. This rules out most endless recursions, and overriding a field keeps its type.
"
Class {
	#name : 'JsonnetProgramGenerator',
	#superclass : 'Object',
	#instVars : [
		'state',
		'variables',
		'selfFields',
		'superFields',
		'rootFields',
		'counter',
		'library',
		'source',
		'libraryName'
	],
	#category : 'Jsonnet-Tests-Comparison',
	#package : 'Jsonnet-Tests',
	#tag : 'Comparison'
}

{ #category : 'accessing' }
JsonnetProgramGenerator class >> fieldNames [
	"In the order of their code points, which is the order of the fields in a result."

	^ { 'a'. 'b'. 'c'. 'd'. 'e'. 'x y'. (String with: (Character value: 233)) }
]

{ #category : 'instance creation' }
JsonnetProgramGenerator class >> seed: aSeed number: aNumber [

	^ self new
		  setState: aSeed * 7919 + (aNumber * 104729);
		  yourself
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> addFieldsOf: aShape from: aTarget like: aType to: aCollection [

	self class fieldNames do: [ :each |
			aShape at: each ifPresent: [ :type |
				(self is: type like: aType) ifTrue: [ aCollection add: (self pathTo: each in: aTarget) ] ] ]
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> array: aType depth: depth [

	^ (self oneOf: {
			   [ self arrayLiteral: aType depth: depth ].
			   [ self arrayLiteral: aType depth: depth ].
			   [ self comprehension: aType depth: depth ].
			   [ self operation: #( '+' ) on: #array -> aType depth: depth ].
			   [
				   '{1}[{2}]' format: {
						   (self expression: #array -> aType depth: depth).
						   (self oneOf: #( ':2' '1:' '::2' '0:3:2' '-2:' ':-1' )) } ].
			   [ 'std.reverse({1})' format: { (self expression: #array -> aType depth: depth) } ].
			   [ self mapTo: aType depth: depth ].
			   [ self filterOf: aType depth: depth ].
			   [
				   'std.{1}({2})' format: {
						   (self oneOf: (aType = #boolean
								     ifTrue: [ #( 'reverse' ) ]
								     ifFalse: [ #( 'sort' 'set' ) ])).
						   (self expression: #array -> aType depth: depth) } ] }) value
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> arrayLiteral: aType depth: depth [

	^ String streamContents: [ :stream |
			  stream << $[.
			  (1 to: (self upTo: 4) - (self upTo: 2) + 1)
				  do: [ :index | stream << (self expression: aType depth: depth) ]
				  separatedBy: [ stream << ', ' ].
			  stream << $] ]
]

{ #category : 'objects' }
JsonnetProgramGenerator >> assertionIn: aShape depth: depth [
	"Most assertions hold."

	selfFields := aShape.
	superFields := Dictionary new.
	^ (self chance: 85)
		  ifTrue: [
				  'assert {1} || true : "{2}"' format: {
						  (self expression: #boolean depth: 0).
						  (self newName: 'A') } ]
		  ifFalse: [
				  'assert {1} : "{2}"' format: {
						  (self expression: #boolean depth: depth).
						  (self newName: 'A') } ]
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> booleanOfDepth: depth [

	^ (self oneOf: {
			   [ self operation: #( '<' '<=' '>' '>=' '==' '!=' ) on: #number depth: depth ].
			   [ self operation: #( '<' '<=' '>' '>=' '==' '!=' ) on: #string depth: depth ].
			   [ self operation: #( '==' '!=' ) on: (self typeOfDepth: 1) depth: depth ].
			   [ self operation: #( '&&' '||' ) on: #boolean depth: depth ].
			   [ '(!{1})' format: { (self expression: #boolean depth: depth) } ].
			   [
				   '({1} in {2})' format: {
						   (self quoted: self fieldName).
						   (self expression: (self shapeOfDepth: 0) depth: depth) } ].
			   [
				   'std.objectHas{1}({2}, {3})' format: {
						   (self oneOf: #( '' 'All' )).
						   (self expression: (self shapeOfDepth: 0) depth: depth).
						   (self quoted: self fieldName) } ].
			   [ superFields ifEmpty: [ 'true' ] ifNotEmpty: [ '({1} in super)' format: { (self quoted: self fieldName) } ] ].
			   [
				   'std.member({1}, {2})' format: {
						   (self expression: #array -> #number depth: depth).
						   (self expression: #number depth: depth) } ] }) value
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> callOf: aFunction depth: depth [
	"The parameters are p1, p2 and so on. The last one has a default value."

	| parameters arguments |
	parameters := aFunction value value allButLast.
	arguments := parameters collectWithIndex: [ :each :index |
			             | argument |
			             argument := self expression: each depth: depth.
			             index = parameters size | (self chance: 20)
				             ifTrue: [
						             'p{1}={2}' format: {
								             index.
								             argument } ]
				             ifFalse: [ argument ] ].
	"An argument without a name cannot follow one with a name."
	(arguments first beginsWith: 'p1=') ifTrue: [
			arguments := arguments collectWithIndex: [ :each :index |
					             (each beginsWith: ('p{1}=' format: { index }))
						             ifTrue: [ each ]
						             ifFalse: [
								             'p{1}={2}' format: {
										             index.
										             each } ] ] ].
	(self chance: 30) ifTrue: [ arguments := arguments allButLast ].
	^ String streamContents: [ :stream |
			  stream << aFunction key << $(.
			  arguments do: [ :each | stream << each ] separatedBy: [ stream << ', ' ].
			  stream << $).
			  (self chance: 10) ifTrue: [ stream << ' tailstrict' ] ]
]

{ #category : 'random' }
JsonnetProgramGenerator >> chance: aPercentage [

	^ (self upTo: 100) <= aPercentage
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> comprehension: aType depth: depth [
	"Outside of an object, C++ does not know $ in an object of a comprehension, so I write none there."

	| item itemType condition root |
	item := self newName: 'x'.
	itemType := self scalarType.
	root := rootFields.
	rootFields ifNil: [ rootFields := Dictionary new ].
	condition := (self chance: 40)
		             ifTrue: [ ' if ' , (self with: item as: itemType do: [ self expression: #boolean depth: depth ]) ]
		             ifFalse: [ '' ].
	^ [
		  '[{1} for {2} in {3}{4}]' format: {
				  (self with: item as: itemType do: [ self expression: aType depth: depth ]).
				  item.
				  (self expression: #array -> itemType depth: depth).
				  condition } ] ensure: [ rootFields := root ]
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> computed: aType depth: depth [

	| functions |
	functions := variables select: [ :each |
		             each value isDictionary not and: [ (self isFunction: each value) and: [ each value value last = aType ] ] ].
	(functions isNotEmpty and: [ self chance: 25 ]) ifTrue: [ ^ self callOf: (self oneOf: functions) depth: depth ].
	aType = #number ifTrue: [ ^ self numberOfDepth: depth ].
	aType = #string ifTrue: [ ^ self stringOfDepth: depth ].
	aType = #boolean ifTrue: [ ^ self booleanOfDepth: depth ].
	aType isDictionary ifTrue: [ ^ self object: aType depth: depth ].
	^ self array: aType value depth: depth
]

{ #category : 'names' }
JsonnetProgramGenerator >> definitionOf: aName [

	(self isIdentifier: aName) ifFalse: [ ^ self quoted: aName ].
	^ (self chance: 90)
		  ifTrue: [ aName ]
		  ifFalse: [ '[' , (self quoted: aName) , ']' ]
]

{ #category : 'writing' }
JsonnetProgramGenerator >> definitionOfFunction: aFunction separator: aString [

	| parameters |
	parameters := aFunction value value allButLast.
	^ String streamContents: [ :stream |
			  stream << aFunction key << $(.
			  parameters withIndexDo: [ :each :index |
					  index = 1 ifFalse: [ stream << ', ' ].
					  stream << 'p' << index asString.
					  index = parameters size ifTrue: [ stream << '=' << (self literal: each) ].
					  variables add: 'p' , index asString -> each ].
			  stream << ')' << aString << ' ' << (self expression: aFunction value value last depth: 2).
			  variables removeLast: parameters size ]
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> expression: aType depth: depth [
	"Answer an expression of this type. It needs no parentheses around it."

	(self upTo: 1000) <= 15 ifTrue: [ ^ self mistakeFor: aType depth: depth ].
	((self chance: 40) or: [ depth <= 0 ]) ifTrue: [
			| found |
			found := self referencesTo: aType.
			found ifNotEmpty: [ ^ self oneOf: found ] ].
	depth <= 0 ifTrue: [ ^ self literal: aType ].
	(self chance: 25) ifTrue: [ ^ self wrapped: aType depth: depth - 1 ].
	^ self computed: aType depth: depth - 1
]

{ #category : 'objects' }
JsonnetProgramGenerator >> extension: aShape of: aBlock depth: depth [
	"Answer an object of the shape in two parts. aBlock answers an expression for the first part, from its shape."

	| base added target |
	base := Dictionary new.
	added := Dictionary new.
	self namesOf: aShape do: [ :name |
			| place |
			place := self upTo: 4.
			place < 4 ifTrue: [ base at: name put: (aShape at: name) ].
			place > 1 ifTrue: [ added at: name put: (aShape at: name) ] ].
	target := aBlock value: base.
	^ (self oneOf: #( '({1} + {2})' '({1} {2})' )) format: {
			  target.
			  (self objectLiteral: added base: base depth: depth) }
]

{ #category : 'types' }
JsonnetProgramGenerator >> fieldName [

	^ self oneOf: self class fieldNames
]

{ #category : 'objects' }
JsonnetProgramGenerator >> fieldsOf: aShape before: aName [

	| names fields |
	names := self class fieldNames first: (self class fieldNames indexOf: aName) - 1.
	fields := Dictionary new.
	names do: [ :each | aShape at: each ifPresent: [ :type | fields at: each put: type ] ].
	^ fields
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> filterOf: aType depth: depth [

	| item |
	item := self newName: 'x'.
	^ 'std.filter(function({1}) {2}, {3})' format: {
			  item.
			  (self with: item as: aType do: [ self expression: #boolean depth: depth ]).
			  (self expression: #array -> aType depth: depth) }
]

{ #category : 'objects' }
JsonnetProgramGenerator >> firstNameOf: aShape [

	^ self class fieldNames detect: [ :each | aShape includesKey: each ] ifNone: [ nil ]
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> foldOfDepth: depth [

	| total item |
	total := self newName: 't'.
	item := self newName: 'x'.
	^ 'std.{1}(function({2}, {3}) {4}, {5}, 0)' format: ((self chance: 60)
			   ifTrue: [
					   {
						   'foldl'.
						   total.
						   item } ]
			   ifFalse: [
					   {
						   'foldr'.
						   item.
						   total } ]) , {
			  (self with: total as: #number do: [ self with: item as: #number do: [ self expression: #number depth: depth ] ]).
			  (self expression: #array -> #number depth: depth) }
]

{ #category : 'initialization' }
JsonnetProgramGenerator >> initialize [

	super initialize.
	libraryName := 'library.libsonnet'.
	variables := OrderedCollection new.
	selfFields := Dictionary new.
	superFields := Dictionary new.
	counter := 0
]

{ #category : 'types' }
JsonnetProgramGenerator >> is: aType like: anotherType [
	"An object can stand for another one when it has its fields."

	(aType isDictionary and: [ anotherType isDictionary ]) ifFalse: [ ^ aType = anotherType ].
	^ anotherType associations allSatisfy: [ :each | (aType includesKey: each key) and: [ self is: (aType at: each key) like: each value ] ]
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> isFunction: aType [

	^ aType isSymbol not and: [ aType key = #function ]
]

{ #category : 'names' }
JsonnetProgramGenerator >> isIdentifier: aString [

	^ aString size = 1 and: [ aString first isLetter and: [ aString first codePoint < 128 ] ]
]

{ #category : 'accessing' }
JsonnetProgramGenerator >> library [
	"Answer the source of the file that the program imports."

	self write.
	^ library
]

{ #category : 'accessing' }
JsonnetProgramGenerator >> libraryName: aString [

	libraryName := aString
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> literal: aType [

	aType = #number ifTrue: [ ^ self oneOf: #( '0' '1' '2' '3' '7' '10' '-4' '0.5' '1.25' '0.1' '1e3' '100' ) ].
	aType = #boolean ifTrue: [ ^ self oneOf: #( 'true' 'false' ) ].
	aType = #string ifTrue: [ ^ self stringLiteral ].
	aType isDictionary ifTrue: [ ^ self objectLiteral: aType base: nil depth: 0 ].
	^ self arrayLiteral: aType value depth: 0
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> mapTo: aType depth: depth [

	| item itemType |
	item := self newName: 'x'.
	itemType := self scalarType.
	^ (self chance: 30)
		  ifTrue: [
				  'std.makeArray({1}, function({2}) {3})' format: {
						  ((self upTo: 4) - 1).
						  item.
						  (self with: item as: #number do: [ self expression: aType depth: depth ]) } ]
		  ifFalse: [
				  'std.map(function({1}) {2}, {3})' format: {
						  item.
						  (self with: item as: itemType do: [ self expression: aType depth: depth ]).
						  (self expression: #array -> itemType depth: depth) } ]
]

{ #category : 'objects' }
JsonnetProgramGenerator >> member: aName of: aShape base: aBase depth: depth [

	| type separator |
	type := aShape at: aName.
	separator := self oneOf: #( ':' ':' ':' ':' ':' ':' '::' ':::' ).
	(aBase isNotNil and: [ (aBase includesKey: aName) and: [ type ~= #boolean and: [ self chance: 50 ] ] ]) ifTrue: [
			^ '{1}+{2} {3}' format: {
					  (self definitionOf: aName).
					  separator.
					  (type isDictionary
						   ifTrue: [ self objectLiteral: type base: nil depth: depth - 1 ]
						   ifFalse: [ self expression: type depth: depth ]) } ].
	^ '{1}{2} {3}' format: {
			  (self definitionOf: aName).
			  separator.
			  (self expression: type depth: depth) }
]

{ #category : 'objects' }
JsonnetProgramGenerator >> membersOf: aShape base: aBase isRoot: isRoot depth: depth [

	| members all local first |
	all := (aBase ifNil: [ Dictionary new ]) copy.
	all addAll: aShape.
	first := self firstNameOf: all.
	members := OrderedCollection new.
	local := (self chance: 25) ifTrue: [ self objectLocalIn: all depth: depth to: members ].
	self namesOf: aShape do: [ :name |
			self seeFieldsOf: all base: aBase before: name.
			isRoot ifTrue: [ rootFields := selfFields ].
			members add: ((local isNil or: [ name = first ])
					 ifTrue: [
							 self
								 member: name
								 of: aShape
								 base: aBase
								 depth: depth ]
					 ifFalse: [
							 self with: local key as: local value do: [
									 self
										 member: name
										 of: aShape
										 base: aBase
										 depth: depth ] ]) ].
	(all isNotEmpty and: [ self chance: 15 ]) ifTrue: [ members add: (self assertionIn: all depth: depth) ].
	^ members
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> mistakeFor: aType depth: depth [
	"Answer an expression that has no value."

	| name |
	name := self newName: 'E'.
	^ self oneOf: {
			  ('(error "{1}")' format: { name }).
			  ('(error "{1} " + {2})' format: { name. (self literal: #number) }).
			  '{ a: 1 }.nothing'.
			  '[1, 2, 3][7]'.
			  '[1, 2, 3][-1]'.
			  '(1 / 0)'.
			  '(function(p) p)()'.
			  'std.extVar("nothing")'.
			  '(1 + null)'.
			  '(!"a")'.
			  '"abc"[5]'.
			  'null.a'.
			  ('(assert {1} > 1000 : "{2}"; {3})' format: { (self literal: #number). name. (self expression: aType depth: 0) }).
			  ('\{ assert self.a > 1000 : "{1}", a: 1, b: {2} }.b' format: { name. (self outsideObject: [ self literal: aType ]) }) }
]

{ #category : 'objects' }
JsonnetProgramGenerator >> namesOf: aShape do: aBlock [
	"In the same order on every version of Pharo."

	self class fieldNames do: [ :each | (aShape includesKey: each) ifTrue: [ aBlock value: each ] ]
]

{ #category : 'random' }
JsonnetProgramGenerator >> newName: aPrefix [

	counter := counter + 1.
	^ aPrefix , counter asString
]

{ #category : 'random' }
JsonnetProgramGenerator >> nextRandom [
	"The generator of Park and Miller, which is the same on every version of Pharo."

	^ state := state * 48271 \\ 2147483647
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> numberOfDepth: depth [

	^ (self oneOf: {
			   [ self operation: #( '+' '-' '*' '+' '-' '*' '/' '%' ) on: #number depth: depth ].
			   [ self operation: #( '+' '-' '*' ) on: #number depth: depth ].
			   [ '(-{1})' format: { (self expression: #number depth: depth) } ].
			   [
				   'std.length({1})' format: { (self
						    expression: (self oneOf: {
									     #string.
									     (#array -> #number).
									     (self shapeOfDepth: 0) })
						    depth: depth) } ].
			   [
				   '{1}[{2}]' format: {
						   (self expression: #array -> #number depth: depth).
						   (self oneOf: #( '0' '0' '1' 'std.length("a")' )) } ].
			   [ self foldOfDepth: depth ].
			   [
				   'std.{1}({2}, {3})' format: {
						   (self oneOf: #( 'max' 'min' )).
						   (self expression: #number depth: depth).
						   (self expression: #number depth: depth) } ].
			   [
				   'std.{1}({2})' format: {
						   (self oneOf: #( 'floor' 'ceil' 'abs' 'sign' )).
						   (self expression: #number depth: depth) } ].
			   [
				   '(std.floor({1}) {2} {3})' format: {
						   (self expression: #number depth: depth).
						   (self oneOf: #( '&' '|' '^' )).
						   (self upTo: 9) } ].
			   [ 'std.extVar("size")' ] }) value
]

{ #category : 'objects' }
JsonnetProgramGenerator >> object: aShape depth: depth [

	| types |
	(self chance: 45) ifTrue: [ ^ self objectLiteral: aShape base: nil depth: depth ].
	types := aShape values asSet.
	(types size = 1 and: [ types anyOne isSymbol and: [ self chance: 50 ] ]) ifTrue: [
		^ self objectComprehension: aShape of: types anyOne depth: depth ].
	^ self extension: aShape of: [ :base | self expression: base depth: depth ] depth: depth
]

{ #category : 'objects' }
JsonnetProgramGenerator >> objectComprehension: aShape of: aType depth: depth [

	| key names |
	key := self newName: 'k'.
	names := String streamContents: [ :stream |
			         self namesOf: aShape do: [ :each |
					         stream position = 0 ifFalse: [ stream << ', ' ].
					         stream << (self quoted: each) ] ].
	^ '\{ [{1}]: {2} for {1} in [{3}] }' format: {
			  key.
			  (self outsideObject: [ self with: key as: #string do: [ self expression: aType depth: depth ] ]).
			  names }
]

{ #category : 'objects' }
JsonnetProgramGenerator >> objectLiteral: aShape base: aBase depth: depth [
	"Answer the text of an object. aBase is the shape of the object to its left, or nil."

	| isRoot |
	isRoot := rootFields isNil.
	^ self outsideObject: [
			  | members |
			  members := self
				             membersOf: aShape
				             base: aBase
				             isRoot: isRoot
				             depth: depth.
			  members ifEmpty: [ '{ }' ] ifNotEmpty: [
					  String streamContents: [ :stream |
							  stream << '{ '.
							  members do: [ :each | stream << each ] separatedBy: [ stream << ', ' ].
							  stream << ' }' ] ] ]
]

{ #category : 'objects' }
JsonnetProgramGenerator >> objectLocalIn: aShape depth: depth to: members [
	"The local uses the first field only. The fields after it can use the local."

	| name type |
	name := self newName: 'o'.
	type := self scalarType.
	(self firstNameOf: aShape) ifNotNil: [ :first |
			selfFields := Dictionary newFromPairs: {
					              first.
					              (aShape at: first) } ].
	members add: ('local {1} = {2}' format: {
				 name.
				 (self expression: type depth: depth) }).
	^ name -> type
]

{ #category : 'random' }
JsonnetProgramGenerator >> oneOf: aCollection [

	^ aCollection at: (self upTo: aCollection size)
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> operation: someOperators on: aType depth: depth [

	^ '({1} {2} {3})' format: {
			  (self expression: aType depth: depth).
			  (self oneOf: someOperators).
			  (self expression: aType depth: depth) }
]

{ #category : 'objects' }
JsonnetProgramGenerator >> outsideObject: aBlock [
	"Evaluate aBlock for a place in another object, which has a self of its own."

	| oldSelf oldSuper oldRoot |
	oldSelf := selfFields.
	oldSuper := superFields.
	oldRoot := rootFields.
	selfFields := superFields := Dictionary new.
	rootFields := oldRoot ifNil: [ Dictionary new ].
	^ [ aBlock value ] ensure: [
			  selfFields := oldSelf.
			  superFields := oldSuper.
			  rootFields := oldRoot ]
]

{ #category : 'names' }
JsonnetProgramGenerator >> pathTo: aName in: aTarget [
	"Answer the access to a field, in one of the ways to write it."

	^ ((self isIdentifier: aName) and: [ self chance: 85 ])
		  ifTrue: [ aTarget , '.' , aName ]
		  ifFalse: [ aTarget , '[' , (self quoted: aName) , ']' ]
]

{ #category : 'names' }
JsonnetProgramGenerator >> quoted: aString [

	^ String streamContents: [ :stream | JsonnetJSONWriter write: aString on: stream ]
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> referencesTo: aType [
	"Answer each variable and each field that has the type."

	| found |
	found := OrderedCollection new.
	variables do: [ :each |
			(self is: each value like: aType) ifTrue: [ found add: each key ].
			each value isDictionary ifTrue: [
					self
						addFieldsOf: each value
						from: each key
						like: aType
						to: found ] ].
	self
		addFieldsOf: selfFields
		from: 'self'
		like: aType
		to: found.
	self
		addFieldsOf: superFields
		from: 'super'
		like: aType
		to: found.
	rootFields ifNotNil: [
			self
				addFieldsOf: rootFields
				from: '$'
				like: aType
				to: found ].
	^ found
]

{ #category : 'writing' }
JsonnetProgramGenerator >> result [

	^ (self oneOf: {
			   [ self expression: (self shapeOfDepth: 2) depth: 3 ].
			   [ self expression: #array -> self scalarType depth: 3 ].
			   [ '[D, {1}]' format: { (self expression: (self typeOfDepth: 1) depth: 3) } ] }) value
]

{ #category : 'types' }
JsonnetProgramGenerator >> scalarType [

	^ self oneOf: #( number number string string boolean )
]

{ #category : 'objects' }
JsonnetProgramGenerator >> seeFieldsOf: aShape base: aBase before: aName [
	"A field of super with the same name is no recursion."

	selfFields := self fieldsOf: aShape before: aName.
	superFields := Dictionary new.
	aBase ifNil: [ ^ self ].
	superFields := self fieldsOf: aBase before: aName.
	aBase at: aName ifPresent: [ :type | superFields at: aName put: type ]
]

{ #category : 'initialization' }
JsonnetProgramGenerator >> setState: aNumber [
	"The first numbers of a sequence are close to each other when the seeds are, so I leave them out."

	state := aNumber \\ 2147483646 + 1.
	5 timesRepeat: [ self nextRandom ]
]

{ #category : 'types' }
JsonnetProgramGenerator >> shapeOfDepth: depth [
	"Some of the names need quotes, and one has a character of two bytes."

	| shape |
	shape := Dictionary new.
	(self upTo: 4) + 1 timesRepeat: [ shape at: self fieldName put: (self typeOfDepth: depth) ].
	^ shape
]

{ #category : 'accessing' }
JsonnetProgramGenerator >> source [

	self write.
	^ source
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> stringLiteral [
	"Characters of one to four bytes, and every way to write a string."

	^ self oneOf: {
			  '""'.
			  '"a"'.
			  '"abc"'.
			  '"b c"'.
			  '''it\\\''s "x"'''.
			  '"\u00e9"'.
			  '"\ud83d\ude00z"'.
			  '"tab\tline\n"'.
			  '@"c:\dir"'.
			  '@''x''''y'''.
			  (self quoted: (String with: (Character value: 8364) with: (Character value: 128512))).
			  (String streamContents: [ :stream |
				   stream
					   << '|||';
					   lf;
					   << '  one';
					   lf;
					   << '    two';
					   lf;
					   << '|||' ]) }
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> stringOfDepth: depth [

	^ (self oneOf: {
			   [ self operation: #( '+' ) on: #string depth: depth ].
			   [ '("n" + {1})' format: { (self expression: (self typeOfDepth: 1) depth: depth) } ].
			   [ 'std.toString({1})' format: { (self expression: (self typeOfDepth: 1) depth: depth) } ].
			   [
				   '("%s-%05.1f|" % [{1}, {2}])' format: {
						   (self expression: self scalarType depth: depth).
						   (self expression: #number depth: depth) } ].
			   [ '("%(a)s!" % \{ a: {1} })' format: { (self outsideObject: [ self expression: self scalarType depth: depth ]) } ].
			   [
				   'std.substr({1}, {2}, 2)' format: {
						   (self expression: #string depth: depth).
						   ((self upTo: 3) - 1) } ].
			   [
				   '{1}[{2}:]' format: {
						   (self expression: #string depth: depth).
						   ((self upTo: 3) - 1) } ].
			   [
				   '("b" + {1})[{2}]' format: {
						   (self expression: #string depth: depth).
						   ((self upTo: 3) - 1) } ].
			   [
				   'std.join({1}, {2})' format: {
						   self stringLiteral.
						   (self expression: #array -> #string depth: depth) } ].
			   [
				   'std.{1}({2})' format: {
						   (self oneOf: #( 'asciiUpper' 'type' 'escapeStringJson' 'base64' )).
						   (self expression: #string depth: depth) } ].
			   [
				   'std.strReplace({1}, "b", {2})' format: {
						   (self expression: #string depth: depth).
						   (self expression: #string depth: depth) } ].
			   [ 'std.extVar("stage")' ] }) value
]

{ #category : 'types' }
JsonnetProgramGenerator >> typeOfDepth: depth [

	depth <= 0 ifTrue: [ ^ self scalarType ].
	^ self oneOf: {
			  self scalarType.
			  self scalarType.
			  (#array -> self scalarType).
			  (self shapeOfDepth: depth - 1) }
]

{ #category : 'random' }
JsonnetProgramGenerator >> upTo: aNumber [
	"Answer a number from 1 to aNumber."

	^ self nextRandom \\ aNumber + 1
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> with: aName as: aType do: aBlock [
	"Evaluate aBlock while the program sees a variable."

	variables addLast: aName -> aType.
	^ [ aBlock value ] ensure: [ variables removeLast ]
]

{ #category : 'expressions' }
JsonnetProgramGenerator >> wrapped: aType depth: depth [
	"Answer an expression with the same value as a simpler one. Often it has a part that nothing needs, with a mistake."

	| name value |
	name := self newName: 'v'.
	(self chance: 30) ifTrue: [
			| other |
			other := self typeOfDepth: 1.
			^ '(local {1} = {2}; {3})' format: {
					  name.
					  (self expression: other depth: depth).
					  (self with: name as: other do: [ self expression: aType depth: depth ]) } ].
	(self chance: 25) ifTrue: [
			| other |
			other := self scalarType.
			^ '(function({1}) {2})({3})' format: {
					  name.
					  (self with: name as: other do: [ self expression: aType depth: depth ]).
					  (self expression: other depth: depth) } ].
	value := self expression: aType depth: depth.
	^ (self oneOf: #( '(if {2} then {1} else {3})' '[{1}, {4}][0]' '(local {5} = {4}; {1})' '(function(p, q) p)({1}, {4})'
		   '(function(p, q={4}) p)({1})' '(function(q, p) p)(p={1}, q={4})' '(if true then {1} else {4})' )) format: {
			  value.
			  (self expression: #boolean depth: depth).
			  (self expression: aType depth: depth).
			  (self mistakeFor: aType depth: 0).
			  name }
]

{ #category : 'writing' }
JsonnetProgramGenerator >> write [

	source ifNotNil: [ ^ self ].
	library := self writeLibrary.
	source := String streamContents: [ :stream | self writeProgramOn: stream ]
]

{ #category : 'writing' }
JsonnetProgramGenerator >> writeLibrary [
	"The file has two functions and an object."

	| shape functions text |
	shape := self shapeOfDepth: 1.
	functions := #( 'f' 'g' ) collect: [ :each |
			             | parameters result |
			             parameters := (1 to: (self upTo: 2)) collect: [ :index | self scalarType ].
			             result := self typeOfDepth: 1.
			             each -> (#function -> (parameters copyWith: result)) ].
	text := String streamContents: [ :stream |
			        stream
				        << '{';
				        lf.
			        functions do: [ :each |
					        (stream << '  ' << (self definitionOfFunction: each separator: '::'))
						        << ',';
						        lf ].
			        (stream << '  base: ' << (self objectLiteral: shape base: nil depth: 2))
				        << ',';
				        lf.
			        stream
				        << '}';
				        lf ].
	functions do: [ :each | variables add: 'lib.' , each key -> each value ].
	variables add: 'lib.base' -> shape.
	^ text
]

{ #category : 'writing' }
JsonnetProgramGenerator >> writeProgramOn: aStream [
	"D has the layers of A twice, through B and through C."

	| shape function |
	shape := self shapeOfDepth: 1.
	(aStream << 'local lib = import ' << (self quoted: libraryName))
		<< ';';
		lf.
	function := 'h' -> (#function -> {
		             self scalarType.
		             self scalarType.
		             (self typeOfDepth: 1) }).
	(aStream << 'local ' << (self definitionOfFunction: function separator: ' ='))
		<< ';';
		lf.
	variables add: function.
	(aStream << 'local A = ' << (self objectLiteral: shape base: nil depth: 2))
		<< ';';
		lf.
	#( 'B' 'C' ) do: [ :each |
			(aStream << 'local ' << each << ' = A + ' << (self objectLiteral: shape base: shape depth: 2))
				<< ';';
				lf ].
	aStream
		<< 'local D = B + C;';
		lf.
	#( 'A' 'B' 'C' 'D' ) do: [ :each | variables add: each -> shape ].
	aStream << ((self chance: 40)
			   ifTrue: [ 'D' ]
			   ifFalse: [ self result ]).
	aStream lf
]
