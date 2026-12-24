# The standard library

Every member of `std` of Jsonnet v0.22.0 is here. The [documentation of Jsonnet](https://jsonnet.org/ref/stdlib.html) says what each one does. The two tables below say where it is written, and show an example with its value. The tests check all examples, and the values come from the C++ implementation.

Some members do not work as that documentation says:

- `std.sha1`, `std.sha256`, `std.sha512` and `std.sha3` fail with `This function is only supported in go version of jsonnet.` This is what the C++ implementation does.
- `std.native` always answers `null`, because a program cannot reach functions of the host.
- `std.extVar` gives the external variables of the [run](usage.md), and `std.thisFile` the name of the file that uses it.
- `std.trace` writes its line to the [result](usage.md), not to the console.

[Tests and differences](conformance.md) says where go-jsonnet gives another value.

## Written in Pharo

These are the functions that the C++ implementation writes in C++. They are methods of `JsonnetNativeCall`. `extVar` has no example, because its value comes from the run.

| Function | Example | Value |
| --- | --- | --- |
| `acos(x)` | `` std.acos(1) `` | `` 0 `` |
| `asciiLower(str)` | `` std.asciiLower("ABC \u00c9") == "abc \u00c9" `` | `` true `` |
| `asciiUpper(str)` | `` std.asciiUpper("abc \u00e9") == "ABC \u00e9" `` | `` true `` |
| `asin(x)` | `` std.asin(0) `` | `` 0 `` |
| `atan(x)` | `` std.atan(0) `` | `` 0 `` |
| `atan2(y, x)` | `` std.atan2(0, 1) `` | `` 0 `` |
| `ceil(x)` | `` std.ceil(-1.5) `` | `` -1 `` |
| `char(n)` | `` std.char(8364) == "\u20ac" `` | `` true `` |
| `codepoint(str)` | `` std.codepoint("\u20ac") `` | `` 8364 `` |
| `cos(x)` | `` std.cos(0) `` | `` 1 `` |
| `decodeUTF8(arr)` | `` std.decodeUTF8([226, 130, 172]) == "\u20ac" `` | `` true `` |
| `encodeUTF8(str)` | `` std.encodeUTF8("\u20ac") `` | `` [226, 130, 172] `` |
| `exp(n)` | `` std.exp(0) `` | `` 1 `` |
| `exponent(n)` | `` std.exponent(6) `` | `` 3 `` |
| `extVar(x)` |  |  |
| `filter(func, arr)` | `` std.filter(function(x) x > 1, [1, 2, 3]) `` | `` [2, 3] `` |
| `floor(x)` | `` std.floor(-1.5) `` | `` -2 `` |
| `hypot(a, b)` | `` std.hypot(3, 4) `` | `` 5 `` |
| `join(sep, arr)` | `` [std.join(",", ["a", null, "b"]), std.join([0], [[1], [2, 3]])] `` | `` ["a,b", [1, 0, 2, 3]] `` |
| `length(x)` | `` [std.isFunction(std.length), std.isFunction({})] `` | `` [true, false] `` |
| `log(n)` | `` std.log(1) `` | `` 0 `` |
| `makeArray(sz, func)` | `` std.makeArray(4, function(i) i * i) `` | `` [0, 1, 4, 9] `` |
| `mantissa(n)` | `` std.mantissa(6) `` | `` 0.75 `` |
| `md5(str)` | `` std.md5("jsonnet") `` | `` 45932699bb1ffdd8a6cdcacc9d685bf3 `` |
| `modulo(a, b)` | `` std.modulo(-7, 3) `` | `` -1 `` |
| `native(name)` | `` std.native("missing") `` | `` null `` |
| `objectFieldsEx(obj, inc_hidden)` | `` std.objectFieldsEx({ b: 1, c:: 3 }, true) `` | `` ["b", "c"] `` |
| `objectHasEx(obj, f, inc_hidden)` | `` std.objectHasEx({ a: 1, b:: 2 }, "b", true) `` | `` true `` |
| `objectRemoveKey(obj, key)` | `` std.objectRemoveKey({ a: 1, b: self.c, c:: 3 }, "a") `` | `` {"b": 3} `` |
| `parseJson(str)` | `` std.parseJson("{ \"a\": [1, 2.5e1, null, true, \"\\u0041\"] }") `` | `` {"a": [1, 25, null, true, "A"]} `` |
| `parseYaml(str)` | `` std.parseYaml("a: 1\nb:\n  - x\n  - y: no\n") `` | `` {"a": 1, "b": ["x", {"y": "no"}]} `` |
| `pow(x, n)` | `` std.pow(2, 10) `` | `` 1024 `` |
| `primitiveEquals(a, b)` | `` [std.primitiveEquals("a", "a"), std.primitiveEquals(1, "1")] `` | `` [true, false] `` |
| `range(from, to)` | `` std.range(2, 5) `` | `` [2, 3, 4, 5] `` |
| `sin(x)` | `` std.sin(0) `` | `` 0 `` |
| `splitLimit(str, c, maxsplits)` | `` std.splitLimit("a,b,c", ",", 1) `` | `` ["a", "b,c"] `` |
| `sqrt(x)` | `` std.sqrt(16) `` | `` 4 `` |
| `strReplace(str, from, to)` | `` std.strReplace("a-b-c", "-", "+") `` | `` a+b+c `` |
| `substr(str, from, len)` | `` std.substr("jsonnet", 1, 3) `` | `` son `` |
| `tan(x)` | `` std.tan(0) `` | `` 0 `` |
| `trace(str, rest)` | `` std.trace("a message", 1) `` | `` 1 `` |
| `type(x)` | `` [std.type(x) for x in [null, true, 1, "a", [], {}, function() 1]] `` | `` ["null", "boolean", "number", "string", "array", "object", "function"] `` |

## Definitions of the reference implementation

These are written in Jsonnet, in [`std.jsonnet`](https://github.com/google/jsonnet/blob/5aec27e03a61dae06461becb95089b15fe217233/stdlib/std.jsonnet) of google/jsonnet. That file is a part of this library, unchanged and with its licence, in `JsonnetStandardLibrary class >> #jsonnetSource`. It is read once for each image. The four hashes have no example, because they fail.

| Member | Example | Value |
| --- | --- | --- |
| `__array_greater(arr1, arr2)` | `` std.__array_greater([2], [1, 9]) `` | `` true `` |
| `__array_greater_or_equal(arr1, arr2)` | `` std.__array_greater_or_equal([1], [1, 2]) `` | `` false `` |
| `__array_less(arr1, arr2)` | `` std.__array_less([1], [1, 2]) `` | `` true `` |
| `__array_less_or_equal(arr1, arr2)` | `` std.__array_less_or_equal([1], [1]) `` | `` true `` |
| `__compare(v1, v2)` | `` [std.__compare("a", "b"), std.__compare(2, 1), std.__compare([1], [1])] `` | `` [-1, 1, 0] `` |
| `__compare_array(arr1, arr2)` | `` std.__compare_array([1, 2], [1, 3]) `` | `` -1 `` |
| `abs(n)` | `` std.abs(-3) `` | `` 3 `` |
| `all(arr)` | `` [std.all([true, true]), std.all([true, false])] `` | `` [true, false] `` |
| `any(arr)` | `` [std.any([false, true]), std.any([])] `` | `` [true, false] `` |
| `assertEqual(a, b)` | `` std.assertEqual({ a: 1 }, { a: 1 }) `` | `` true `` |
| `avg(arr)` | `` std.avg([1, 2, 6]) `` | `` 3 `` |
| `base64(input)` | `` std.base64("jsonnet") `` | `` anNvbm5ldA== `` |
| `base64Decode(str)` | `` std.base64Decode("anNvbm5ldA==") `` | `` jsonnet `` |
| `base64DecodeBytes(str)` | `` std.base64DecodeBytes("AQL/") `` | `` [1, 2, 255] `` |
| `clamp(x, minVal, maxVal)` | `` std.clamp(-3, 0, 5) `` | `` 0 `` |
| `contains(arr, elem)` | `` std.contains([1, 2], 3) `` | `` false `` |
| `count(arr, x)` | `` std.count([1, 2, 1], 1) `` | `` 2 `` |
| `deepJoin(arr)` | `` std.deepJoin(["a", ["b", ["c"]]]) `` | `` abc `` |
| `deg2rad(x)` | `` std.deg2rad(180) == std.pi `` | `` true `` |
| `endsWith(a, b)` | `` std.endsWith("jsonnet", "net") `` | `` true `` |
| `equals(a, b)` | `` [std.equals([1, { a: 2 }], [1, { a: 2 }]), std.equals({ a: 1 }, { a: 1, b:: 2 })] `` | `` [true, true] `` |
| `equalsIgnoreCase(str1, str2)` | `` std.equalsIgnoreCase("AbC", "aBc") `` | `` true `` |
| `escapeStringBash(str_)` | `` std.escapeStringBash("it's") `` | `` 'it'"'"'s' `` |
| `escapeStringDollars(str_)` | `` std.escapeStringDollars("a$b") `` | `` a$$b `` |
| `escapeStringJson(str_)` | `` std.escapeStringJson("a\"\n\u0001") `` | `` "a\"\n\u0001" `` |
| `escapeStringPython(str)` | `` std.escapeStringPython("a\"b") `` | `` "a\"b" `` |
| `escapeStringXML(str_)` | `` std.escapeStringXML("<a href='x'>&\"") `` | `` &lt;a href=&apos;x&apos;&gt;&amp;&quot; `` |
| `filterMap(filter_func, map_func, arr)` | `` std.filterMap(function(x) x > 1, function(x) x * 10, [1, 2, 3]) `` | `` [20, 30] `` |
| `find(value, arr)` | `` std.find(1, [1, 2, 1]) `` | `` [0, 2] `` |
| `findSubstr(pat, str)` | `` std.findSubstr("aa", "aaaa") `` | `` [0, 1, 2] `` |
| `flatMap(func, arr)` | `` std.flatMap(function(x) [x, x], [1, 2]) `` | `` [1, 1, 2, 2] `` |
| `flattenArrays(arrs)` | `` std.flattenArrays([[1], [2, [3]]]) `` | `` [1, 2, [3]] `` |
| `flattenDeepArray(value)` | `` std.flattenDeepArray([1, [2, [3]]]) `` | `` [1, 2, 3] `` |
| `foldl(func, arr, init)` | `` std.foldl(function(a, x) a + x, ["a", "b", "c"], "-") `` | `` -abc `` |
| `foldr(func, arr, init)` | `` std.foldr(function(x, a) a + x, ["a", "b", "c"], "-") `` | `` -cba `` |
| `format(str, vals)` | `` std.format("%05.1f\|%-5s\|%x\|%e\|%g\|%c", [3.14159, "ab", 255, 12345.678, 0.0001, "z"]) `` | `` 003.1\|ab   \|ff\|1.234568e+04\|0.0001\|z `` |
| `get(o, f, default, inc_hidden)` | `` std.get({ a: 1, b:: 2 }, "b", 0, false) `` | `` 0 `` |
| `isArray(v)` | `` [std.isArray([]), std.isArray({})] `` | `` [true, false] `` |
| `isBoolean(v)` | `` [std.isBoolean(false), std.isBoolean(0)] `` | `` [true, false] `` |
| `isDecimal(x)` | `` [std.isDecimal(2), std.isDecimal(2.5)] `` | `` [false, true] `` |
| `isEmpty(str)` | `` std.isEmpty("") `` | `` true `` |
| `isEven(x)` | `` [std.isEven(2), std.isEven(3)] `` | `` [true, false] `` |
| `isFunction(v)` | `` [std.isFunction(std.length), std.isFunction({})] `` | `` [true, false] `` |
| `isInteger(x)` | `` [std.isInteger(2), std.isInteger(2.5)] `` | `` [true, false] `` |
| `isNull(v)` | `` [std.isNull(null), std.isNull(0)] `` | `` [true, false] `` |
| `isNumber(v)` | `` [std.isNumber(0), std.isNumber("0")] `` | `` [true, false] `` |
| `isObject(v)` | `` [std.isObject({}), std.isObject([])] `` | `` [true, false] `` |
| `isOdd(x)` | `` [std.isOdd(2), std.isOdd(3)] `` | `` [false, true] `` |
| `isString(v)` | `` [std.isString(""), std.isString([])] `` | `` [true, false] `` |
| `lines(arr)` | `` std.lines(["a", "b"]) `` | `` a\nb\n `` |
| `log10(x)` | `` std.log10(1000) `` | `` 2.9999999999999996 `` |
| `log2(x)` | `` std.log2(8) `` | `` 3 `` |
| `lstripChars(str, chars)` | `` std.lstripChars("xxaxx", "x") `` | `` axx `` |
| `manifestIni(ini)` | `` std.manifestIni({ main: { a: 1 }, sections: { s: { b: ["x", "y"] } } }) `` | `` a = 1\n[s]\nb = x\nb = y\n `` |
| `manifestJson(value)` | `` std.manifestJson({ a: [1, {}], b: [] }) `` | `` {\n    "a": [\n        1,\n        {\n\n        }\n    ],\n    "b": [\n\n    ]\n} `` |
| `manifestJsonEx(value, indent, newline, key_val_sep)` | `` std.manifestJsonEx({ a: [1, "x"] }, " ", "\|", "=") `` | `` {\| "a"=[\|  1,\|  "x"\| ]\|} `` |
| `manifestJsonMinified(value)` | `` std.manifestJsonMinified({ a: [1, "x"], b:: 2 }) `` | `` {"a":[1,"x"]} `` |
| `manifestPython(v)` | `` std.manifestPython({ a: [true, null], b: "x" }) `` | `` {"a": [True, None], "b": "x"} `` |
| `manifestPythonVars(conf)` | `` std.manifestPythonVars({ a: true, b: [1] }) `` | `` a = True\nb = [1]\n `` |
| `manifestToml(value)` | `` std.manifestToml({ a: 1, t: { b: [1, 2], u: { c: "d" } }, l: [{ x: 1 }, { x: 2 }] }) `` | `` a = 1\n\n[[l]]\n  x = 1\n\n[[l]]\n  x = 2\n\n[t]\n  b = [\n    1,\n    2\n  ]\n\n  [t.u]\n    c = "d" `` |
| `manifestTomlEx(value, indent)` | `` std.manifestTomlEx({ t: { b: true } }, "    ") `` | `` \n\n[t]\n    b = true `` |
| `manifestXmlJsonml(value)` | `` std.manifestXmlJsonml(["a", { href: "x&y" }, "text", ["br"]]) `` | `` <a href="x&y">text<br></br></a> `` |
| `manifestYamlDoc(value, indent_array_in_object, quote_keys)` | `` std.manifestYamlDoc({ a: [1, { b: "x: y" }], c: "l1\nl2\n", d: {} }) `` | `` "a":\n- 1\n- "b": "x: y"\n"c": \|\n  l1\n  l2\n"d": {} `` |
| `manifestYamlStream(value, indent_array_in_object, c_document_end, quote_keys)` | `` std.manifestYamlStream([{ a: 1 }, [2]]) `` | `` ---\n"a": 1\n---\n- 2\n...\n `` |
| `map(func, arr)` | `` std.map(function(x) x + 1, [1, 2]) `` | `` [2, 3] `` |
| `mapWithIndex(func, arr)` | `` std.mapWithIndex(function(i, x) i * x, [5, 6, 7]) `` | `` [0, 6, 14] `` |
| `mapWithKey(func, obj)` | `` std.mapWithKey(function(k, v) k + v, { a: 1, b: 2 }) `` | `` {"a": "a1", "b": "b2"} `` |
| `max(a, b)` | `` std.max(2, 3) `` | `` 3 `` |
| `maxArray(arr, keyF, onEmpty)` | `` std.maxArray([1, 3, 2]) `` | `` 3 `` |
| `member(arr, x)` | `` std.member([1, 2], 2) `` | `` true `` |
| `mergePatch(target, patch)` | `` std.mergePatch({ a: 1, b: { c: 2, d: 3 } }, { a: null, b: { c: 4 } }) `` | `` {"b": {"c": 4, "d": 3}} `` |
| `min(a, b)` | `` std.min(2, 3) `` | `` 2 `` |
| `minArray(arr, keyF, onEmpty)` | `` std.minArray([2, 1, 3]) `` | `` 1 `` |
| `mod(a, b)` | `` [std.mod(7, 3), std.mod("%d%%", 5)] `` | `` [1, "5%"] `` |
| `objectFields(o)` | `` std.objectFields({ b: 1, a: 2, c:: 3 }) `` | `` ["a", "b"] `` |
| `objectFieldsAll(o)` | `` std.objectFieldsAll({ b: 1, a: 2, c:: 3 }) `` | `` ["a", "b", "c"] `` |
| `objectHas(o, f)` | `` std.objectHas({ a: 1, b:: 2 }, "b") `` | `` false `` |
| `objectHasAll(o, f)` | `` std.objectHasAll({ a: 1, b:: 2 }, "b") `` | `` true `` |
| `objectKeysValues(o)` | `` std.objectKeysValues({ b: 1, c:: 3 }) `` | `` [{"key": "b", "value": 1}] `` |
| `objectKeysValuesAll(o)` | `` std.objectKeysValuesAll({ b: 1, c:: 3 }) `` | `` [{"key": "b", "value": 1}, {"key": "c", "value": 3}] `` |
| `objectValues(o)` | `` std.objectValues({ b: 1, a: 2, c:: 3 }) `` | `` [2, 1] `` |
| `objectValuesAll(o)` | `` std.objectValuesAll({ b: 1, a: 2, c:: 3 }) `` | `` [2, 1, 3] `` |
| `parseHex(str)` | `` std.parseHex("ff") `` | `` 255 `` |
| `parseInt(str)` | `` std.parseInt("-123") `` | `` -123 `` |
| `parseOctal(str)` | `` std.parseOctal("755") `` | `` 493 `` |
| `pi` | `` std.deg2rad(180) == std.pi `` | `` true `` |
| `prune(a)` | `` std.prune({ a: null, b: [], c: { d: {} }, e: 0 }) `` | `` {"e": 0} `` |
| `rad2deg(x)` | `` std.rad2deg(std.pi) `` | `` 180 `` |
| `remove(arr, elem)` | `` std.remove([1, 2, 1], 1) `` | `` [2, 1] `` |
| `removeAt(arr, at)` | `` std.removeAt([1, 2, 3], 1) `` | `` [1, 3] `` |
| `repeat(what, count)` | `` std.repeat("ab", 3) `` | `` ababab `` |
| `resolvePath(f, r)` | `` std.resolvePath("a/b.libsonnet", "c.libsonnet") `` | `` a/c.libsonnet `` |
| `reverse(arr)` | `` std.reverse([1, 2, 3]) `` | `` [3, 2, 1] `` |
| `round(x)` | `` std.round(1.5) `` | `` 2 `` |
| `rstripChars(str, chars)` | `` std.rstripChars("xxaxx", "x") `` | `` xxa `` |
| `set(arr, keyF)` | `` std.set([3, 1, 2, 1]) `` | `` [1, 2, 3] `` |
| `setDiff(a, b, keyF)` | `` std.setDiff([1, 2, 3], [2]) `` | `` [1, 3] `` |
| `setInter(a, b, keyF)` | `` std.setInter([1, 2, 3], [2, 3, 4]) `` | `` [2, 3] `` |
| `setMember(x, arr, keyF)` | `` std.setMember(2, [1, 2, 3]) `` | `` true `` |
| `setUnion(a, b, keyF)` | `` std.setUnion([1, 3], [2, 3]) `` | `` [1, 2, 3] `` |
| `sha1(str)` |  |  |
| `sha256(str)` |  |  |
| `sha3(str)` |  |  |
| `sha512(str)` |  |  |
| `sign(n)` | `` std.sign(-3) `` | `` -1 `` |
| `slice(indexable, index, end, step)` | `` std.slice([0, 1, 2, 3, 4, 5], 1, 5, 2) `` | `` [1, 3] `` |
| `sort(arr, keyF)` | `` std.sort([3, 1, 2]) `` | `` [1, 2, 3] `` |
| `split(str, c)` | `` std.split("a,b,,c", ",") `` | `` ["a", "b", "", "c"] `` |
| `splitLimitR(str, c, maxsplits)` | `` std.splitLimitR("a,b,c", ",", 1) `` | `` ["a,b", "c"] `` |
| `startsWith(a, b)` | `` std.startsWith("jsonnet", "json") `` | `` true `` |
| `stringChars(str)` | `` std.stringChars("abc") `` | `` ["a", "b", "c"] `` |
| `stripChars(str, chars)` | `` std.stripChars("  -a- ", " -") `` | `` a `` |
| `sum(arr)` | `` std.sum([1, 2, 3]) `` | `` 6 `` |
| `toString(a)` | `` std.toString([1, "a", { b: null }]) `` | `` [1, "a", {"b": null}] `` |
| `trim(str)` | `` std.trim(" \t a b \n") `` | `` a b `` |
| `uniq(arr, keyF)` | `` std.uniq([1, 1, 2, 1]) `` | `` [1, 2, 1] `` |
| `xnor(x, y)` | `` [std.xnor(true, false), std.xnor(true, true)] `` | `` [false, true] `` |
| `xor(x, y)` | `` [std.xor(true, false), std.xor(true, true)] `` | `` [true, false] `` |
