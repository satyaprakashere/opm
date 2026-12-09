use std::ffi::c_void;

use slint_interpreter::{ComponentHandle, ComponentInstance, Weak};

use crate::compiler_bridge::SlintDefinitionHandle;
use crate::error_handling::{clear_last_error, execute_ffi_boundary, set_last_error};
use crate::string_types::borrowed_str_from_parts;
use crate::value_bridge::{
    from_c_value, slint_value_free, to_c_value, SlintCallbackProc, SlintUserDataDestructor,
    SlintValue,
};

/// Opaque handle wrapping `slint_interpreter::ComponentInstance`.
pub struct SlintInstanceHandle {
    pub inner: ComponentInstance,
}

/// Thread-safe weak reference handle wrapping `slint_interpreter::Weak<ComponentInstance>`.
pub struct SlintWeakInstanceHandle {
    pub inner: Weak<ComponentInstance>,
}

struct UserDataGuard {
    user_data: *mut c_void,
    destructor: SlintUserDataDestructor,
}

impl Drop for UserDataGuard {
    fn drop(&mut self) {
        if let Some(destroy_proc) = self.destructor {
            destroy_proc(self.user_data);
        }
    }
}

// Note: ComponentInstance callbacks are invoked on the Slint UI thread.
unsafe impl Send for UserDataGuard {}
unsafe impl Sync for UserDataGuard {}

#[no_mangle]
pub extern "C" fn slint_definition_create(
    definition_handle: *const SlintDefinitionHandle,
) -> *mut SlintInstanceHandle {
    execute_ffi_boundary(std::ptr::null_mut(), || {
        clear_last_error();
        if definition_handle.is_null() {
            set_last_error("Null SlintDefinitionHandle");
            return std::ptr::null_mut();
        }
        let handle = unsafe { &*definition_handle };
        match handle.inner.create() {
            Ok(instance) => Box::into_raw(Box::new(SlintInstanceHandle { inner: instance })),
            Err(err) => {
                set_last_error(format!("Failed to create ComponentInstance: {err}"));
                std::ptr::null_mut()
            }
        }
    })
}

#[no_mangle]
pub extern "C" fn slint_instance_free(instance_handle: *mut SlintInstanceHandle) {
    if !instance_handle.is_null() {
        unsafe {
            let _ = Box::from_raw(instance_handle);
        }
    }
}

#[no_mangle]
pub extern "C" fn slint_instance_show(instance_handle: *const SlintInstanceHandle) -> bool {
    execute_ffi_boundary(false, || {
        clear_last_error();
        if instance_handle.is_null() {
            set_last_error("Null SlintInstanceHandle");
            return false;
        }
        let handle = unsafe { &*instance_handle };
        match handle.inner.show() {
            Ok(()) => true,
            Err(err) => {
                set_last_error(format!("Failed to show window: {err}"));
                false
            }
        }
    })
}

#[no_mangle]
pub extern "C" fn slint_instance_hide(instance_handle: *const SlintInstanceHandle) -> bool {
    execute_ffi_boundary(false, || {
        clear_last_error();
        if instance_handle.is_null() {
            set_last_error("Null SlintInstanceHandle");
            return false;
        }
        let handle = unsafe { &*instance_handle };
        match handle.inner.hide() {
            Ok(()) => true,
            Err(err) => {
                set_last_error(format!("Failed to hide window: {err}"));
                false
            }
        }
    })
}

#[no_mangle]
pub extern "C" fn slint_instance_run(instance_handle: *const SlintInstanceHandle) -> bool {
    execute_ffi_boundary(false, || {
        clear_last_error();
        if instance_handle.is_null() {
            set_last_error("Null SlintInstanceHandle");
            return false;
        }
        let handle = unsafe { &*instance_handle };
        match handle.inner.run() {
            Ok(()) => true,
            Err(err) => {
                set_last_error(format!("Slint event loop error: {err}"));
                false
            }
        }
    })
}

#[no_mangle]
pub extern "C" fn slint_instance_weak(
    instance_handle: *const SlintInstanceHandle,
) -> *mut SlintWeakInstanceHandle {
    execute_ffi_boundary(std::ptr::null_mut(), || {
        if instance_handle.is_null() {
            return std::ptr::null_mut();
        }
        let handle = unsafe { &*instance_handle };
        Box::into_raw(Box::new(SlintWeakInstanceHandle {
            inner: handle.inner.as_weak(),
        }))
    })
}

#[no_mangle]
pub extern "C" fn slint_weak_free(weak_handle: *mut SlintWeakInstanceHandle) {
    if !weak_handle.is_null() {
        unsafe {
            let _ = Box::from_raw(weak_handle);
        }
    }
}

#[no_mangle]
pub extern "C" fn slint_weak_upgrade(
    weak_handle: *const SlintWeakInstanceHandle,
) -> *mut SlintInstanceHandle {
    execute_ffi_boundary(std::ptr::null_mut(), || {
        if weak_handle.is_null() {
            return std::ptr::null_mut();
        }
        let handle = unsafe { &*weak_handle };
        match handle.inner.upgrade() {
            Some(instance) => Box::into_raw(Box::new(SlintInstanceHandle { inner: instance })),
            None => std::ptr::null_mut(),
        }
    })
}

