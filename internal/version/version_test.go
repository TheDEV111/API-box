package version

import (
	"strings"
	"testing"
)

func TestStringIncludesMetadata(t *testing.T) {
	Version, Commit, Date = "1.2.3", "abc123", "2026-01-01"
	got := String()
	for _, want := range []string{"1.2.3", "abc123", "2026-01-01"} {
		if !strings.Contains(got, want) {
			t.Errorf("String() = %q, missing %q", got, want)
		}
	}
}
