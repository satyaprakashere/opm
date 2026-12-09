use std::path::PathBuf;

use slint_interpreter::{Compiler, ComponentDefinition, Diagnostic, DiagnosticLevel};

use crate::error_handling::{clear_last_error, execute_ffi_boundary, set_last_error};
use crate::string_types::{
    borrowed_str_from_parts, SlintDiagnostic, SlintDiagnosticLevel, SlintDiagnosticList,
    SlintStringSlice,
};

/// Opaque handle wrapping `slint_interpreter::Compiler` and its latest diagnostics.
pub struct SlintCompilerHandle {
    pub inner: Compiler,
    pub last_diagnostics: Vec<Diagnostic>,
}

/// Opaque handle wrapping `slint_interpreter::ComponentDefinition`.
pub struct SlintDefinitionHandle {
    pub inner: ComponentDefinition,
}

#[no_mangle]
pub extern "C" fn slint_compiler_new() -> *mut SlintCompilerHandle {
    execute_ffi_boundary(std::ptr::null_mut(), || {
        clear_last_error();
        let compiler = Compiler::default();
        Box::into_raw(Box::new(SlintCompilerHandle {
            inner: compiler,
            last_diagnostics: Vec::new(),
        }))
    })
}

#[no_mangle]
pub extern "C" fn slint_compiler_free(compiler_handle: *mut SlintCompilerHandle) {
    if !compiler_handle.is_null() {
        unsafe {
            let _ = Box::from_raw(compiler_handle);
        }
    }
}

#[no_mangle]
pub extern "C" fn slint_compiler_add_include_path(
    compiler_handle: *mut SlintCompilerHandle,
    path_pointer: *const u8,
    path_length: usize,
) -> bool {
    execute_ffi_boundary(false, || {
        clear_last_error();
        if compiler_handle.is_null() {
            set_last_error("Null SlintCompilerHandle");
            return false;
        }
        let path_str = match unsafe { borrowed_str_from_parts(path_pointer, path_length) } {
            Ok(s) => s,
            Err(err) => {
                set_last_error(err);
                return false;
            }
        };
        let handle = unsafe { &mut *compiler_handle };
        let mut paths = handle.inner.include_paths().to_vec();
        paths.push(PathBuf::from(path_str));
        handle.inner.set_include_paths(paths);
        true
    })
}

#[no_mangle]
pub extern "C" fn slint_compiler_set_style(
    compiler_handle: *mut SlintCompilerHandle,
    style_pointer: *const u8,
    style_length: usize,
) -> bool {
    execute_ffi_boundary(false, || {
        clear_last_error();
        if compiler_handle.is_null() {
            set_last_error("Null SlintCompilerHandle");
            return false;
        }
        let style_str = match unsafe { borrowed_str_from_parts(style_pointer, style_length) } {
            Ok(s) => s,
            Err(err) => {
                set_last_error(err);
                return false;
            }
        };
        let handle = unsafe { &mut *compiler_handle };
        handle.inner.set_style(style_str.to_string());
        true
    })
}

#[no_mangle]
pub extern "C" fn slint_compiler_build_from_path(
    compiler_handle: *mut SlintCompilerHandle,
    path_pointer: *const u8,
    path_length: usize,
) -> *mut SlintDefinitionHandle {
    execute_ffi_boundary(std::ptr::null_mut(), || {
        clear_last_error();
        if compiler_handle.is_null() {
            set_last_error("Null SlintCompilerHandle");
            return std::ptr::null_mut();
        }
        let path_str = match unsafe { borrowed_str_from_parts(path_pointer, path_length) } {
            Ok(s) => s,
            Err(err) => {
                set_last_error(err);
                return std::ptr::null_mut();
            }
        };
        let handle = unsafe { &mut *compiler_handle };
        let build_future = handle.inner.build_from_path(PathBuf::from(path_str));
        let compilation_result = spin_on_build(build_future);
        handle.last_diagnostics = compilation_result.diagnostics().collect();
        let maybe_component = compilation_result.components().next();
        match maybe_component {
            Some(compiled_definition) => {
                Box::into_raw(Box::new(SlintDefinitionHandle {
                    inner: compiled_definition,
                }))
            }
            None => {
                set_last_error("Failed to compile .slint file from path; inspect diagnostics");
                std::ptr::null_mut()
            }
        }
    })
}

