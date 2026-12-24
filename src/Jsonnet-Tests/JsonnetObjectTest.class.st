"
I test inheritance, late binding, visibility, object locals and assertions.
"
Class {
	#name : 'JsonnetObjectTest',
	#superclass : 'JsonnetTestCase',
	#category : 'Jsonnet-Tests-Evaluation',
	#package : 'Jsonnet-Tests',
	#tag : 'Evaluation'
}

{ #category : 'tests' }
JsonnetObjectTest >> testAdditiveFields [

	self assert: '{ a: 1 } + { a+: 2 }' printsAs: '{"a": 3}'.
	self assert: '{ a+: 2 }' printsAs: '{"a": 2}'.
	self assert: '{ a: { x: 1 }, b: [1] } + { a+: { y: 2 }, b+: [2] }' printsAs: '{"a": {"x": 1, "y": 2}, "b": [1, 2]}'.
	self assert: '{ a:: { x: 1 } } + { a+::: { y: self.x } }' printsAs: '{"a": {"x": 1, "y": 1}}'
]

{ #category : 'tests' }
JsonnetObjectTest >> testAssertions [

	self assert: '{ a: 1, assert self.a > 0 }' printsAs: '{"a": 1}'.
	self assert: '{ a: 1, assert self.a > 0 : "a must be positive" } { a: -1 }' failsWith: 'a must be positive'.
	self assert: '{ a: 1, assert false }' failsWith: 'Object assertion failed.'.
	self assert: 'local o = { a: 1, assert false : "unused" }; 3' evaluatesTo: 3
]

{ #category : 'tests' }
JsonnetObjectTest >> testAssertionsOfEveryLayer [

	self assert: '({ a: 1, assert self.b == 2 : "base" } + { b: 3 }).a' failsWith: 'base'.
	self assert: '({ a: 1, assert self.b == 2 : "base" } + { b: 2 }).a' evaluatesTo: 1
]

{ #category : 'tests' }
JsonnetObjectTest >> testComprehension [

	self assert: '{ [x + y]: x + self.k for x in ["a", "b"] for y in ["1"] if x != "b" } { k:: "!" }' printsAs: '{"a1": "a!"}'.
	self assert: 'local n = 2; { ["k" + i]: i * n for i in std.range(1, 3) }' printsAs: '{"k1": 2, "k2": 4, "k3": 6}'
]

{ #category : 'tests' }
JsonnetObjectTest >> testComputedNames [

	self assert: '{ ["a" + 1]: 1, [if false then "b"]: error "left out" }' printsAs: '{"a1": 1}'.
	self assert: '{ ["a"]: 1, ["a"]: 2 }' failsWith: 'duplicate field name: "a"'.
	self assert: '{ [1]: 1 }' failsWith: 'field name was not a string.'
]

{ #category : 'tests' }
JsonnetObjectTest >> testDiamond [
	"The same mixin can be there twice. Each time, super is what is below it."

	self
		assert: 'local top = { log: ["top"] }, mix = { log: super.log + ["mix"] }, left = mix { log: super.log + ["left"] };
(top + left + mix { log: super.log + ["right"] }).log'
		evaluatesTo: #( 'top' 'mix' 'left' 'mix' 'right' )
]

{ #category : 'tests' }
JsonnetObjectTest >> testDollarIsTheOutermostObject [

	self assert: '{ a: 1, b: { a: 2, c: { d: $.a, e: self.d } } }.b.c' printsAs: '{"d": 1, "e": 1}'
]

{ #category : 'tests' }
JsonnetObjectTest >> testEarlyEvaluationIsDetected [
	"The same program with the base made a plain value first, which is the mistake that late binding avoids."

	| program |
	program := 'local base = { port: 80, address: "x:" + self.port }; (BASE { port: 443 }).address'.
	self assert: (program copyReplaceAll: 'BASE' with: 'base') evaluatesTo: 'x:443'.
	self assert: (program copyReplaceAll: 'BASE' with: 'std.mergePatch(base, {})') evaluatesTo: 'x:80'
]

{ #category : 'tests' }
JsonnetObjectTest >> testEquality [

	self assert: '{ a: 1, b:: 2 } == { a: 1, b:: 3 }' evaluatesTo: true.
	self assert: '{ a: 1 } == { a: 1, b: 2 }' evaluatesTo: false.
	self assert: '[{ a: [1, null] }] == [{ a: [1, null] }]' evaluatesTo: true.
	self assert: '{ f:: 1 } == { }' evaluatesTo: true
]

{ #category : 'tests' }
JsonnetObjectTest >> testGettingAFieldLeavesTheOthers [

	self assert: '{ a: 1, b: error "b" }.a' evaluatesTo: 1.
	self assert: '{ a: { b: { c: 2 }, d: error "d" } }.a.b.c' evaluatesTo: 2
]

{ #category : 'tests' }
JsonnetObjectTest >> testManifestingNeedsVisibleFieldsOnly [

	self assert: '{ a: 1, b:: error "b" }' printsAs: '{"a": 1}'.
	self assert: '{ a: 1, b: error "b" }' failsWith: 'b'
]

{ #category : 'tests' }
JsonnetObjectTest >> testMethods [

	self assert: '{ scale:: 2, times(x):: x * self.scale, r: self.times(4) } { scale: 3 }' printsAs: '{"r": 12}'
]

{ #category : 'tests' }
JsonnetObjectTest >> testNamesAreSortedByCodePoint [

	self assert: (interpreter evaluate: '{ b: 1, "\u00e9": 2, a: 3, B: 4, "\ud83d\ude00": 5, "\uffff": 6 }') keys equals: {
			'B'.
			'a'.
			'b'.
			(Character value: 16rE9) asString.
			(Character value: 16rFFFF) asString.
			(Character value: 16r1F600) asString }
]

{ #category : 'tests' }
JsonnetObjectTest >> testNestedOverrideNeedsLateBinding [
	"Here an evaluation of the base before the extension gives the port 80 in the address."

	self
		assert: 'local base = {
  host: "localhost",
  port: 80,
  server: { address: $.host + ":" + $.port, retries: 1 },
};
local production = base { host: "example.org", port: 443, server+: { retries: 5 } };
[base.server, production.server]'
		printsAs: '[{"address": "localhost:80", "retries": 1}, {"address": "example.org:443", "retries": 5}]'
]

{ #category : 'tests' }
JsonnetObjectTest >> testObjectLocals [

	self assert: '{ local x = self.a, a: 1, b: x } { a: 2 }' printsAs: '{"a": 2, "b": 2}'.
	self assert: '{ local f(n) = n + $.a, a: 1, b: { c: f(10) } }' printsAs: '{"a": 1, "b": {"c": 11}}'
]

{ #category : 'tests' }
JsonnetObjectTest >> testRemovedField [

	self assert: 'std.objectRemoveKey({ a: 1, b: 2 }, "a")' printsAs: '{"b": 2}'.
	self assert: '{ a: 1 } + std.objectRemoveKey({ a: 2, b: super.a }, "a")' printsAs: '{"a": 1, "b": 1}'
]

{ #category : 'tests' }
JsonnetObjectTest >> testSuperLooksBelowTheLayerOfItsField [

	self assert: 'local a = { f: "a" }, b = { f: super.f + "b" }, c = { f: super.f + "c" }; (a + b + c).f' evaluatesTo: 'abc'.
	self assert: 'local a = { f: 1, g: self.f }, b = { f: 2, h: super.g }; (a + b).h' evaluatesTo: 2.
	self assert: '({ a: 1 } + { a: 2, b: super["a"] } + { a: 3 }).b' evaluatesTo: 1
]

{ #category : 'tests' }
JsonnetObjectTest >> testSuperWithoutField [

	self assert: '{ a: super.a }.a' failsWith: 'attempt to use super when there is no super class.'.
	self assert: '["a" in super for x in [1]]' failsWith: 'Can''t use super outside of an object.'.
	self assert: '({ a: 1 } + { b: "a" in super, c: "b" in super })' printsAs: '{"a": 1, "b": true, "c": false}'
]

{ #category : 'tests' }
JsonnetObjectTest >> testTestingAFieldDoesNotEvaluateIt [

	self
		assert:
		'local o = { a: error "a", b:: error "b", assert error "assertion" }; ["a" in o, "c" in o, std.objectHas(o, "b"), std.objectHasAll(o, "b"), std.length(o)]'
		evaluatesTo: #( true false false true 1 )
]

{ #category : 'tests' }
JsonnetObjectTest >> testVisibility [

	self assert: '{ a: 1, b:: 2, c::: 3 }' printsAs: '{"a": 1, "c": 3}'.
	self assert: '{ a:: 1 } + { a: 2 }' printsAs: '{ }'.
	self assert: '{ a:: 1 } + { a::: 2 }' printsAs: '{"a": 2}'.
	self assert: '{ a: 1 } + { a:: 2 }' printsAs: '{ }'.
	self assert: '{ a:: 1 }.a' evaluatesTo: 1
]
