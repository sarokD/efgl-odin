// Copyright 2026 SarokD
// SPDX-License-Identifier: MIT
package main
import ef "../.."

WIDTH, HEIGHT :: 1080, 720
MOVE_SPEED :: 200
ROTATE_SPEED :: 5

main :: proc() {
	ensure(ef.open_window(WIDTH, HEIGHT, "Examples - Camera"), "Failed to open window")
	defer ef.close_window()

	camera := ef.Camera {
		offset = {WIDTH/2,HEIGHT/2},
		zoom   = 1,
	}

	for !ef.window_should_close() {
		dt := ef.get_delta_time()
		ef.handle_events()

		if ef.was_key_pressed(.A) do camera.pos.x -= MOVE_SPEED * dt
		if ef.was_key_pressed(.D) do camera.pos.x += MOVE_SPEED * dt
		if ef.was_key_pressed(.W) do camera.pos.y -= MOVE_SPEED * dt
		if ef.was_key_pressed(.S) do camera.pos.y += MOVE_SPEED * dt

		if ef.was_key_pressed(.Left) do camera.rotation -= ROTATE_SPEED * dt
		if ef.was_key_pressed(.Right) do camera.rotation += ROTATE_SPEED * dt


		ef.clear_window(ef.BLACK)
		ef.set_camera(&camera)

		ef.draw_rect({0,0,500,400}, ef.RED)
		ef.end_camera()
		ef.finish_drawing()
	}
}