#[no_mangle]
pub extern "C" fn slint_instance_get_property(
    instance_handle: *const SlintInstanceHandle,
    name_pointer: *const u8,
    name_length: usize,
    out_value: *mut SlintValue,
) -> bool {
    execute_ffi_boundary(false, || {
        clear_last_error();
        if instance_handle.is_null() || out_value.is_null() {
            set_last_error("Null handle or output pointer");
            return false;
        }
        let property_name = match unsafe { borrowed_str_from_parts(name_pointer, name_length) } {
            Ok(s) => s,
            Err(err) => {
                set_last_error(err);
                return false;
            }
        };
        let handle = unsafe { &*instance_handle };
        match handle.inner.get_property(property_name) {
            Ok(val) => {
                unsafe { *out_value = to_c_value(&val) };
                true
            }
            Err(err) => {
                set_last_error(format!("get_property('{property_name}') failed: {err}"));
                false
            }
        }
    })
}

#[no_mangle]
pub extern "C" fn slint_instance_set_property(
    instance_handle: *const SlintInstanceHandle,
    name_pointer: *const u8,
    name_length: usize,
    value_pointer: *const SlintValue,
) -> bool {
    execute_ffi_boundary(false, || {
        clear_last_error();
        if instance_handle.is_null() || value_pointer.is_null() {
            set_last_error("Null handle or value pointer");
            return false;
        }
        let property_name = match unsafe { borrowed_str_from_parts(name_pointer, name_length) } {
            Ok(s) => s,
            Err(err) => {
                set_last_error(err);
                return false;
            }
        };
        let slint_val = match unsafe { from_c_value(&*value_pointer) } {
            Ok(v) => v,
            Err(err) => {
                set_last_error(err);
                return false;
            }
        };
        let handle = unsafe { &*instance_handle };
        match handle.inner.set_property(property_name, slint_val) {
            Ok(()) => true,
            Err(err) => {
                set_last_error(format!("set_property('{property_name}') failed: {err}"));
                false
            }
        }
    })
}

#[no_mangle]
pub extern "C" fn slint_instance_get_global_property(
    instance_handle: *const SlintInstanceHandle,
    global_pointer: *const u8,
    global_length: usize,
    name_pointer: *const u8,
    name_length: usize,
    out_value: *mut SlintValue,
) -> bool {
    execute_ffi_boundary(false, || {
        clear_last_error();
        if instance_handle.is_null() || out_value.is_null() {
            set_last_error("Null handle or output pointer");
            return false;
        }
        let global_name = match unsafe { borrowed_str_from_parts(global_pointer, global_length) } {
            Ok(s) => s,
            Err(err) => {
                set_last_error(err);
                return false;
            }
        };
        let property_name = match unsafe { borrowed_str_from_parts(name_pointer, name_length) } {
            Ok(s) => s,
            Err(err) => {
                set_last_error(err);
                return false;
            }
        };
        let handle = unsafe { &*instance_handle };
        match handle
            .inner
            .get_global_property(global_name, property_name)
        {
            Ok(val) => {
                unsafe { *out_value = to_c_value(&val) };
                true
            }
            Err(err) => {
                set_last_error(format!(
                    "get_global_property('{global_name}.{property_name}') failed: {err}"
                ));
                false
            }
        }
    })
}

#[no_mangle]
pub extern "C" fn slint_instance_set_global_property(
    instance_handle: *const SlintInstanceHandle,
    global_pointer: *const u8,
    global_length: usize,
    name_pointer: *const u8,
    name_length: usize,
    value_pointer: *const SlintValue,
) -> bool {
    execute_ffi_boundary(false, || {
        clear_last_error();
        if instance_handle.is_null() || value_pointer.is_null() {
            set_last_error("Null handle or value pointer");
            return false;
        }
        let global_name = match unsafe { borrowed_str_from_parts(global_pointer, global_length) } {
            Ok(s) => s,
            Err(err) => {
                set_last_error(err);
                return false;
            }
        };
        let property_name = match unsafe { borrowed_str_from_parts(name_pointer, name_length) } {
            Ok(s) => s,
            Err(err) => {
                set_last_error(err);
                return false;
            }
        };
        let slint_val = match unsafe { from_c_value(&*value_pointer) } {
            Ok(v) => v,
            Err(err) => {
                set_last_error(err);
                return false;
            }
        };
        let handle = unsafe { &*instance_handle };
        match handle
            .inner
            .set_global_property(global_name, property_name, slint_val)
        {
            Ok(()) => true,
            Err(err) => {
                set_last_error(format!(
                    "set_global_property('{global_name}.{property_name}') failed: {err}"
                ));
                false
            }
        }
    })
}

