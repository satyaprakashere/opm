package gen

Generator_Options :: struct {
	headers:          [dynamic]string,
	include_dirs:     [dynamic]string,
	lib_name:         string,
	package_name:     string,
	prefix_strip:     string,
	output_dir:       string,
	extra_clang_args: [dynamic]string,
}

destroy_options :: proc(opts: ^Generator_Options) {
	for h in opts.headers do delete(h)
	delete(opts.headers)
	for inc in opts.include_dirs do delete(inc)
	delete(opts.include_dirs)
	for arg in opts.extra_clang_args do delete(arg)
	delete(opts.extra_clang_args)
}
