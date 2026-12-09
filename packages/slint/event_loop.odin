package slint

import "base:runtime"

EventLoopProc :: #type proc(user_data: rawptr)

@(private)
EventLoopClosure :: struct {
	procedure: EventLoopProc,
	user_data: rawptr,
	odin_ctx:  runtime.Context,
}

@(private)
event_loop_trampoline :: proc "c" (raw_closure: rawptr) {
	if raw_closure == nil do return
	closure := cast(^EventLoopClosure)raw_closure
	context = closure.odin_ctx
	defer free(closure)
	closure.procedure(closure.user_data)
}

run_event_loop :: proc() -> bool {
	return slint_run_event_loop()
}

quit_event_loop :: proc() -> bool {
	return slint_quit_event_loop()
}

invoke_from_event_loop :: proc(procedure: EventLoopProc, user_data: rawptr = nil) -> bool {
	closure := new(EventLoopClosure)
	closure^ = EventLoopClosure{
		procedure = procedure,
		user_data = user_data,
		odin_ctx  = context,
	}
	ok := slint_invoke_from_event_loop(event_loop_trampoline, closure)
	if !ok {
		free(closure)
	}
	return ok
}
