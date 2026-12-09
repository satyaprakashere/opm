package main

import "core:fmt"
import slint "../.."

main :: proc() {
	compiler := slint.compiler_create()
	defer slint.compiler_destroy(compiler)

	ui_source := `
		import { Button, VerticalBox } from "std-widgets.slint";
		export component CounterWindow inherits Window {
			title: "Slint + Odin Counter";
			preferred-width: 360px;
			preferred-height: 180px;
			in-out property <int> counter: 0;
			callback increment();

			VerticalBox {
				alignment: center;
				Text {
					text: "Count: " + root.counter;
					font-size: 24px;
					horizontal-alignment: center;
				}
				Button {
					text: "Increment (+1)";
					clicked => { root.increment(); }
				}
			}
		}
	`

	definition, ok := slint.compiler_build_from_source(compiler, ui_source, "counter.slint")
	if !ok {
		fmt.eprintln("Slint compilation failed:", slint.last_error())
		return
	}
	defer slint.definition_destroy(definition)

	instance, inst_ok := slint.definition_create_instance(definition)
	if !inst_ok {
		fmt.eprintln("Failed to instantiate component:", slint.last_error())
		return
	}
	defer slint.instance_destroy(instance)

	slint.instance_set_callback(instance, "increment", proc(args: []slint.Value, user_data: rawptr) -> slint.Value {
		window_instance := cast(slint.Instance)user_data
		current, _ := slint.instance_get_f64(window_instance, "counter")
		slint.instance_set_f64(window_instance, "counter", current + 1)
		return slint.value_void()
	}, instance)

	slint.instance_run(instance)
}
