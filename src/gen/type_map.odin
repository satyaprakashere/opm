package gen

import "core:strings"

ODIN_KEYWORDS := []string{
	"as", "auto_cast", "bit_set", "break", "case", "cast", "context", "continue",
	"defer", "distinct", "do", "dynamic", "else", "enum", "fallthrough", "for",
	"foreign", "if", "import", "in", "map", "matrix", "not_in", "or_else", "or_return",
	"package", "proc", "return", "struct", "switch", "transmute", "typeid", "union",
	"using", "when", "where",
}

sanitize_ident :: proc(ident: string, prefix_strip := "", allocator := context.allocator) -> string {
	name := ident
	if prefix_strip != "" && strings.has_prefix(name, prefix_strip) {
		name = strings.trim_prefix(name, prefix_strip)
	}

	for kw in ODIN_KEYWORDS {
		if name == kw {
			return strings.concatenate({"_", name}, allocator)
		}
	}
	return strings.clone(name, allocator)
}

c_type_to_odin :: proc(c_type: string, allocator := context.allocator) -> string {
	raw := strings.trim_space(c_type)

	// Clean out const and volatile qualifiers
	s := strings.remove_all(raw, "const ", context.temp_allocator) or_else raw
	s = strings.remove_all(s, " volatile", context.temp_allocator) or_else s
	s = strings.remove_all(s, "struct ", context.temp_allocator) or_else s
	s = strings.remove_all(s, "enum ", context.temp_allocator) or_else s
	s = strings.remove_all(s, "union ", context.temp_allocator) or_else s
	s = strings.trim_space(s)

	// Special pointer types
	if s == "void *" || s == "void*" do return strings.clone("rawptr", allocator)
	if s == "char *" || s == "char*" do return strings.clone("cstring", allocator)
	if s == "char **" || s == "char**" do return strings.clone("[^]cstring", allocator)
	if s == "unsigned char *" || s == "unsigned char*" do return strings.clone("[^]u8", allocator)
	if s == "uint8_t *" || s == "uint8_t*" do return strings.clone("[^]u8", allocator)

	// Primitives
	switch s {
	case "void":               return strings.clone("", allocator)
	case "int":                return strings.clone("c.int", allocator)
	case "unsigned int", "uint": return strings.clone("c.uint", allocator)
	case "short":              return strings.clone("c.short", allocator)
	case "unsigned short":     return strings.clone("c.ushort", allocator)
	case "long":               return strings.clone("c.long", allocator)
	case "unsigned long":      return strings.clone("c.ulong", allocator)
	case "long long":          return strings.clone("i64", allocator)
	case "unsigned long long": return strings.clone("u64", allocator)
	case "char":               return strings.clone("c.char", allocator)
	case "signed char":        return strings.clone("i8", allocator)
	case "unsigned char":      return strings.clone("u8", allocator)
	case "float":              return strings.clone("f32", allocator)
	case "double":             return strings.clone("f64", allocator)
	case "bool", "_Bool":      return strings.clone("bool", allocator)
	case "size_t":             return strings.clone("uint", allocator)
	case "ssize_t":            return strings.clone("int", allocator)
	case "intptr_t":           return strings.clone("int", allocator)
	case "uintptr_t":          return strings.clone("uint", allocator)
	case "int8_t":             return strings.clone("i8", allocator)
	case "uint8_t":            return strings.clone("u8", allocator)
	case "int16_t":            return strings.clone("i16", allocator)
	case "uint16_t":           return strings.clone("u16", allocator)
	case "int32_t":            return strings.clone("i32", allocator)
	case "uint32_t":           return strings.clone("u32", allocator)
	case "int64_t":            return strings.clone("i64", allocator)
	case "uint64_t":           return strings.clone("u64", allocator)
	}

	// Pointers to types: e.g. "MyStruct *"
	if strings.has_suffix(s, "*") {
		inner := strings.trim_space(s[:len(s)-1])
		inner_odin := c_type_to_odin(inner, context.temp_allocator)
		if inner_odin == "" {
			return strings.clone("rawptr", allocator)
		}
		return strings.concatenate({"^", inner_odin}, allocator)
	}

	return strings.clone(s, allocator)
}
