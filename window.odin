// Copyright sarokd 2026
//  This file is part of EFGL.
// 
// EFGL is free software: you can redistribute it and/or modify it under the terms of the GNU Lesser General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
// 
// EFGL is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU Lesser General Public License for more details.
// 
// You should have received a copy of the GNU Lesser General Public License along with EFGL. If not, see <https://www.gnu.org/licenses/>. 
package efgl
import "vendor:glfw"
import gl "vendor:OpenGL"
import "core:strings"
import "core:fmt"
import "base:runtime"

@(private) window: glfw.WindowHandle

Window_Flags :: enum {
	Resizable, VSync,
}

open_window :: proc(width, height: i32, title: string, flags := bit_set[Window_Flags]{.VSync}) -> bool {
	glfw.SetErrorCallback(proc "c" (code: i32, err: cstring) {
		context = runtime.default_context()
		fmt.eprintfln("EFGl: glfw error(%v): %v", code, err)
	})
	if !glfw.Init() do return false

	glfw.WindowHint(glfw.CONTEXT_VERSION_MAJOR, 3)
	glfw.WindowHint(glfw.CONTEXT_VERSION_MINOR, 3)
	glfw.WindowHint(glfw.OPENGL_PROFILE, glfw.OPENGL_CORE_PROFILE)
	when ODIN_OS == .Darwin do glfw.WindowHint(glfw.OPENGL_FORWARD_COMPAT, true)
	if .Resizable not_in flags do glfw.WindowHint(glfw.RESIZABLE, false)
	
	ctitle := strings.clone_to_cstring(title, context.temp_allocator)
	window = glfw.CreateWindow(width, height, ctitle, nil, nil)
	if window == nil do return false

	glfw.MakeContextCurrent(window)
	gl.load_up_to(3, 3, glfw.gl_set_proc_address)

	if .Resizable in flags {
		glfw.SetFramebufferSizeCallback(window, proc "c"(window: glfw.WindowHandle, width, height: i32) {
			gl.Viewport(0, 0, width, height)
		})
	}
	if .VSync in flags do glfw.SwapInterval(1)

	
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

get_window_size :: proc() -> (width, height: i32) {
	return glfw.GetWindowSize(window)
}