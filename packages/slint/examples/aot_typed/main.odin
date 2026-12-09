package main

import "core:fmt"
import slint "../.."

main :: proc() {
	window, ok := aot_app_window_create()
	if !ok {
		fmt.eprintln("Failed to create AotAppWindow:", slint.last_error())
		return
	}
	defer aot_app_window_destroy(&window)

	model := slint.vec_model_create()
	defer slint.vec_model_destroy(model)

	slint.vec_model_push(model, "प्रथमम् — First Item")
	slint.vec_model_push(model, "द्वितीयम् — Second Item")
	aot_app_window_set_items_model(&window, model)

	aot_app_window_on_add_item(&window, proc(args: []slint.Value, user_data: rawptr) -> slint.Value {
		m := cast(^slint.VecModel)user_data
		idx := slint.vec_model_count(m^) + 1
		item_text := fmt.tprintf("Item #%d", idx)
		slint.vec_model_push(m^, item_text)
		return slint.value_void()
	}, &model)

	aot_app_window_run(&window)
}