#[no_mangle]
pub extern "C" fn slint_compiler_build_from_source(
    compiler_handle: *mut SlintCompilerHandle,
    source_pointer: *const u8,
    source_length: usize,
    path_pointer: *const u8,
    path_length: usize,
) -> *mut SlintDefinitionHandle {
    execute_ffi_boundary(std::ptr::null_mut(), || {
        clear_last_error();
        if compiler_handle.is_null() {
            set_last_error("Null SlintCompilerHandle");
            return std::ptr::null_mut();
        }
        let source_str = match unsafe { borrowed_str_from_parts(source_pointer, source_length) } {
            Ok(s) => s,
            Err(err) => {
                set_last_error(err);
                return std::ptr::null_mut();
            }
        };
        let path_str = match unsafe { borrowed_str_from_parts(path_pointer, path_length) } {
            Ok(s) => s,
            Err(err) => {
                set_last_error(err);
                return std::ptr::null_mut();
            }
        };
        let handle = unsafe { &mut *compiler_handle };
        let build_future = handle
            .inner
            .build_from_source(source_str.to_string(), PathBuf::from(path_str));
        let compilation_result = spin_on_build(build_future);
        handle.last_diagnostics = compilation_result.diagnostics().collect();
        let maybe_component = compilation_result.components().next();
        match maybe_component {
            Some(compiled_definition) => {
                Box::into_raw(Box::new(SlintDefinitionHandle {
                    inner: compiled_definition,
                }))
            }
            None => {
                set_last_error("Failed to compile .slint source; inspect diagnostics");
                std::ptr::null_mut()
            }
        }
    })
}

#[no_mangle]
pub extern "C" fn slint_compiler_diagnostics(
    compiler_handle: *const SlintCompilerHandle,
) -> SlintDiagnosticList {
    execute_ffi_boundary(SlintDiagnosticList::empty(), || {
        if compiler_handle.is_null() {
            return SlintDiagnosticList::empty();
        }
        let handle = unsafe { &*compiler_handle };
        let diagnostics: Vec<SlintDiagnostic> = handle
            .last_diagnostics
            .iter()
            .map(|diag| {
                let level = match diag.level() {
                    DiagnosticLevel::Error => SlintDiagnosticLevel::Error,
                    DiagnosticLevel::Warning => SlintDiagnosticLevel::Warning,
                    _ => SlintDiagnosticLevel::Note,
                };
                let (line_number, column_number) = diag.line_column();
                let source_file = diag
                    .source_file()
                    .map(|p| p.to_string_lossy().into_owned())
                    .unwrap_or_default();
                SlintDiagnostic {
                    level,
                    message: SlintStringSlice::from_str(diag.message()),
                    source_file: SlintStringSlice::from_str(&source_file),
                    line_number: line_number as u32,
                    column_number: column_number as u32,
                }
            })
            .collect();
        SlintDiagnosticList::from_vec(diagnostics)
    })
}

#[no_mangle]
pub extern "C" fn slint_definition_free(definition_handle: *mut SlintDefinitionHandle) {
    if !definition_handle.is_null() {
        unsafe {
            let _ = Box::from_raw(definition_handle);
        }
    }
}

#[no_mangle]
pub extern "C" fn slint_definition_name(
    definition_handle: *const SlintDefinitionHandle,
) -> SlintStringSlice {
    execute_ffi_boundary(SlintStringSlice::empty(), || {
        if definition_handle.is_null() {
            return SlintStringSlice::empty();
        }
        let handle = unsafe { &*definition_handle };
        SlintStringSlice::from_str(handle.inner.name())
    })
}

/// Polls a `ComponentCompiler` build future synchronously without pulling in an async runtime.
fn spin_on_build<F: std::future::Future>(future: F) -> F::Output {
    use std::task::{Context, Poll, RawWaker, RawWakerVTable, Waker};

    fn dummy_raw_waker() -> RawWaker {
        fn no_op(_: *const ()) {}
        fn clone(_: *const ()) -> RawWaker {
            dummy_raw_waker()
        }
        static VTABLE: RawWakerVTable = RawWakerVTable::new(clone, no_op, no_op, no_op);
        RawWaker::new(std::ptr::null(), &VTABLE)
    }

    let waker = unsafe { Waker::from_raw(dummy_raw_waker()) };
    let mut context = Context::from_waker(&waker);
    let mut pinned = std::pin::pin!(future);
    loop {
        match pinned.as_mut().poll(&mut context) {
            Poll::Ready(output) => return output,
            Poll::Pending => std::thread::yield_now(),
        }
    }
}
