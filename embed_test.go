package main

import (
	"io/fs"
	"strings"
	"testing"
)

func TestEmbeddedTemplates(t *testing.T) {
	for name, fsys := range map[string]fs.FS{"content": content, "minimal": minimal} {
		err := fs.WalkDir(fsys, ".", func(p string, d fs.DirEntry, err error) error {
			if err != nil {
				return err
			}
			if d.IsDir() {
				return nil
			}
			for _, unwanted := range []string{".zig-cache", "zig-out", "zig-pkg", "spy.sh"} {
				if strings.Contains(p, unwanted) {
					t.Errorf("%s embeds %s", name, p)
				}
			}
			return nil
		})
		if err != nil {
			t.Fatal(err)
		}
	}
}
