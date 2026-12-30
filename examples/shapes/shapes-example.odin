// Copyright 2026 SarokD
// SPDX-License-Identifier: MIT
package main
import ef "../.."

WIDTH, HEIGHT :: 1080, 720

main :: proc() {
	ensure(ef.open_window(WIDTH, HEIGHT, "Examples - Shapes"), "Failed to open window")
	defer ef.close_window()
	
	for !ef.window_should_close() {
		ef.handle_events()
		
		ef.clear_window(ef.BLACK)
		ef.draw_triangle({100, 0}, {200, 200}, {300, 100}, ef.RED)
		ef.draw_circle({WIDTH/2, HEIGHT/2}, 100, ef.BLUE)
		ef.draw_rect({WIDTH-100,HEIGHT-100, 70, 50}, ef.Color {137, 209, 017, 255})
		ef.draw_rect_lines({200, 200, 300, 300}, 3, ef.GREEN)
		ef.draw_line({0, 0}, {WIDTH,HEIGHT}, 3, ef.WHITE)

		ef.finish_drawing()
	}
}