// Copyright 2026 SarokD
// SPDX-License-Identifier: MIT
package efgl
import "vendor:glfw"
import gl "vendor:OpenGL"
import "core:strings"
import "core:fmt"
import "base:runtime"

Window_Flags :: enum {
	Resizable, VSync,
}

Key :: enum {
    Space         = 32,
    Apostrophe    = 39,  /* ' */
    Comma         = 44,  /* , */
    Minus         = 45,  /* - */
    Period        = 46,  /* . */
    Slash         = 47,  /* / */
    Semicolon     = 59,  /* ; */
    Equal         = 61,  /* = */
    LeftBracket   = 91,  /* [ */
    Backslash     = 92,  /* \ */
    RightBracket  = 93,  /* ] */
    GraveAccent   = 96,  /* ` */
    World1        = 161, /* non-US #1 */
    World2        = 162, /* non-US #2 */

    Zero  = 48,
    One   = 49,
    Two   = 50,
    Three = 51,
    Four  = 52,
    Five  = 53,
    Six   = 54,
    Seven = 55,
    Eight = 56,
    Nine  = 57,

    A = 65,
    B = 66,
    C = 67,
    D = 68,
    E = 69,
    F = 70,
    G = 71,
    H = 72,
    I = 73,
    J = 74,
    K = 75,
    L = 76,
    M = 77,
    N = 78,
    O = 79,
    P = 80,
    Q = 81,
    R = 82,
    S = 83,
    T = 84,
    U = 85,
    V = 86,
    W = 87,
    X = 88,
    Y = 89,
    Z = 90,

    Escape      = 256,
    Enter       = 257,
    Tab         = 258,
    Backspace   = 259,
    Insert      = 260,
    Delete      = 261,
    Right       = 262,
    Left        = 263,
    Down        = 264,
    Up          = 265,
    PageUp      = 266,
    PageDown    = 267,
    Home        = 268,
    End         = 269,
    CapsLock    = 280,
    ScrollLock  = 281,
    NumLock     = 282,
    PrintScreen = 283,
    Pause       = 284,

    F1  = 290,
    F2  = 291,
    F3  = 292,
    F4  = 293,
    F5  = 294,
    F6  = 295,
    F7  = 296,
    F8  = 297,
    F9  = 298,
    F10 = 299,
    F11 = 300,
    F12 = 301,
    F13 = 302,
    F14 = 303,
    F15 = 304,
    F16 = 305,
    F17 = 306,
    F18 = 307,
    F19 = 308,
    F20 = 309,
    F21 = 310,
    F22 = 311,
    F23 = 312,
    F24 = 313,
    F25 = 314,

    KpZero  = 320,
    KpOne   = 321,
    KpTwo   = 322,
    KpThree = 323,
    KpFour  = 324,
    KpFive  = 325,
    KpSix   = 326,
    KpSeven = 327,
    KpEight = 328,
    KpNine  = 329,

    KpDecimal  = 330,
    KpDivide   = 331,
    KpMultiply = 332,
    KpSubtract = 333,
    KpAdd      = 334,
    KpEnter    = 335,
    KpEqual    = 336,

    LeftShift    = 340,
    LeftControl  = 341,
    LeftAlt      = 342,
    LeftSuper    = 343,
    RightShift   = 344,
    RightControl = 345,
    RightAlt     = 346,
    RightSuper   = 347,
    Menu         = 348,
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
	ctx.window = glfw.CreateWindow(width, height, ctitle, nil, nil)
	if ctx.window == nil do return false

	glfw.MakeContextCurrent(ctx.window)
	gl.load_up_to(3, 3, glfw.gl_set_proc_address)

	if .Resizable in flags {
		glfw.SetFramebufferSizeCallback(ctx.window, proc "c"(window: glfw.WindowHandle, width, height: i32) {
			gl.Viewport(0, 0, width, height)
		})
	}
	if .VSync in flags do glfw.SwapInterval(1)

	
	ok := init_context(width, height)
	if !ok{
		fmt.eprintln("EFGL: Error: failed to init context")
		return false
	}

	glfw.SetKeyCallback(ctx.window, key_cb)
	
	return true
}

close_window :: proc() {
	destroy_context()
	glfw.DestroyWindow(ctx.window)
	glfw.Terminate()
}

finish_drawing :: proc() {
	draw_batch()
	glfw.SwapBuffers(ctx.window)
}

window_should_close :: proc() -> bool {
	return bool(glfw.WindowShouldClose(ctx.window))
}

clear_window :: proc(color: Color) {
	gl.ClearColor(f32(color.r)/255,f32(color.g)/255,f32(color.b)/255,f32(color.a)/255)
	gl.Clear(gl.COLOR_BUFFER_BIT)
}

get_window_size :: proc() -> (width, height: i32) {
	return glfw.GetWindowSize(ctx.window)
}

@(private="file") key_cb :: proc "c" (window: glfw.WindowHandle, key, scancode, action, mods: i32) {
	switch action {
	case glfw.PRESS:   ctx.cur_keys |= {Key(key)}
	case glfw.RELEASE: ctx.cur_keys &~= {Key(key)}
	}
}

was_key_pressed :: proc(key: Key) -> bool {
	return key in ctx.cur_keys
}
was_key_just_pressed :: proc(key: Key) -> bool {
	return key in ctx.cur_keys && key not_in ctx.prev_keys
}
was_key_released :: proc(key: Key) -> bool {
	return key not_in ctx.cur_keys && key in ctx.prev_keys
}

handle_events :: proc() {
	ctx.prev_keys = ctx.cur_keys
	glfw.PollEvents()
}

get_delta_time :: proc() -> f32 {
	current := f32(glfw.GetTime())
	ctx.dt = current - ctx.lf
	ctx.lf = current

	return ctx.dt
}