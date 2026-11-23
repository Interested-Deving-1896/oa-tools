package cmd

import (
	"fmt"
	"os/exec"

	"github.com/spf13/cobra"
)

var (
	adaptVerbose bool
	runXrandr = func(output string) error {
		return exec.Command("xrandr", "--output", output, "--auto").Run()
	}
)

var adaptCmd = &cobra.Command{
	Use:   "adapt",
	Short: "Adapt the video resolution to the Virtual Machine window",
	Long: `The 'adapt' command is a post-boot utility specifically designed for live environments running inside Virtual Machines (such as VirtualBox, VMware, or QEMU/KVM).

When executed, it asks the known VirtualBox virtual outputs to use their automatic resolution. The optional --verbose flag prints each command before it is run. Missing outputs are tolerated because a VM exposes only the outputs it supports.`,
	Example: `  # Automatically resize the live system display to fit the VM window
  coa adapt
  coa adapt --verbose`,
	Run: func(cmd *cobra.Command, args []string) {
		CheckSudoRequirements(cmd.Name(), false)
		handleAdapt(adaptVerbose)
	},
}

func init() {
	adaptCmd.Flags().BoolVarP(&adaptVerbose, "verbose", "v", false, "Print each xrandr command")
	rootCmd.AddCommand(adaptCmd)
}

// handleAdapt preserves the legacy command's four-output probing behavior.
// xrandr failures are intentionally ignored: most virtual machines expose
// only a subset of these output names.
func handleAdapt(verbose bool) {
	LogCoala("Adapting monitor resolution...")

	virtualOutputs := []string{"Virtual-0", "Virtual-1", "Virtual-2", "Virtual-3"}
	for _, output := range virtualOutputs {
		if verbose {
			fmt.Printf("xrandr --output %s --auto\n", output)
		}
		_ = runXrandr(output)
	}

	LogSuccess("Resolution adapted.")
}
