package cli

import "core:fmt"
import "core:os"
import "core:strings"

Tool_Status :: struct {
	name:      string,
	found:     bool,
	version:   string,
	required:  bool,
}

doctor :: proc() {
	fmt.println("opm doctor — checking environment\n")

	tools := []struct{
		name: string,
		cmd: []string,
		required: bool,
	}{
		{"odin",     {"odin",     "version"},       true},
		{"clang",    {"clang",    "--version"},      true},
		{"git",      {"git",      "--version"},      true},
		{"cbindgen", {"cbindgen", "--version"},      false},
		{"rustc",    {"rustc",    "--version"},      false},
	}

	all_required_ok := true

	for tool in tools {
		desc := os.Process_Desc{command = tool.cmd}
		state, out, _, err := os.process_exec(desc, context.temp_allocator)

		found := err == nil && state.success
		version := ""
		if found {
			version = strings.trim_space(string(out))
			// Take just first line
			newline := strings.index_byte(version, '\n')
			if newline > 0 do version = strings.trim_space(version[:newline])
		}

		status_icon := found ? "✓" : (tool.required ? "✗" : "?")
		req_label := tool.required ? "(required)" : "(optional)"

		if found {
			fmt.printfln("  %s %s  %s", status_icon, tool.name, version)
		} else {
			fmt.printfln("  %s %s — not found  %s", status_icon, tool.name, req_label)
		}

		if tool.required && !found {
			all_required_ok = false
		}
	}

	fmt.println()
	if all_required_ok {
		fmt.println("✓ All required tools are available. OPM is ready to use.")
	} else {
		fmt.println("✗ Some required tools are missing. Please install them before using OPM.")
	}
}
