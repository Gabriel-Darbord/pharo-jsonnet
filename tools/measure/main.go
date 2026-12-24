// Measure go-jsonnet beside this library, on the same programs.
//
//	go run . programs/*.jsonnet
//
// For each program it prints the fastest of ten runs, how many files a run
// reads, and the bytes that a run allocates.
package main

import (
	"fmt"
	"os"
	"path/filepath"
	"runtime"
	"time"

	"github.com/google/go-jsonnet"
)

type countingImporter struct {
	files jsonnet.FileImporter
	seen  map[string]bool
}

// Import counts a file once: the importer keeps what it has read.
func (c *countingImporter) Import(from, path string) (jsonnet.Contents, string, error) {
	contents, found, err := c.files.Import(from, path)
	if err == nil {
		c.seen[found] = true
	}
	return contents, found, err
}

func main() {
	for _, file := range os.Args[1:] {
		var best time.Duration
		var reads int
		var bytes uint64
		for run := 0; run < 10; run++ {
			importer := &countingImporter{seen: map[string]bool{}}
			vm := jsonnet.MakeVM()
			vm.Importer(importer)
			runtime.GC()
			var before, after runtime.MemStats
			runtime.ReadMemStats(&before)
			start := time.Now()
			if _, err := vm.EvaluateFile(file); err != nil {
				fmt.Fprintln(os.Stderr, err)
				os.Exit(1)
			}
			elapsed := time.Since(start)
			runtime.ReadMemStats(&after)
			if best == 0 || elapsed < best {
				best = elapsed
			}
			reads = len(importer.seen)
			bytes = after.TotalAlloc - before.TotalAlloc
		}
		fmt.Printf("| %s | %.1f ms | %d | %.1f MB |\n",
			filepath.Base(file), float64(best.Microseconds())/1000, reads, float64(bytes)/1e6)
	}
}
