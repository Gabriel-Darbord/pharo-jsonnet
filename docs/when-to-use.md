# When to use it

Use Jsonnet when several configurations are almost the same, and when a wrong one must be found before it is used. A field can depend on another field, and it follows when a variant changes that field:

```jsonnet
local service = { port: 80, url: 'http://localhost:%d/' % self.port };
(service { port: 8080 }).url
// http://localhost:8080/
```

It is also the right choice when the project has Jsonnet files already.

## When something else is better

- **You have the values already, and need JSON.** [NeoJSON](https://github.com/svenvc/NeoJSON), or the `STONJSON` of Pharo, writes Pharo objects as JSON and reads them back. It is faster and simpler. Here, the input is a program.
- **You need text that is not data**, such as a web page or an email. [Jinja](https://github.com/Gabriel-Darbord/pharo-jinja) fills templates. A template that makes JSON or YAML must quote and indent correctly by itself. A Jsonnet program describes the data, so its JSON is always correct.
- **Only Pharo code needs the configuration.** A class with methods does the same work, with the tools that you know.
- **You want to run programs of strangers.** The [limits](limits.md) stop a program that is too large, but this library is no sandbox.
- **You evaluate very large projects, and time matters.** [go-jsonnet](https://github.com/google/go-jsonnet) can be faster. [Limits and speed](limits.md) has measurements.

NeoJSON and Jinja are not needed to use this library.
