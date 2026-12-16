// apfsx: list or copy files out of an APFS disk image without mounting it.
//   apfsx ls <dmg> <path>
//   apfsx cp <dmg> <path> <destdir>
package main

import (
	"fmt"
	"os"

	apfs "github.com/blacktop/go-apfs"
)

func main() {
	if len(os.Args) < 4 {
		fmt.Fprintln(os.Stderr, "usage: apfsx ls <dmg> <path> | apfsx cp <dmg> <path> <destdir>")
		os.Exit(2)
	}
	a, err := apfs.Open(os.Args[2])
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	defer a.Close()
	switch os.Args[1] {
	case "ls":
		err = a.List(os.Args[3])
	case "cp":
		err = a.Copy(os.Args[3], os.Args[4])
	default:
		err = fmt.Errorf("unknown command %s", os.Args[1])
	}
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}
