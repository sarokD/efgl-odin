package efgl
import "vendor:glfw"
import gl "vendor:OpenGL"
import "core:strings"
import "core:fmt"
import "base:runtime"

@(private) window: glfw.WindowHandle

open_window :: proc(width, height: i32, title: string) -> bool {
	glfw.SetErrorCallback(proc "c" (code: i32, err: cstring) {
		context = runtime.default_context()
		fmt.eprintfln("EFGl: glfw error(%v): %v", code, err)
	})
	if !glfw.Init() do return false

	glfw.WindowHint(glfw.CONTEXT_VERSION_MAJOR, 3)
	glfw.WindowHint(glfw.CONTEXT_VERSION_MINOR, 3)
	glfw.WindowHint(glfw.OPENGL_PROFILE, glfw.OPENGL_CORE_PROFILE)
	glfw.WindowHint(glfw.RESIZABLE, false)
	when ODIN_OS == .Darwin do glfw.WindowHint(glfw.OPENGL_FORWARD_COMPAT, true)
	
	ctitle := strings.clone_to_cstring(title, context.temp_allocator)
	window = glfw.CreateWindow(width, height, ctitle, nil, nil)
	if window == nil do return false

	glfw.MakeContextCurrent(window)
	gl.load_up_to(3, 3, glfw.gl_set_proc_address)
	
	ok := init_backend(width, height)
	if !ok do fmt.eprintln("EFGL: Error: failed to init backend")
	
	return ok
}

close_window :: proc() {
	destroy_backend()
	glfw.DestroyWindow(window)
	glfw.Terminate()
}

handle_events :: proc() {
	glfw.PollEvents()
}

finish_drawing :: proc() {
	backend_draw()
	glfw.SwapBuffers(window)
}

window_should_close :: proc() -> bool {
	return bool(glfw.WindowShouldClose(window))
}

clear_window :: proc(color: Color) {
	gl.ClearColor(f32(color.r)/255,f32(color.g)/255,f32(color.b)/255,f32(color.a)/255)
	gl.Clear(gl.COLOR_BUFFER_BIT)
}