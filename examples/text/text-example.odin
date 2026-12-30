// Copyright 2026 SarokD
// SPDX-License-Identifier: MIT
package main
import ef "../.."
import "core:log"

WIDTH, HEIGHT :: 1080, 720

main :: proc() {
	context.logger = log.create_console_logger()
	
	ensure(ef.open_window(WIDTH, HEIGHT, "Examples - Text"), "Failed to open window")
	defer ef.close_window()

	font, ok := ef.load_font("assets/comic-sans.ttf", 32)
	defer ef.destroy_font(font)
	free_all(context.temp_allocator)
	ensure(ok, "Failed to open font")

	for !ef.window_should_close() {
		ef.handle_events()
		
		ef.clear_window(ef.BLACK)
		ef.draw_text_center("Hellope!", font, {WIDTH/2, HEIGHT/2})
		ef.draw_text("Lorem ipsum dolor sit amet, consectetur adipiscing elit.", font, {100, 100}, ef.RED)

		ef.finish_drawing()
	}
}