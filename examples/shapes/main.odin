// Copyright 2026 SarokD
// SPDX-License-Identifier: MIT
package main
import ef "../.."

WIDTH, HEIGHT :: 1080, 720

main :: proc() {
	ensure(ef.open_window(WIDTH, HEIGHT, "Examples - Shapes"), "Failed to open window")
	defer ef.close_window()


	x := f32(0)
	for !ef.window_should_close() {
		ef.handle_events()
		ef.clear_window(ef.BLACK)

		ef.draw_triangle({x, 0}, {x+100, 200}, {x+200, 100}, ef.RED)
		ef.draw_circle({WIDTH/2, HEIGHT/2}, 20, ef.BLUE)

		ef.finish_drawing()
		x += 0.1
	}
}