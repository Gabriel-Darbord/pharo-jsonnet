# Test data

## Programs from elsewhere

`google-jsonnet/` has the test programs of [google/jsonnet](https://github.com/google/jsonnet) `v0.22.0`, at commit [`5aec27e03a61dae06461becb95089b15fe217233`](https://github.com/google/jsonnet/tree/5aec27e03a61dae06461becb95089b15fe217233/test_suite). They keep their licence, the Apache License 2.0, in [`LICENSE`](google-jsonnet/LICENSE).

- The programs, their expected outputs and the files that they import are unchanged.
- The expected outputs of the formatter (`*.fmt.golden`), the scripts and the build files are left out.
- [`SHA256SUMS`](google-jsonnet/SHA256SUMS) has the checksum of each file. The tests compare them.

`JsonnetConformanceTest`, in the package `Jsonnet-Tests`, runs the programs. [`docs/conformance.md`](../docs/conformance.md) says how.

## Generated programs

`generated/sample.json` has programs that `JsonnetProgramGenerator` of this repository wrote, and the answers that google/jsonnet and go-jsonnet, both `v0.22.0`, gave for them. `JsonnetComparisonTest` compares them with the answers of this library. [`docs/conformance.md`](../docs/conformance.md#generated-programs) says how to make more.
