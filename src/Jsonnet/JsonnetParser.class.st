"
I build the syntax tree of a program from its tokens, by recursive descent, with the precedences and the nesting limit of the reference implementation.

```smalltalk
JsonnetParser parse: '{ a: 1 + 2 }' file: 'a.jsonnet'
```

The tree still has every source form. #desugaredInObject: reduces it to the forms that are evaluated.
"
Class {
	#name : 'JsonnetParser',
	#superclass : 'Object',
	#instVars : [
		'tokens',
		'position'
	],
	#classInstVars : [
		'precedences',
		'greedyParsers',
		'operandParsers'
	],
	#category : 'Jsonnet-Reading',
	#package : 'Jsonnet',
	#tag : 'Reading'
}

{ #category : 'accessing' }
JsonnetParser class >> applicationPrecedence [

	^ 2
]

{ #category : 'accessing' }
JsonnetParser class >> greedyParsers [
	"Answer the selector that parses each expression that starts with a keyword and takes all that follows."

	^ greedyParsers ifNil: [
			  greedyParsers := IdentityDictionary newFrom: {
					                   (#assert -> #parseAssert:depth:).
					                   (#error -> #parseError:depth:).
					                   (#if -> #parseIf:depth:).
					                   (#function -> #parseFunction:depth:).
					                   (#import -> #parseImport:depth:).
					                   (#importstr -> #parseImportString:depth:).
					                   (#importbin -> #parseImportBinary:depth:).
					                   (#local -> #parseLocal:depth:) } ]
]

{ #category : 'accessing' }
JsonnetParser class >> maximumDepth [

	^ 1000
]

{ #category : 'accessing' }
JsonnetParser class >> maximumPrecedence [
	"Answer the precedence that every operator is below. The smaller the precedence, the tighter an operator binds."

	^ 15
]

{ #category : 'accessing' }
JsonnetParser class >> operandParsers [
	"Answer the selector that parses each expression that a token of a given kind starts, after the token is read."

	^ operandParsers ifNil: [
			  operandParsers := IdentityDictionary newFrom: {
					                    (#OPERATOR -> #parseUnary:depth:).
					                    (#'{' -> #parseObject:depth:).
					                    (#'[' -> #parseArray:depth:).
					                    (#'(' -> #parseParentheses:depth:).
					                    (#NUMBER -> #parseNumber:depth:).
					                    (#true -> #parseTrue:depth:).
					                    (#false -> #parseFalse:depth:).
					                    (#null -> #parseNull:depth:).
					                    (#'$' -> #parseDollar:depth:).
					                    (#IDENTIFIER -> #parseVariable:depth:).
					                    (#self -> #parseSelf:depth:).
					                    (#super -> #parseSuper:depth:) } ]
]

{ #category : 'parsing' }
JsonnetParser class >> parse: aString file: aFileName [

	^ self parseBytes: (JsonnetText encode: aString) file: aFileName
]

{ #category : 'parsing' }
JsonnetParser class >> parseBytes: aByteArray file: aFileName [

	^ self new
		  setTokens: (JsonnetLexer tokensOfBytes: aByteArray file: aFileName);
		  parse
]

{ #category : 'accessing' }
JsonnetParser class >> precedences [
	"Answer the precedence of each binary operator."

	^ precedences ifNil: [
			  precedences := Dictionary new.
			  #( #( 5 '*' '/' '%' ) #( 6 '+' '-' ) #( 7 '<<' '>>' ) #( 8 '<' '>' '<=' '>=' 'in' ) #( 9 '==' '!=' ) #( 10 '&' ) #( 11 '^' )
			     #( 12 '|' ) #( 13 '&&' ) #( 14 '||' ) ) do: [ :each |
				  each allButFirstDo: [ :operator | precedences at: operator put: each first ] ].
			  precedences ]
]

{ #category : 'accessing' }
JsonnetParser class >> unaryPrecedence [

	^ 4
]

{ #category : 'private - tokens' }
JsonnetParser >> accept: aSymbol [
	"Pass a token of this kind if it is the next one, and answer whether it was."

	(self peekIs: aSymbol) ifFalse: [ ^ false ].
	self next.
	^ true
]

{ #category : 'private - tokens' }
JsonnetParser >> acceptOperator: aString [

	(self peekIsOperator: aString) ifFalse: [ ^ false ].
	self next.
	^ true
]

{ #category : 'private - objects' }
JsonnetParser >> checkComprehensionMembers: members at: aLocation [

	(members anySatisfy: [ :each | each isAssertion ]) ifTrue: [
		self fail: 'object comprehension cannot have asserts.' at: aLocation ].
	(members count: [ :each | each isField ]) = 1 ifFalse: [
		self fail: 'object comprehension can only have one field.' at: aLocation ]
]

{ #category : 'private - errors' }
JsonnetParser >> checkDepth: depth [

	depth >= self class maximumDepth ifTrue: [ self fail: 'Exceeded maximum parse depth limit.' at: self peek location ]
]

{ #category : 'private - objects' }
JsonnetParser >> checkName: aToken of: aField after: members [
	"Two names are the same when they are written the same way, whatever their quotes."

	aField isComputed ifTrue: [ ^ self ].
	aField source: aToken text.
	(members anySatisfy: [ :each | each isField and: [ each source = aToken text ] ]) ifTrue: [
		self fail: 'duplicate field: ' , aToken text at: aToken location ]
]

{ #category : 'private - tokens' }
JsonnetParser >> expect: aSymbol [

	| token |
	token := self next.
	(token is: aSymbol) ifFalse: [
			self
				fail: ('expected token {1} but got {2}' format: {
							 (JsonnetToken nameOfKind: aSymbol).
							 token })
				at: token location ].
	^ token
]

{ #category : 'private - tokens' }
JsonnetParser >> expectEquals [

	| token |
	token := self expect: #OPERATOR.
	token text = '=' ifFalse: [ self fail: 'expected operator = but got ' , token text at: token location ]
]

{ #category : 'private - operators' }
JsonnetParser >> expectSliceColon [

	| token |
	token := self next.
	(token isOperator: ':') ifFalse: [ self unexpected: token while: 'parsing slice' ]
]

{ #category : 'private - errors' }
JsonnetParser >> fail: aString at: aLocation [

	JsonnetStaticError signal: aString at: aLocation
]

{ #category : 'private - operands' }
JsonnetParser >> literal: aValue for: aToken [

	^ JsonnetLiteralNode new
		  location: aToken location;
		  value: aValue;
		  yourself
]

{ #category : 'private - operands' }
JsonnetParser >> nameNodeFor: aToken [

	^ self literal: aToken text for: aToken
]

{ #category : 'private - tokens' }
JsonnetParser >> next [
	"Answer the next token. The end of the file is answered again and again."

	| token |
	token := self peek.
	position < tokens size ifTrue: [ position := position + 1 ].
	^ token
]

{ #category : 'parsing' }
JsonnetParser >> parse [

	| node |
	node := self parseExpression: 0.
	(self peekIs: #'end of file') ifFalse: [ self fail: 'did not expect: ' , self peek printString at: self peek location ].
	^ node
]

{ #category : 'private - operators' }
JsonnetParser >> parseArgument: depth [

	| name |
	((self peekIs: #IDENTIFIER) and: [ (tokens at: position + 1) isOperator: '=' ]) ifTrue: [
			name := self next text.
			self next ].
	^ JsonnetArgument new
		  name: name;
		  expression: (self parseExpression: depth + 1);
		  yourself
]

{ #category : 'private - operators' }
JsonnetParser >> parseArguments: depth of: aString [
	"Parse the arguments up to the closing parenthesis, which is read too."

	| hasComma arguments |
	hasComma := true.
	arguments := OrderedCollection new.
	[ self accept: #')' ] whileFalse: [
			hasComma ifFalse: [ self fail: ('expected a comma before next {1}.' format: { aString }) at: self peek location ].
			arguments add: (self parseArgument: depth).
			hasComma := self accept: #, ].
	^ arguments asArray
]

{ #category : 'private - operands' }
JsonnetParser >> parseArray: aToken depth: depth [

	| elements hasComma end |
	elements := OrderedCollection new.
	hasComma := true.
	[ self peekIs: #']' ] whileFalse: [
			hasComma ifFalse: [ self fail: 'expected a comma before next array element.' at: self peek location ].
			elements add: (self parseExpression: depth + 1).
			hasComma := self accept: #,.
			(elements size = 1 and: [ self accept: #for ]) ifTrue: [ ^ self parseComprehensionOf: elements first from: aToken depth: depth ] ].
	end := self next.
	^ JsonnetArrayNode new
		  location: (aToken location to: end location);
		  elements: elements asArray;
		  yourself
]

{ #category : 'private - greedy' }
JsonnetParser >> parseAssert: start depth: depth [

	| condition message body |
	condition := self parseExpression: depth + 1.
	(self acceptOperator: ':') ifTrue: [ message := self parseExpression: depth + 1 ].
	self expect: #';'.
	body := self parseExpression: depth + 1.
	^ JsonnetAssertNode new
		  location: (start to: body location);
		  condition: condition;
		  message: message;
		  body: body;
		  yourself
]

{ #category : 'private - objects' }
JsonnetParser >> parseAssertMember: depth [

	| condition message |
	condition := self parseExpression: depth.
	(self acceptOperator: ':') ifTrue: [ message := self parseExpression: depth ].
	^ JsonnetAssertMember new
		  location: condition location;
		  body: condition;
		  message: message;
		  yourself
]

{ #category : 'parsing' }
JsonnetParser >> parseBelow: precedence depth: depth [
	"Parse an expression whose operators bind tighter than precedence."

	| start greedy operand |
	self checkDepth: depth.
	self checkDepth: depth + 1.
	start := self peek.
	greedy := self class greedyParsers at: start kind ifAbsent: [ nil ].
	greedy ifNotNil: [
			self next.
			^ self perform: greedy with: start location with: depth + 1 ].
	operand := self parseOperand: depth + 1.
	^ self
		  parseOperatorsAfter: operand
		  from: start location
		  below: precedence
		  depth: depth + 1
]

{ #category : 'parsing' }
JsonnetParser >> parseBinary: anOperator after: aNode from: start depth: depth [

	| right |
	right := self parseBelow: (self class precedences at: anOperator) depth: depth + 1.
	^ (JsonnetBinaryNode classFor: anOperator) new
		  location: (start to: right location);
		  left: aNode;
		  right: right;
		  yourself
]

{ #category : 'private - greedy' }
JsonnetParser >> parseBindingAfter: bindings depth: depth [
	"Add a binding to bindings, and answer whether another one follows. A function gets its location, which is that of the whole local, once this is known."

	| name parameters expression end |
	name := self expect: #IDENTIFIER.
	(bindings anySatisfy: [ :each | each name = name text ]) ifTrue: [
		self fail: 'duplicate local var: ' , name text at: name location ].
	(self accept: #'(') ifTrue: [ parameters := self parseParameters: depth of: 'function' ].
	self expectEquals.
	expression := self parseExpression: depth + 1.
	end := self next.
	parameters ifNotNil: [
			expression := JsonnetFunctionNode new
				              parameters: parameters;
				              body: expression;
				              yourself ].
	bindings add: (JsonnetBinding new
			 name: name text;
			 expression: expression;
			 yourself).
	((end is: #,) or: [ end is: #';' ]) ifFalse: [ self fail: 'expected , or ; but got ' , end printString at: end location ].
	^ end is: #,
]

{ #category : 'private - operators' }
JsonnetParser >> parseCallOf: aNode from: start depth: depth [

	| arguments end |
	arguments := self parseArguments: depth of: 'function argument'.
	end := (tokens at: position - 1) location.
	arguments inject: false into: [ :hasNamed :each |
			(hasNamed and: [ each name isNil ]) ifTrue: [
				self fail: 'Positional argument after a named argument is not allowed' at: each expression location ].
			each name isNotNil ].
	^ JsonnetCallNode new
		  location: (start to: end);
		  target: aNode;
		  arguments: arguments;
		  isTailStrict: (self accept: #tailstrict);
		  yourself
]

{ #category : 'private - operands' }
JsonnetParser >> parseClauses: clauses endingWith: aSymbol depth: depth [
	"The first for is read already. Add the clauses to clauses, and answer the token that ends them."

	| token |
	self checkDepth: depth.
	[
		| name |
		name := self expect: #IDENTIFIER.
		self expect: #in.
		clauses add: (JsonnetForClause new
				 name: name text;
				 expression: (self parseExpression: depth + 1);
				 yourself).
		[ (token := self next) is: #if ] whileTrue: [
				clauses add: (JsonnetIfClause new
						 expression: (self parseExpression: depth + 1);
						 yourself) ].
		token is: #for ] whileTrue.
	(token is: aSymbol) ifFalse: [
			self
				fail: ('expected for, if or {1} after for clause, got: {2}' format: {
							 (JsonnetToken nameOfKind: aSymbol).
							 token })
				at: token location ].
	^ token
]

{ #category : 'private - operands' }
JsonnetParser >> parseComprehensionOf: aNode from: aToken depth: depth [

	| clauses end |
	clauses := OrderedCollection new.
	end := self parseClauses: clauses endingWith: #']' depth: depth + 1.
	^ JsonnetArrayComprehensionNode new
		  location: (aToken location to: end location);
		  body: aNode;
		  clauses: clauses asArray;
		  yourself
]

{ #category : 'private - operands' }
JsonnetParser >> parseDollar: aToken depth: depth [

	^ JsonnetDollarNode new
		  location: aToken location;
		  yourself
]

{ #category : 'private - greedy' }
JsonnetParser >> parseError: start depth: depth [

	| expression |
	expression := self parseExpression: depth + 1.
	^ JsonnetErrorNode new
		  location: (start to: expression location);
		  expression: expression;
		  yourself
]

{ #category : 'parsing' }
JsonnetParser >> parseExpression: depth [
	"Parse an expression as far as it goes. The depth counts as in the reference implementation, so that both refuse the same programs."

	^ self parseBelow: self class maximumPrecedence depth: depth
]

{ #category : 'private - operators' }
JsonnetParser >> parseExtensionOf: aNode from: start with: aToken depth: depth [

	| object |
	object := self parseObject: aToken depth: depth.
	^ JsonnetExtensionNode new
		  location: (start to: object location);
		  left: aNode;
		  right: object;
		  yourself
]

{ #category : 'private - operands' }
JsonnetParser >> parseFalse: aToken depth: depth [

	^ self literal: false for: aToken
]

{ #category : 'private - objects' }
JsonnetParser >> parseField: aToken after: members depth: depth [

	| field isMethod |
	field := JsonnetFieldMember new
		         location: aToken location;
		         isComputed: (aToken is: #'[');
		         name: (self parseFieldName: aToken depth: depth);
		         yourself.
	isMethod := self peekIs: #'('.
	field body: (self parseMethodBodyOf: 'method' depth: depth with: [
				 self parseOperatorOf: field at: aToken location.
				 (isMethod and: [ field isAdditive ]) ifTrue: [
					 self fail: 'cannot use +: syntax sugar in a method: ' , aToken text at: aToken location ].
				 self checkName: aToken of: field after: members ]).
	^ field
]

{ #category : 'private - objects' }
JsonnetParser >> parseFieldName: aToken depth: depth [

	| name |
	aToken isString ifTrue: [ ^ self stringNodeFor: aToken ].
	(aToken is: #IDENTIFIER) ifTrue: [ ^ self nameNodeFor: aToken ].
	name := self parseExpression: depth.
	self expect: #']'.
	^ name
]

{ #category : 'private - operators' }
JsonnetParser >> parseFieldOf: aNode from: start [

	| name |
	name := self expect: #IDENTIFIER.
	^ JsonnetIndexNode new
		  location: (start to: name location);
		  target: aNode;
		  index: (self nameNodeFor: name);
		  yourself
]

{ #category : 'private - greedy' }
JsonnetParser >> parseFunction: start depth: depth [

	| token parameters body |
	token := self next.
	(token is: #'(') ifFalse: [ self fail: 'expected ( but got ' , token printString at: token location ].
	parameters := self parseParameters: depth of: 'function'.
	body := self parseExpression: depth + 1.
	^ JsonnetFunctionNode new
		  location: (start to: body location);
		  parameters: parameters;
		  body: body;
		  yourself
]

{ #category : 'private - greedy' }
JsonnetParser >> parseIf: start depth: depth [

	| condition thenBranch elseBranch |
	condition := self parseExpression: depth + 1.
	self expect: #then.
	thenBranch := self parseExpression: depth + 1.
	(self accept: #else) ifTrue: [ elseBranch := self parseExpression: depth + 1 ].
	^ JsonnetConditionalNode new
		  location: (start to: (elseBranch ifNil: [ thenBranch ]) location);
		  condition: condition;
		  thenBranch: thenBranch;
		  elseBranch: elseBranch;
		  yourself
]

{ #category : 'private - greedy' }
JsonnetParser >> parseImport: start depth: depth [

	^ self parseImportOf: JsonnetImportNode from: start depth: depth
]

{ #category : 'private - greedy' }
JsonnetParser >> parseImportBinary: start depth: depth [

	^ self parseImportOf: JsonnetImportBinaryNode from: start depth: depth
]

{ #category : 'private - greedy' }
JsonnetParser >> parseImportOf: aNodeClass from: start depth: depth [

	| path |
	path := self parseExpression: depth + 1.
	path isStringLiteral ifFalse: [ self fail: 'computed imports are not allowed.' at: path location ].
	path kind == #STRING_BLOCK ifTrue: [ self fail: 'Cannot use text blocks in import statements.' at: path location ].
	^ aNodeClass new
		  location: (start to: path location);
		  path: path;
		  yourself
]

{ #category : 'private - greedy' }
JsonnetParser >> parseImportString: start depth: depth [

	^ self parseImportOf: JsonnetImportStringNode from: start depth: depth
]

{ #category : 'private - operators' }
JsonnetParser >> parseIndexOf: aNode from: start depth: depth [

	| first |
	(self peekIs: #']') ifTrue: [ self unexpected: self next while: 'parsing index' ].
	self peekIsColon ifFalse: [ first := self parseExpression: depth + 1 ].
	(self peekIs: #']') ifFalse: [
			^ self
				  parseSliceOf: aNode
				  start: first
				  from: start
				  depth: depth ].
	^ JsonnetIndexNode new
		  location: (start to: self next location);
		  target: aNode;
		  index: first;
		  yourself
]

{ #category : 'parsing' }
JsonnetParser >> parseLocal: start depth: depth [

	| bindings body |
	bindings := OrderedCollection new.
	[ self parseBindingAfter: bindings depth: depth + 1 ] whileTrue.
	body := self parseExpression: depth + 1.
	bindings do: [ :each | each expression location isSet ifFalse: [ each expression location: (start to: body location) ] ].
	^ JsonnetLocalNode new
		  location: (start to: body location);
		  bindings: bindings asArray;
		  body: body;
		  yourself
]

{ #category : 'private - objects' }
JsonnetParser >> parseLocalMemberAfter: members depth: depth [

	| name body |
	name := self expect: #IDENTIFIER.
	(members anySatisfy: [ :each | each isLocal and: [ each name = name text ] ]) ifTrue: [
		self fail: 'duplicate local var: ' , name text at: name location ].
	body := self parseMethodBodyOf: 'function' depth: depth with: [ self expectEquals ].
	^ JsonnetLocalMember new
		  location: name location;
		  name: name text;
		  body: body;
		  yourself
]

{ #category : 'private - objects' }
JsonnetParser >> parseMember: aToken after: members depth: depth [
	"Parse the member that aToken starts and add it to members."

	(aToken is: #local) ifTrue: [ ^ members add: (self parseLocalMemberAfter: members depth: depth) ].
	(aToken is: #assert) ifTrue: [ ^ members add: (self parseAssertMember: depth) ].
	((aToken is: #IDENTIFIER) or: [ (aToken is: #'[') or: [ aToken isString ] ]) ifFalse: [
		self unexpected: aToken while: 'parsing field definition' ].
	members add: (self parseField: aToken after: members depth: depth)
]

{ #category : 'private - objects' }
JsonnetParser >> parseMethodBodyOf: aString depth: depth with: aBlock [
	"Parse optional parameters, what aBlock reads, and a body. With parameters, answer a function, whose location is that of the body."

	| parameters body |
	(self accept: #'(') ifTrue: [ parameters := self parseParameters: depth - 1 of: aString ].
	aBlock value.
	body := self parseExpression: depth.
	parameters ifNil: [ ^ body ].
	^ JsonnetFunctionNode new
		  location: body location;
		  parameters: parameters;
		  body: body;
		  yourself
]

{ #category : 'private - operands' }
JsonnetParser >> parseNull: aToken depth: depth [

	^ self literal: nil for: aToken
]

{ #category : 'private - operands' }
JsonnetParser >> parseNumber: aToken depth: depth [

	^ self literal: (JsonnetNumber fromDecimal: aToken text) for: aToken
]

{ #category : 'private - objects' }
JsonnetParser >> parseObject: aToken depth: depth [

	| members hasComma token |
	self checkDepth: depth + 1.
	members := OrderedCollection new.
	hasComma := true.
	[ (token := self next) is: #'}' ] whileFalse: [
			(token is: #for) ifTrue: [
					^ self
						  parseObjectComprehensionOf: members
						  at: token
						  from: aToken
						  depth: depth + 1 ].
			hasComma ifFalse: [ self fail: 'expected a comma before next field.' at: token location ].
			self parseMember: token after: members depth: depth + 2.
			hasComma := self accept: #, ].
	^ JsonnetObjectLiteralNode new
		  location: (aToken location to: token location);
		  members: members asArray;
		  clauses: #(  );
		  yourself
]

{ #category : 'private - objects' }
JsonnetParser >> parseObjectComprehensionOf: members at: aToken from: start depth: depth [

	| fields clauses end |
	self checkComprehensionMembers: members at: aToken location.
	fields := members select: [ :each | each isField ].
	fields first visibility == #inherited ifFalse: [
		self fail: 'object comprehensions cannot have hidden fields.' at: aToken location ].
	fields first isComputed ifFalse: [ self fail: 'object comprehensions can only have [e] fields.' at: aToken location ].
	clauses := OrderedCollection new.
	end := self parseClauses: clauses endingWith: #'}' depth: depth + 1.
	^ JsonnetObjectLiteralNode new
		  location: (start location to: end location);
		  members: members asArray;
		  clauses: clauses asArray;
		  yourself
]

{ #category : 'private - operands' }
JsonnetParser >> parseOperand: depth [

	| token parser |
	token := self next.
	token isString ifTrue: [ ^ self stringNodeFor: token ].
	parser := self class operandParsers at: token kind ifAbsent: [
			          (token is: #'end of file') ifTrue: [ self fail: 'unexpected end of file.' at: token location ].
			          self unexpected: token while: 'parsing terminal' ].
	^ self perform: parser with: token with: depth
]

{ #category : 'private - operators' }
JsonnetParser >> parseOperatorAfter: aNode from: start depth: depth [

	| token |
	token := self next.
	(token is: #'.') ifTrue: [ ^ self parseFieldOf: aNode from: start ].
	(token is: #'[') ifTrue: [ ^ self parseIndexOf: aNode from: start depth: depth ].
	(token is: #'(') ifTrue: [ ^ self parseCallOf: aNode from: start depth: depth ].
	(token is: #'{') ifTrue: [
			^ self
				  parseExtensionOf: aNode
				  from: start
				  with: token
				  depth: depth ].
	((token is: #in) and: [ self peekIs: #super ]) ifTrue: [
			^ JsonnetInSuperNode new
				  location: (start to: self next location);
				  element: aNode;
				  yourself ].
	^ self
		  parseBinary: token text
		  after: aNode
		  from: start
		  depth: depth
]

{ #category : 'private - objects' }
JsonnetParser >> parseOperatorOf: aField at: aLocation [
	"Read one to three colons, with an optional plus before them."

	| operator colons |
	operator := (self expect: #OPERATOR) text.
	colons := (operator beginsWith: '+')
		          ifTrue: [ operator allButFirst ]
		          ifFalse: [ operator ].
	(#( ':' '::' ':::' ) includes: colons) ifFalse: [
		self fail: 'expected one of :, ::, :::, +:, +::, +:::, got: ' , operator at: aLocation ].
	aField
		isAdditive: operator first = $+;
		visibility: (#( #inherited #hidden #visible ) at: colons size)
]

{ #category : 'private - operators' }
JsonnetParser >> parseOperatorsAfter: aNode from: start below: precedence depth: depth [
	"Parse the operators, indexes and calls that follow aNode and bind tighter than precedence."

	| node |
	node := aNode.
	[
		| next |
		next := self precedenceOfNext.
		next isNotNil and: [ next < precedence ] ] whileTrue: [ node := self parseOperatorAfter: node from: start depth: depth ].
	^ node
]

{ #category : 'private - operators' }
JsonnetParser >> parseParameters: depth of: aString [
	"Parameters are read as arguments, where one without a name must be a variable."

	^ (self parseArguments: depth of: aString , ' parameter') collect: [ :each |
			  each name
				  ifNil: [
						  each expression isVariable ifFalse: [ self fail: 'could not parse parameter here.' at: each expression location ].
						  JsonnetParameter new
							  name: each expression name;
							  yourself ]
				  ifNotNil: [
						  JsonnetParameter new
							  name: each name;
							  defaultValue: each expression;
							  yourself ] ]
]

{ #category : 'private - operands' }
JsonnetParser >> parseParentheses: aToken depth: depth [

	| expression end |
	expression := self parseExpression: depth + 1.
	end := self expect: #')'.
	^ JsonnetParenthesesNode new
		  location: (aToken location to: end location);
		  expression: expression;
		  yourself
]

{ #category : 'private - operands' }
JsonnetParser >> parseSelf: aToken depth: depth [

	^ JsonnetSelfNode new
		  location: aToken location;
		  yourself
]

{ #category : 'private - operators' }
JsonnetParser >> parseSliceOf: aNode start: first from: start depth: depth [
	"Two colons in a row are one token."

	| end step hasStep |
	(hasStep := self acceptOperator: '::') ifFalse: [
			self expectSliceColon.
			((self peekIsOperator: ':') or: [ self peekIs: #']' ]) ifFalse: [ end := self parseExpression: depth + 1 ].
			(self peekIs: #']') ifFalse: [
					self expectSliceColon.
					hasStep := true ] ].
	(hasStep and: [ (self peekIs: #']') not ]) ifTrue: [ step := self parseExpression: depth + 1 ].
	^ JsonnetSliceNode new
		  location: (start to: (self expect: #']') location);
		  target: aNode;
		  start: first;
		  end: end;
		  step: step;
		  yourself
]

{ #category : 'private - operands' }
JsonnetParser >> parseSuper: aToken depth: depth [
	"The location of the node is that of the word super alone, as in the reference implementation."

	| token index |
	token := self next.
	(token is: #'.') ifTrue: [ index := self nameNodeFor: (self expect: #IDENTIFIER) ].
	(token is: #'[') ifTrue: [
			index := self parseExpression: depth + 1.
			self expect: #']' ].
	index ifNil: [ self fail: 'expected . or [ after super.' at: aToken location ].
	^ JsonnetSuperIndexNode new
		  location: aToken location;
		  index: index;
		  yourself
]

{ #category : 'private - operands' }
JsonnetParser >> parseTrue: aToken depth: depth [

	^ self literal: true for: aToken
]

{ #category : 'private - operands' }
JsonnetParser >> parseUnary: aToken depth: depth [

	| nodeClass expression |
	nodeClass := JsonnetUnaryNode
		             classFor: aToken text
		             ifNone: [ self fail: 'not a unary operator: ' , aToken text at: aToken location ].
	expression := self parseBelow: self class unaryPrecedence depth: depth + 1.
	^ nodeClass new
		  location: (aToken location to: expression location);
		  expression: expression;
		  yourself
]

{ #category : 'private - operands' }
JsonnetParser >> parseVariable: aToken depth: depth [

	^ JsonnetVariableNode new
		  location: aToken location;
		  name: aToken text;
		  yourself
]

{ #category : 'private - tokens' }
JsonnetParser >> peek [

	^ tokens at: position
]

{ #category : 'private - tokens' }
JsonnetParser >> peekIs: aSymbol [

	^ self peek is: aSymbol
]

{ #category : 'private - operators' }
JsonnetParser >> peekIsColon [

	^ (self peekIsOperator: ':') or: [ self peekIsOperator: '::' ]
]

{ #category : 'private - tokens' }
JsonnetParser >> peekIsOperator: aString [

	^ self peek isOperator: aString
]

{ #category : 'private - operators' }
JsonnetParser >> precedenceOfNext [
	"Answer the precedence of the next token, or nil when it does not continue an expression."

	| token |
	token := self peek.
	(#( #'.' #'[' #'(' #'{' ) includes: token kind) ifTrue: [ ^ self class applicationPrecedence ].
	((token is: #OPERATOR) or: [ token is: #in ]) ifFalse: [ ^ nil ].
	(token text = ':' or: [ token text = '::' ]) ifTrue: [ ^ nil ].
	^ self class precedences at: token text ifAbsent: [ self fail: 'not a binary operator: ' , token text at: token location ]
]

{ #category : 'initialization' }
JsonnetParser >> setTokens: anArray [

	tokens := anArray.
	position := 1
]

{ #category : 'private - operands' }
JsonnetParser >> stringNodeFor: aToken [

	^ JsonnetStringNode new
		  location: aToken location;
		  text: aToken text;
		  kind: aToken kind;
		  yourself
]

{ #category : 'private - errors' }
JsonnetParser >> unexpected: aToken while: aString [

	self
		fail: ('unexpected: {1} while {2}' format: {
					 (JsonnetToken nameOfKind: aToken kind).
					 aString })
		at: aToken location
]
