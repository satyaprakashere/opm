use std::ffi::c_void;
use std::rc::Rc;

use slint::{Model, ModelRc, VecModel};
use slint_interpreter::{Brush, Color, SharedString, Struct, Value};

use crate::model_bridge::SlintVecModelHandle;
use crate::string_types::{borrowed_str_from_parts, slint_string_free, SlintStringSlice};

/// Discriminant for `SlintValue`.
#[repr(C)]
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum SlintValueKind {
    Void = 0,
    Bool = 1,
    Number = 2,
    String = 3,
    Color = 4,
    Struct = 5,
    Array = 6,
    Model = 7,
}

/// RGBA8 color representation across the FFI boundary.
#[repr(C)]
#[derive(Clone, Copy, Debug, Default)]
pub struct SlintColor {
    pub red: u8,
    pub green: u8,
    pub blue: u8,
    pub alpha: u8,
}

/// Key-value pair for `SlintValueKind::Struct`.
#[repr(C)]
pub struct SlintStructField {
    pub field_name: SlintStringSlice,
    pub field_value: SlintValue,
}

/// Flat `#[repr(C)]` tagged value transferred between Slint and Odin.
#[repr(C)]
pub struct SlintValue {
    pub kind: SlintValueKind,
    pub bool_value: bool,
    pub number_value: f64,
    pub string_value: SlintStringSlice,
    pub color_value: SlintColor,
    pub struct_fields: *mut SlintStructField,
    pub struct_field_count: usize,
    pub struct_field_capacity: usize,
    pub array_items: *mut SlintValue,
    pub array_item_count: usize,
    pub array_item_capacity: usize,
    pub model_handle: *mut SlintVecModelHandle,
}

impl SlintValue {
    pub fn void() -> Self {
        Self {
            kind: SlintValueKind::Void,
            bool_value: false,
            number_value: 0.0,
            string_value: SlintStringSlice::empty(),
            color_value: SlintColor::default(),
            struct_fields: std::ptr::null_mut(),
            struct_field_count: 0,
            struct_field_capacity: 0,
            array_items: std::ptr::null_mut(),
            array_item_count: 0,
            array_item_capacity: 0,
            model_handle: std::ptr::null_mut(),
        }
    }

    pub fn from_bool(value: bool) -> Self {
        let mut result = Self::void();
        result.kind = SlintValueKind::Bool;
        result.bool_value = value;
        result
    }

    pub fn from_number(value: f64) -> Self {
        let mut result = Self::void();
        result.kind = SlintValueKind::Number;
        result.number_value = value;
        result
    }

    pub fn from_str(text: &str) -> Self {
        let mut result = Self::void();
        result.kind = SlintValueKind::String;
        result.string_value = SlintStringSlice::from_str(text);
        result
    }

    pub fn from_color(color: SlintColor) -> Self {
        let mut result = Self::void();
        result.kind = SlintValueKind::Color;
        result.color_value = color;
        result
    }
}

/// Converts a `slint_interpreter::Value` into an owned `SlintValue` for Odin.
pub fn to_c_value(interpreter_value: &Value) -> SlintValue {
    match interpreter_value {
        Value::Void => SlintValue::void(),
        Value::Bool(boolean) => SlintValue::from_bool(*boolean),
        Value::Number(number) => SlintValue::from_number(*number),
        Value::String(shared_string) => SlintValue::from_str(shared_string.as_str()),
        Value::Brush(brush) => {
            let color = brush.color();
            SlintValue::from_color(SlintColor {
                red: color.red(),
                green: color.green(),
                blue: color.blue(),
                alpha: color.alpha(),
            })
        }
        Value::Struct(struct_value) => {
            let mut fields = Vec::new();
            for (field_name, field_val) in struct_value.iter() {
                fields.push(SlintStructField {
                    field_name: SlintStringSlice::from_str(field_name),
                    field_value: to_c_value(field_val),
                });
            }
            let mut result = SlintValue::void();
            result.kind = SlintValueKind::Struct;
            if !fields.is_empty() {
                result.struct_fields = fields.as_mut_ptr();
                result.struct_field_count = fields.len();
                result.struct_field_capacity = fields.capacity();
                std::mem::forget(fields);
            }
            result
        }
        Value::Model(model_rc) => {
            let row_count = model_rc.row_count();
            let mut items = Vec::with_capacity(row_count);
            for row_index in 0..row_count {
                if let Some(row_value) = model_rc.row_data(row_index) {
                    items.push(to_c_value(&row_value));
                }
            }
            let mut result = SlintValue::void();
            result.kind = SlintValueKind::Array;
            if !items.is_empty() {
                result.array_items = items.as_mut_ptr();
                result.array_item_count = items.len();
                result.array_item_capacity = items.capacity();
                std::mem::forget(items);
            }
            result
        }
        _ => SlintValue::void(),
    }
}

