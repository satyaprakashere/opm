use std::ffi::c_void;

use crate::error_handling::{clear_last_error, execute_ffi_boundary, set_last_error};
use crate::value_bridge::SlintEventLoopCallback;

struct SendUserData(*mut c_void);
unsafe impl Send for SendUserData {}

#[no_mangle]
pub extern "C" fn slint_run_event_loop() -> bool {
    execute_ffi_boundary(false, || {
        clear_last_error();
        match slint_interpreter::run_event_loop() {
            Ok(()) => true,
            Err(err) => {
                set_last_error(format!("run_event_loop failed: {err}"));
                false
            }
        }
    })
}

#[no_mangle]
pub extern "C" fn slint_quit_event_loop() -> bool {
    execute_ffi_boundary(false, || {
        clear_last_error();
        match slint_interpreter::quit_event_loop() {
            Ok(()) => true,
            Err(err) => {
                set_last_error(format!("quit_event_loop failed: {err}"));
                false
            }
        }
    })
}

#[no_mangle]
pub extern "C" fn slint_invoke_from_event_loop(
    callback_proc: SlintEventLoopCallback,
    user_data: *mut c_void,
) -> bool {
    execute_ffi_boundary(false, || {
        clear_last_error();
        let Some(proc_fn) = callback_proc else {
            set_last_error("Null SlintEventLoopCallback");
            return false;
        };
        let wrapped = SendUserData(user_data);
        match slint_interpreter::invoke_from_event_loop(move || {
            let captured = wrapped;
            proc_fn(captured.0);
        }) {
            Ok(()) => true,
            Err(err) => {
                set_last_error(format!("invoke_from_event_loop failed: {err}"));
                false
            }
        }
    })
}
