package main

import "core:fmt"
import slint "../.."

main :: proc() {
	compiler := slint.compiler_create()
	defer slint.compiler_destroy(compiler)

	definition, ok := slint.compiler_build_from_path(compiler, "examples/panchanga_viewer/ui/panchanga.slint")
	if !ok {
		fmt.eprintln("Failed to compile panchanga.slint:", slint.last_error())
		return
	}
	defer slint.definition_destroy(definition)

	instance, inst_ok := slint.definition_create_instance(definition)
	if !inst_ok {
		fmt.eprintln("Failed to instantiate PanchangaWindow:", slint.last_error())
		return
	}
	defer slint.instance_destroy(instance)

	slint.instance_set_string(instance, "tithi", "एकादशी")
	slint.instance_set_string(instance, "nakshatra", "अश्विनी")
	slint.instance_run(instance)
}
