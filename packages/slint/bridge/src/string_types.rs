use std::slice;
use std::str;

/// UTF-8 string slice passed across the C-ABI boundary without requiring null termination.
#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct SlintStringSlice {
    pub data_pointer: *mut u8,
    pub byte_length: usize,
    pub capacity: usize,
}

impl SlintStringSlice {
    pub fn empty() -> Self {
        Self {
            data_pointer: std::ptr::null_mut(),
            byte_length: 0,
            capacity: 0,
        }
    }

    /// Allocates an owned UTF-8 buffer on the Rust heap for transfer to Odin.
    pub fn from_str(text: &str) -> Self {
        if text.is_empty() {
            return Self::empty();
        }
        let mut owned_bytes = text.as_bytes().to_vec();
        let data_pointer = owned_bytes.as_mut_ptr();
        let byte_length = owned_bytes.len();
        let capacity = owned_bytes.capacity();
        std::mem::forget(owned_bytes);
        Self {
            data_pointer,
            byte_length,
            capacity,
        }
    }
}

/// Converts a borrowed `(pointer, length)` pair from Odin into a Rust `&str`.
pub unsafe fn borrowed_str_from_parts<'a>(
    data_pointer: *const u8,
    byte_length: usize,
) -> Result<&'a str, &'static str> {
    if byte_length == 0 {
        return Ok("");
    }
    if data_pointer.is_null() {
        return Err("Null string pointer with non-zero byte length");
    }
    let byte_slice = slice::from_raw_parts(data_pointer, byte_length);
    str::from_utf8(byte_slice).map_err(|_| "Invalid UTF-8 sequence passed from Odin")
}

/// Frees a `SlintStringSlice` previously allocated by the Rust bridge.
#[no_mangle]
pub extern "C" fn slint_string_free(slice_to_free: SlintStringSlice) {
    if !slice_to_free.data_pointer.is_null() && slice_to_free.capacity > 0 {
        unsafe {
            let _ = Vec::from_raw_parts(
                slice_to_free.data_pointer,
                slice_to_free.byte_length,
                slice_to_free.capacity,
            );
        }
    }
}

/// Severity level for `.slint` compiler diagnostics.
#[repr(C)]
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum SlintDiagnosticLevel {
    Error = 0,
    Warning = 1,
    Note = 2,
}

/// Single compiler diagnostic emitted by `ComponentCompiler`.
#[repr(C)]
pub struct SlintDiagnostic {
    pub level: SlintDiagnosticLevel,
    pub message: SlintStringSlice,
    pub source_file: SlintStringSlice,
    pub line_number: u32,
    pub column_number: u32,
}

/// Heap-allocated array of `SlintDiagnostic` entries returned to Odin.
#[repr(C)]
pub struct SlintDiagnosticList {
    pub items: *mut SlintDiagnostic,
    pub count: usize,
    pub capacity: usize,
}

impl SlintDiagnosticList {
    pub fn empty() -> Self {
        Self {
            items: std::ptr::null_mut(),
            count: 0,
            capacity: 0,
        }
    }

    pub fn from_vec(mut diagnostics: Vec<SlintDiagnostic>) -> Self {
        if diagnostics.is_empty() {
            return Self::empty();
        }
        let items = diagnostics.as_mut_ptr();
        let count = diagnostics.len();
        let capacity = diagnostics.capacity();
        std::mem::forget(diagnostics);
        Self {
            items,
            count,
            capacity,
        }
    }
}

/// Frees a `SlintDiagnosticList` and all nested `SlintStringSlice` allocations.
#[no_mangle]
pub extern "C" fn slint_diagnostics_free(diagnostic_list: SlintDiagnosticList) {
    if !diagnostic_list.items.is_null() && diagnostic_list.capacity > 0 {
        unsafe {
            let entries = Vec::from_raw_parts(
                diagnostic_list.items,
                diagnostic_list.count,
                diagnostic_list.capacity,
            );
            for entry in entries {
                slint_string_free(entry.message);
                slint_string_free(entry.source_file);
            }
        }
    }
}
