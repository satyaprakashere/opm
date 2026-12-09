use std::rc::Rc;

use slint::{Model, VecModel};
use slint_interpreter::Value;

use crate::error_handling::{clear_last_error, execute_ffi_boundary, set_last_error};
use crate::value_bridge::{from_c_value, to_c_value, SlintValue, SlintValueKind};

/// Opaque handle wrapping `Rc<VecModel<Value>>` for dynamic list/repeater models.
pub struct SlintVecModelHandle {
    pub inner: Rc<VecModel<Value>>,
}

#[no_mangle]
pub extern "C" fn slint_vec_model_new() -> *mut SlintVecModelHandle {
    execute_ffi_boundary(std::ptr::null_mut(), || {
        Box::into_raw(Box::new(SlintVecModelHandle {
            inner: Rc::new(VecModel::default()),
        }))
    })
}

#[no_mangle]
pub extern "C" fn slint_vec_model_free(model_handle: *mut SlintVecModelHandle) {
    if !model_handle.is_null() {
        unsafe {
            let _ = Box::from_raw(model_handle);
        }
    }
}

#[no_mangle]
pub extern "C" fn slint_vec_model_push(
    model_handle: *const SlintVecModelHandle,
    value_pointer: *const SlintValue,
) -> bool {
    execute_ffi_boundary(false, || {
        clear_last_error();
        if model_handle.is_null() || value_pointer.is_null() {
            set_last_error("Null SlintVecModelHandle or SlintValue");
            return false;
        }
        let val = match unsafe { from_c_value(&*value_pointer) } {
            Ok(v) => v,
            Err(err) => {
                set_last_error(err);
                return false;
            }
        };
        let handle = unsafe { &*model_handle };
        handle.inner.push(val);
        true
    })
}

#[no_mangle]
pub extern "C" fn slint_vec_model_set_row_data(
    model_handle: *const SlintVecModelHandle,
    row_index: usize,
    value_pointer: *const SlintValue,
) -> bool {
    execute_ffi_boundary(false, || {
        clear_last_error();
        if model_handle.is_null() || value_pointer.is_null() {
            set_last_error("Null SlintVecModelHandle or SlintValue");
            return false;
        }
        let val = match unsafe { from_c_value(&*value_pointer) } {
            Ok(v) => v,
            Err(err) => {
                set_last_error(err);
                return false;
            }
        };
        let handle = unsafe { &*model_handle };
        handle.inner.set_row_data(row_index, val);
        true
    })
}

#[no_mangle]
pub extern "C" fn slint_vec_model_remove(
    model_handle: *const SlintVecModelHandle,
    row_index: usize,
) -> bool {
    execute_ffi_boundary(false, || {
        clear_last_error();
        if model_handle.is_null() {
            set_last_error("Null SlintVecModelHandle");
            return false;
        }
        let handle = unsafe { &*model_handle };
        if row_index >= handle.inner.row_count() {
            set_last_error("Row index out of bounds");
            return false;
        }
        handle.inner.remove(row_index);
        true
    })
}

#[no_mangle]
pub extern "C" fn slint_vec_model_row_count(model_handle: *const SlintVecModelHandle) -> usize {
    execute_ffi_boundary(0, || {
        if model_handle.is_null() {
            return 0;
        }
        let handle = unsafe { &*model_handle };
        handle.inner.row_count()
    })
}

#[no_mangle]
pub extern "C" fn slint_vec_model_row_data(
    model_handle: *const SlintVecModelHandle,
    row_index: usize,
    out_value: *mut SlintValue,
) -> bool {
    execute_ffi_boundary(false, || {
        if model_handle.is_null() || out_value.is_null() {
            return false;
        }
        let handle = unsafe { &*model_handle };
        match handle.inner.row_data(row_index) {
            Some(val) => {
                unsafe { *out_value = to_c_value(&val) };
                true
            }
            None => false,
        }
    })
}

/// Wraps a `SlintVecModelHandle` in a `SlintValue` (non-owning reference to the model handle).
#[no_mangle]
pub extern "C" fn slint_vec_model_as_value(
    model_handle: *mut SlintVecModelHandle,
) -> SlintValue {
    let mut result = SlintValue::void();
    result.kind = SlintValueKind::Model;
    result.model_handle = model_handle;
    result
}