/// Converts a borrowed `SlintValue` from Odin into a `slint_interpreter::Value`.
pub unsafe fn from_c_value(c_value: &SlintValue) -> Result<Value, String> {
    match c_value.kind {
        SlintValueKind::Void => Ok(Value::Void),
        SlintValueKind::Bool => Ok(Value::Bool(c_value.bool_value)),
        SlintValueKind::Number => Ok(Value::Number(c_value.number_value)),
        SlintValueKind::String => {
            let text = borrowed_str_from_parts(
                c_value.string_value.data_pointer,
                c_value.string_value.byte_length,
            )
            .map_err(|err| err.to_string())?;
            Ok(Value::String(SharedString::from(text)))
        }
        SlintValueKind::Color => {
            let color = Color::from_argb_u8(
                c_value.color_value.alpha,
                c_value.color_value.red,
                c_value.color_value.green,
                c_value.color_value.blue,
            );
            Ok(Value::Brush(Brush::SolidColor(color)))
        }
        SlintValueKind::Struct => {
            let mut slint_struct = Struct::default();
            if !c_value.struct_fields.is_null() && c_value.struct_field_count > 0 {
                let fields =
                    std::slice::from_raw_parts(c_value.struct_fields, c_value.struct_field_count);
                for field in fields {
                    let key = borrowed_str_from_parts(
                        field.field_name.data_pointer,
                        field.field_name.byte_length,
                    )
                    .map_err(|err| err.to_string())?;
                    let converted_value = from_c_value(&field.field_value)?;
                    slint_struct.set_field(key.to_string(), converted_value);
                }
            }
            Ok(Value::Struct(slint_struct))
        }
        SlintValueKind::Array => {
            let mut vec_items = Vec::with_capacity(c_value.array_item_count);
            if !c_value.array_items.is_null() && c_value.array_item_count > 0 {
                let raw_items =
                    std::slice::from_raw_parts(c_value.array_items, c_value.array_item_count);
                for item in raw_items {
                    vec_items.push(from_c_value(item)?);
                }
            }
            let model: Rc<VecModel<Value>> = Rc::new(VecModel::from(vec_items));
            Ok(Value::Model(ModelRc::from(model)))
        }
        SlintValueKind::Model => {
            if c_value.model_handle.is_null() {
                return Err("Null SlintVecModelHandle in SlintValueKind::Model".to_string());
            }
            let handle = &*c_value.model_handle;
            Ok(Value::Model(ModelRc::from(handle.inner.clone())))
        }
    }
}

/// Frees any Rust-owned heap allocations inside a `SlintValue`.
#[no_mangle]
pub extern "C" fn slint_value_free(value_to_free: SlintValue) {
    match value_to_free.kind {
        SlintValueKind::String => {
            slint_string_free(value_to_free.string_value);
        }
        SlintValueKind::Struct => {
            if !value_to_free.struct_fields.is_null() && value_to_free.struct_field_capacity > 0 {
                unsafe {
                    let fields = Vec::from_raw_parts(
                        value_to_free.struct_fields,
                        value_to_free.struct_field_count,
                        value_to_free.struct_field_capacity,
                    );
                    for field in fields {
                        slint_string_free(field.field_name);
                        slint_value_free(field.field_value);
                    }
                }
            }
        }
        SlintValueKind::Array => {
            if !value_to_free.array_items.is_null() && value_to_free.array_item_capacity > 0 {
                unsafe {
                    let items = Vec::from_raw_parts(
                        value_to_free.array_items,
                        value_to_free.array_item_count,
                        value_to_free.array_item_capacity,
                    );
                    for item in items {
                        slint_value_free(item);
                    }
                }
            }
        }
        _ => {}
    }
}

/// Constructs a `SlintValue` holding a boolean.
#[no_mangle]
pub extern "C" fn slint_value_new_bool(value: bool) -> SlintValue {
    SlintValue::from_bool(value)
}

/// Constructs a `SlintValue` holding a 64-bit floating-point number.
#[no_mangle]
pub extern "C" fn slint_value_new_number(value: f64) -> SlintValue {
    SlintValue::from_number(value)
}

/// Constructs a `SlintValue` holding a Rust-allocated UTF-8 string copy.
#[no_mangle]
pub extern "C" fn slint_value_new_string(
    data_pointer: *const u8,
    byte_length: usize,
) -> SlintValue {
    let borrowed = unsafe { borrowed_str_from_parts(data_pointer, byte_length) };
    match borrowed {
        Ok(text) => SlintValue::from_str(text),
        Err(_) => SlintValue::void(),
    }
}

/// Constructs a `SlintValue` holding an RGBA8 color.
#[no_mangle]
pub extern "C" fn slint_value_new_color(red: u8, green: u8, blue: u8, alpha: u8) -> SlintValue {
    SlintValue::from_color(SlintColor {
        red,
        green,
        blue,
        alpha,
    })
}

/// Callback signature invoked by Slint and implemented in Odin.
pub type SlintCallbackProc = Option<
    extern "C" fn(
        arguments: *const SlintValue,
        argument_count: usize,
        user_data: *mut c_void,
        out_return_value: *mut SlintValue,
    ),
>;

/// Optional destructor invoked when a registered callback's user data is dropped.
pub type SlintUserDataDestructor = Option<extern "C" fn(user_data: *mut c_void)>;

/// Callback signature for `slint_invoke_from_event_loop`.
pub type SlintEventLoopCallback = Option<extern "C" fn(user_data: *mut c_void)>;
