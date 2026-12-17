// Copyright 2026 SarokD
// SPDX-License-Identifier: MIT
package main
import ef "../.."

WIDTH, HEIGHT :: 1080, 720
MOVE_SPEED :: 200

main :: proc() {
	ensure(ef.open_window(WIDTH, HEIGHT, "Examples - input"), "Failed to open window")
	defer ef.close_window()

	pos := ef.Vec2 {WIDTH/2, HEIGHT/2}
	for !ef.window_should_close() {
		dt := ef.get_delta_time()
		ef.handle_events()
		if ef.was_key_pressed(.Left)  do pos.x -= MOVE_SPEED * dt
		if ef.was_key_pressed(.Right) do pos.x += MOVE_SPEED * dt
		if ef.was_key_pressed(.Up)    do pos.y -= MOVE_SPEED * dt
		if ef.was_key_pressed(.Down)  do pos.y += MOVE_SPEED * dt

		ef.clear_window(ef.was_key_just_pressed(.Space) ? ef.RED : ef.BLACK)
		ef.draw_circle(pos, 20, ef.was_mouse_button_pressed(.Left) ? ef.GREEN : ef.PINK)
		
		ef.finish_drawing()
	}
}