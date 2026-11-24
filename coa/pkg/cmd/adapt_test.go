package cmd

import (
	"errors"
	"reflect"
	"testing"
)

func TestHandleAdaptProbesLegacyVirtualOutputsAndToleratesMissingOutputs(t *testing.T) {
	original := runXrandr
	t.Cleanup(func() { runXrandr = original })

	var got []string
	runXrandr = func(output string) error {
		got = append(got, output)
		return errors.New("output is not present")
	}

	handleAdapt(false)

	want := []string{"Virtual-0", "Virtual-1", "Virtual-2", "Virtual-3"}
	if !reflect.DeepEqual(got, want) {
		t.Fatalf("runXrandr outputs = %#v, want %#v", got, want)
	}
}

func TestAdaptCommandExposesLegacyVerboseFlag(t *testing.T) {
	flag := adaptCmd.Flags().Lookup("verbose")
	if flag == nil {
		t.Fatal("adapt command is missing --verbose")
	}
	if flag.Shorthand != "v" {
		t.Fatalf("--verbose shorthand = %q, want %q", flag.Shorthand, "v")
	}
}
