use std::cell::RefCell;
use std::panic::{catch_unwind, AssertUnwindSafe};

use crate::string_types::SlintStringSlice;

thread_local! {
    static LAST_ERROR_MESSAGE: RefCell<String> = const { RefCell::new(String::new()) };
}

/// Records the most recent error message on the current thread.
pub fn set_last_error(message: impl Into<String>) {
    LAST_ERROR_MESSAGE.with(|cell| {
        *cell.borrow_mut() = message.into();
    });
}

/// Clears the thread-local error message before a fallible FFI call.
pub fn clear_last_error() {
    LAST_ERROR_MESSAGE.with(|cell| {
        cell.borrow_mut().clear();
    });
}

/// Executes a closure across the FFI boundary while preventing Rust panics from unwinding into Odin.
pub fn execute_ffi_boundary<T, F>(fallback: T, operation: F) -> T
where
    F: FnOnce() -> T,
{
    match catch_unwind(AssertUnwindSafe(operation)) {
        Ok(result) => result,
        Err(panic_payload) => {
            let panic_message = if let Some(text) = panic_payload.downcast_ref::<&str>() {
                (*text).to_string()
            } else if let Some(text) = panic_payload.downcast_ref::<String>() {
                text.clone()
            } else {
                "Unknown Rust panic crossed the Slint-Odin FFI boundary".to_string()
            };
            set_last_error(panic_message);
            fallback
        }
    }
}

/// Returns a newly allocated `SlintStringSlice` containing the last error message on this thread.
/// The caller must free the returned slice using `slint_string_free`.
#[no_mangle]
pub extern "C" fn slint_last_error_message() -> SlintStringSlice {
    LAST_ERROR_MESSAGE.with(|cell| {
        let borrowed = cell.borrow();
        SlintStringSlice::from_str(borrowed.as_str())
    })
}

/// Clears the last error message on the calling thread.
#[no_mangle]
pub extern "C" fn slint_clear_last_error() {
    clear_last_error();
}
