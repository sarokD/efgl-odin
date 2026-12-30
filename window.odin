// Copyright 2026 SarokD
// SPDX-License-Identifier: MIT
package efgl
import "vendor:glfw"
import "base:runtime"
import gl "vendor:OpenGL"
import "core:strings"
import "core:log"

Window_Flags :: enum {
	Resizable, VSync, Fullscreen
}

// Get an error and print it alongside msg
@(private) log_glfw_error :: proc(msg: string) {
	description, code := glfw.GetError()
	log.errorf("%v: (%v) %v", msg, code, description)
}

// Initialize openGL context, open and set up window for drawing.
open_window :: proc(width, height: i32, title: string, flags := bit_set[Window_Flags]{.VSync}, allocator := context.allocator) -> bool {
	if !glfw.Init() {
		log_glfw_error("Failed to initialize GLFW")
		return false
	}

	glfw.WindowHint(glfw.CONTEXT_VERSION_MAJOR, 3)
	glfw.WindowHint(glfw.CONTEXT_VERSION_MINOR, 3)
	glfw.WindowHint(glfw.OPENGL_PROFILE, glfw.OPENGL_CORE_PROFILE)
	when ODIN_OS == .Darwin {
		glfw.WindowHint(glfw.OPENGL_FORWARD_COMPAT, true) // Required on apple devices
	}
	if .Resizable not_in flags {
		if .Fullscreen in flags {
			log.errorf("A fullscreen window must be resizable")
			return false
		}
		glfw.WindowHint(glfw.RESIZABLE, false)
	}
	
	ctitle, c_err := strings.clone_to_cstring(title, context.temp_allocator) // GLFW requires a cstring
	if c_err != .None {
		log.errorf("Failed to convert window title %v to cstring: %v", title, c_err)
		return false
	}
	
	// Places the window fullscreen on the primary monitor if specified
	ctx.window = glfw.CreateWindow(width, height, ctitle, .Fullscreen in flags ? glfw.GetPrimaryMonitor() : nil, nil)
	if ctx.window == nil {
		log_glfw_error("Failed to create GLFW window")
		return false
	}

	glfw.MakeContextCurrent(ctx.window)
	gl.load_up_to(3, 3, glfw.gl_set_proc_address)

	// set resize callback
	if .Resizable in flags {
		glfw.SetFramebufferSizeCallback(ctx.window, proc "c"(window: glfw.WindowHandle, new_width, new_height: i32) {
			context = runtime.default_context()
			gl.Viewport(0, 0, new_width, new_height)
			update_proj_matrix(new_width, new_height)
		})
	}
	if .VSync in flags do glfw.SwapInterval(1)
	
	ok := init_context(width, height)
	if !ok{
		log.errorf("Failed to initialize context")
		return false
	}

	// Set input callbacks
	glfw.SetKeyCallback(ctx.window, key_cb)
	glfw.SetMouseButtonCallback(ctx.window, mouse_button_cb)
	glfw.SetCursorPosCallback(ctx.window, cursor_pos_cb)
	glfw.SetScrollCallback(ctx.window, mouse_scroll_cb)

	// Enable blending for semi-transparent fragments
	gl.Enable(gl.BLEND)
	gl.BlendFunc(gl.SRC_ALPHA, gl.ONE_MINUS_SRC_ALPHA)
	
	return true
}

// Close window and destroy openGL context.
close_window :: proc() {
	destroy_context()
	glfw.DestroyWindow(ctx.window)
	glfw.Terminate()
}

// Do final draw call and swap buffers. To be called on the end of every frame.
finish_drawing :: proc() {
	draw_batch()
	glfw.SwapBuffers(ctx.window)
}

// Checks if the window should close.
window_should_close :: proc() -> bool {
	return bool(glfw.WindowShouldClose(ctx.window))
}

// Fill out the window with a solid color.
clear_window :: proc(color: Color) {
	// openGL uses [0.0;1.0] colors instead of [0,255] so we convert them here
	gl.ClearColor(f32(color.r)/255,f32(color.g)/255,f32(color.b)/255,f32(color.a)/255)
	gl.Clear(gl.COLOR_BUFFER_BIT)
}

// Return the window size in pixels.
get_window_size :: proc() -> [2]f32 {
	size := [2]i32{glfw.GetWindowSize(ctx.window)}
	return {f32(size.x), f32(size.y)}
}

// Get the time since the last frame. Useful for moving independent of frame rate.
get_delta_time :: proc() -> f32 {
	current := f32(glfw.GetTime())
	ctx.dt = current - ctx.lf
	ctx.lf = current

	return ctx.dt
}