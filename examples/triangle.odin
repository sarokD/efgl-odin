package main
import ef ".."

main :: proc() {
	ensure(ef.open_window(800, 600, "Examples - Triangle"), "Failed to open window")
	defer ef.close_window()


	x := f32(0)
	for !ef.window_should_close() {
		ef.handle_events()
		ef.clear_window(ef.BLACK)

		ef.draw_triangle({x, 0}, {x+100, 200}, {x+200, 100}, ef.RED)

		ef.finish_drawing()
		x += 0.1
	}
}