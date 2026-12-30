// Copyright 2026 SarokD
// SPDX-License-Identifier: MIT
package efgl
import "vendor:glfw"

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

Mouse_Button :: enum {
	Left = 0,
	Middle = 1,
	Right = 2,
}

@(private) key_cb :: proc "c" (window: glfw.WindowHandle, key, scancode, action, mods: i32) {
	switch action {
	case glfw.PRESS:   ctx.cur_keys |= {Key(key)}
	case glfw.RELEASE: ctx.cur_keys &~= {Key(key)}
	}
}
// Is a key being held down currently.
was_key_pressed :: proc(key: Key) -> bool {
	return key in ctx.cur_keys
}
// Has a key started to be held down this frame.
was_key_just_pressed :: proc(key: Key) -> bool {
	return key in ctx.cur_keys && key not_in ctx.prev_keys
}
// Was a key released this frame.
was_key_released :: proc(key: Key) -> bool {
	return key not_in ctx.cur_keys && key in ctx.prev_keys
}

@(private) mouse_button_cb :: proc "c" (window: glfw.WindowHandle, button, action, mods: i32) {
	switch action {
	case glfw.PRESS:   ctx.cur_mouse_btns |= {Mouse_Button(button)}
	case glfw.RELEASE: ctx.cur_mouse_btns &~= {Mouse_Button(button)}
	}
}
// Is a mouse button being held down currently.
was_mouse_button_pressed :: proc(btn: Mouse_Button) -> bool {
	return btn in ctx.cur_mouse_btns
}
// Has a mouse button started to be held down this frame.
was_mouse_button_just_pressed :: proc(btn: Mouse_Button) -> bool {
	return btn in ctx.cur_mouse_btns && btn not_in ctx.prev_mouse_btns
}
// Was a mouse button released this frame.
was_mouse_button_released :: proc(btn: Mouse_Button) -> bool {
	return btn not_in ctx.cur_mouse_btns && btn in ctx.prev_mouse_btns
}

@(private) cursor_pos_cb :: proc "c" (window: glfw.WindowHandle, xpos, ypos: f64) {
	ctx.mouse_pos = {f32(xpos), f32(ypos)}
}
// Get the position of the mouse on the window.
// Return {0, 0} if the mouse has not yet moved.
get_mouse_pos :: proc() -> [2]f32 {
	return ctx.mouse_pos
}

@(private) mouse_scroll_cb :: proc "c" (window: glfw.WindowHandle, xoffset, yoffset: f64) {
	ctx.mouse_scroll = {f32(xoffset), f32(yoffset)}
}
// Get the amount that a mouse/touchpad scrolled since last frame.
// Returns a Vec2 because touchpads can also scroll horizontaly.
get_mouse_scroll :: proc() -> [2]f32 {
	return ctx.mouse_scroll
}

// Set up the required backend data and poll events.
handle_events :: proc() {
	ctx.prev_keys = ctx.cur_keys
	ctx.prev_mouse_btns = ctx.cur_mouse_btns
	ctx.mouse_scroll = {}
	glfw.PollEvents()
}