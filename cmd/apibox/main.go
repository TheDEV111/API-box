// Command apibox is the APIBox entry point.
//
// This is the pre-Phase-1 placeholder. The Cobra command tree lands in
// internal/cli during Phase 1 (see docs/roadmap.md).
package main

import (
	"fmt"
	"os"

	"github.com/TheDEV111/API-box/internal/version"
)

func main() {
	if len(os.Args) > 1 && (os.Args[1] == "version" || os.Args[1] == "--version") {
		fmt.Println(version.String())
		return
	}
	fmt.Fprintln(os.Stderr, "apibox: no commands implemented yet; try `apibox version`")
	os.Exit(2)
}
