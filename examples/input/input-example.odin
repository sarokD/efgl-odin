// Copyright 2026 SarokD
// SPDX-License-Identifier: MIT
package main
import ef "../.."
import "core:log"

WIDTH, HEIGHT :: 1080, 720
MOVE_SPEED :: 200

main :: proc() {
	context.logger = log.create_console_logger()
	defer log.destroy_console_logger(context.logger)
	ensure(ef.open_window(WIDTH, HEIGHT, "Examples - input"), "Failed to open window")
	defer ef.close_window()

	pos_1 := ef.Vec2 {WIDTH/2, HEIGHT/2}
	pos_2: ef.Vec2
	for !ef.window_should_close() {
		dt := ef.get_delta_time()
		ef.handle_events()
		if ef.was_key_pressed(.Left)  do pos_1.x -= MOVE_SPEED * dt
		if ef.was_key_pressed(.Right) do pos_1.x += MOVE_SPEED * dt
		if ef.was_key_pressed(.Up)    do pos_1.y -= MOVE_SPEED * dt
		if ef.was_key_pressed(.Down)  do pos_1.y += MOVE_SPEED * dt
		pos_2 = ef.get_mouse_pos()
		pos_1 += ef.get_mouse_scroll() * MOVE_SPEED * dt

		ef.clear_window(ef.was_key_just_pressed(.Space) ? ef.RED : ef.BLACK)
		ef.draw_circle(pos_1, 20, ef.was_mouse_button_pressed(.Left) ? ef.GREEN : ef.PINK)
		ef.draw_circle(pos_2, 20, ef.WHITE)
		
		ef.finish_drawing()
	}
}