#[no_mangle]
pub extern "C" fn slint_instance_invoke_callback(
    instance_handle: *const SlintInstanceHandle,
    name_pointer: *const u8,
    name_length: usize,
    arguments: *const SlintValue,
    argument_count: usize,
    out_return_value: *mut SlintValue,
) -> bool {
    execute_ffi_boundary(false, || {
        clear_last_error();
        if instance_handle.is_null() {
            set_last_error("Null SlintInstanceHandle");
            return false;
        }
        let callback_name = match unsafe { borrowed_str_from_parts(name_pointer, name_length) } {
            Ok(s) => s,
            Err(err) => {
                set_last_error(err);
                return false;
            }
        };
        let mut converted_args = Vec::with_capacity(argument_count);
        if !arguments.is_null() && argument_count > 0 {
            let raw_args = unsafe { std::slice::from_raw_parts(arguments, argument_count) };
            for arg in raw_args {
                match unsafe { from_c_value(arg) } {
                    Ok(v) => converted_args.push(v),
                    Err(err) => {
                        set_last_error(err);
                        return false;
                    }
                }
            }
        }
        let handle = unsafe { &*instance_handle };
        match handle.inner.invoke(callback_name, &converted_args) {
            Ok(ret_val) => {
                if !out_return_value.is_null() {
                    unsafe { *out_return_value = to_c_value(&ret_val) };
                }
                true
            }
            Err(err) => {
                set_last_error(format!("invoke('{callback_name}') failed: {err}"));
                false
            }
        }
    })
}

#[no_mangle]
pub extern "C" fn slint_instance_set_callback(
    instance_handle: *const SlintInstanceHandle,
    name_pointer: *const u8,
    name_length: usize,
    callback_proc: SlintCallbackProc,
    user_data: *mut c_void,
    user_data_destructor: SlintUserDataDestructor,
) -> bool {
    execute_ffi_boundary(false, || {
        clear_last_error();
        if instance_handle.is_null() {
            set_last_error("Null SlintInstanceHandle");
            return false;
        }
        let Some(proc_fn) = callback_proc else {
            set_last_error("Null callback procedure");
            return false;
        };
        let callback_name = match unsafe { borrowed_str_from_parts(name_pointer, name_length) } {
            Ok(s) => s,
            Err(err) => {
                set_last_error(err);
                return false;
            }
        };
        let guard = UserDataGuard {
            user_data,
            destructor: user_data_destructor,
        };
        let handle = unsafe { &*instance_handle };
        let res = handle.inner.set_callback(callback_name, move |args| {
            let c_args: Vec<SlintValue> = args.iter().map(to_c_value).collect();
            let mut c_ret = SlintValue::void();
            proc_fn(
                c_args.as_ptr(),
                c_args.len(),
                guard.user_data,
                &mut c_ret,
            );
            for arg_val in c_args {
                slint_value_free(arg_val);
            }
            let rust_ret = unsafe { from_c_value(&c_ret) }.unwrap_or(slint_interpreter::Value::Void);
            slint_value_free(c_ret);
            rust_ret
        });
        match res {
            Ok(()) => true,
            Err(err) => {
                set_last_error(format!("set_callback('{callback_name}') failed: {err}"));
                false
            }
        }
    })
}

#[no_mangle]
pub extern "C" fn slint_instance_set_global_callback(
    instance_handle: *const SlintInstanceHandle,
    global_pointer: *const u8,
    global_length: usize,
    name_pointer: *const u8,
    name_length: usize,
    callback_proc: SlintCallbackProc,
    user_data: *mut c_void,
    user_data_destructor: SlintUserDataDestructor,
) -> bool {
    execute_ffi_boundary(false, || {
        clear_last_error();
        if instance_handle.is_null() {
            set_last_error("Null SlintInstanceHandle");
            return false;
        }
        let Some(proc_fn) = callback_proc else {
            set_last_error("Null callback procedure");
            return false;
        };
        let global_name = match unsafe { borrowed_str_from_parts(global_pointer, global_length) } {
            Ok(s) => s,
            Err(err) => {
                set_last_error(err);
                return false;
            }
        };
        let callback_name = match unsafe { borrowed_str_from_parts(name_pointer, name_length) } {
            Ok(s) => s,
            Err(err) => {
                set_last_error(err);
                return false;
            }
        };
        let guard = UserDataGuard {
            user_data,
            destructor: user_data_destructor,
        };
        let handle = unsafe { &*instance_handle };
        let res = handle
            .inner
            .set_global_callback(global_name, callback_name, move |args| {
                let c_args: Vec<SlintValue> = args.iter().map(to_c_value).collect();
                let mut c_ret = SlintValue::void();
                proc_fn(
                    c_args.as_ptr(),
                    c_args.len(),
                    guard.user_data,
                    &mut c_ret,
                );
                for arg_val in c_args {
                    slint_value_free(arg_val);
                }
                let rust_ret =
                    unsafe { from_c_value(&c_ret) }.unwrap_or(slint_interpreter::Value::Void);
                slint_value_free(c_ret);
                rust_ret
            });
        match res {
            Ok(()) => true,
            Err(err) => {
                set_last_error(format!(
                    "set_global_callback('{global_name}.{callback_name}') failed: {err}"
                ));
                false
            }
        }
    })
}
