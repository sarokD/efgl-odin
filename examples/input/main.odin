package main
import ef "../.."

WIDTH, HEIGHT :: 1080, 720

main :: proc() {
	ef.open_window(WIDTH, HEIGHT, "Examples - input")
	defer ef.close_window()

	pos := ef.Vec2 {WIDTH/2, HEIGHT/2}
	for !ef.window_should_close() {
		ef.handle_events()
		if ef.was_key_pressed(.Left)  do pos.x -= 1
		if ef.was_key_pressed(.Right) do pos.x += 1
		if ef.was_key_pressed(.Up)    do pos.y -= 1
		if ef.was_key_pressed(.Down)  do pos.y += 1

		ef.clear_window(ef.RED if ef.was_key_just_pressed(.Space) else ef.BLACK)
		ef.draw_circle(pos, 20, ef.BLUE)
		
		ef.finish_drawing()
	}
}