// Copyright 2026 SarokD
// SPDX-License-Identifier: MIT
package main
import ef "../.."

WIDTH, HEIGHT :: 1080, 720

main :: proc() {
	ensure(ef.open_window(WIDTH, HEIGHT, "Examples - Textures"), "Failed to open window")
	defer ef.close_window()

	tex, ok := ef.load_texture("assets/grass.jpg")
	ensure(ok, "Failed to load texture")
	defer ef.destroy_texture(tex)

	x: f32 = 100
	for !ef.window_should_close() {
		dt := ef.get_delta_time()
		ef.handle_events()
		ef.clear_window(ef.BLACK)

		ef.draw_texture({x, 100, 500, 300}, tex)
		ef.draw_texture_part({0, 0, tex.w/2, tex.h}, {100,0,125,150}, tex, ef.GREEN)

		ef.finish_drawing()
		x += 100 * dt
	}
}