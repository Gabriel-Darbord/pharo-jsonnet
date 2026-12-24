# The inspector

Inspect the result of a run to see where its values come from:

```smalltalk
(JsonnetInterpreter new run: '{ port: 80, url: "http://localhost:%d/" % self.port } + { port: 8080 }' named: 'shop.jsonnet') inspect
```

The tab **Fields** has a row for each field, hidden ones included:

| Column | |
| --- | --- |
| Name | the name of the field, or the index of an element |
| Value | the value, or `not evaluated` |
| Written as | the operator, such as `:`, `::` or `+:` |
| Written at | the file, the line and the columns of the field that gives the value |
| Overrides | the places of the fields below it, which it replaces or adds to |

Opening the tab evaluates nothing. A double click on a row evaluates this field and what it needs, and no other field. If the field fails, its row shows the error and the other rows still work. A row with an object or an array opens like the result itself.

The tab **JSON** shows the whole result. This evaluates every visible field.

## In code

The same facts are there without the inspector:

```smalltalk
result := JsonnetInterpreter new run: '{ port: 80 } + { port: 8080 }' named: 'shop.jsonnet'.
origins := result root originsOf: 'port'.
origins first location printString. "'shop.jsonnet:1:18-28'"
origins last location printString. "'shop.jsonnet:1:3-11'"
```

The first origin gives the value. The others are overridden, but `super` can still ask for them.

No program has the fields that `std.parseJson` and `std.parseYaml` read. Their origin is the place of the call:

```smalltalk
result := JsonnetInterpreter new run: '{ port: 80 } + std.parseJson(''{"port": 81}'')' named: 'shop.jsonnet'.
(result root originsOf: 'port') first location printString. "'shop.jsonnet:1:16-45'"
```
