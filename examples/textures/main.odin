package main
import ef "../.."

main :: proc() {
	ensure(ef.open_window(1080, 720, "Examples - Textures"), "Failed to open window")
	defer ef.close_window()

	tex, ok := ef.load_texture("/home/sarokd/Projects/odin/opengl/efgl/examples/textures/assets/grass.jpg")
	ensure(ok, "Failed to load texture")
	defer ef.destroy_texture(tex)

	x := f32(100)
	for !ef.window_should_close() {
		ef.handle_events()
		ef.clear_window(ef.BLACK)

		ef.draw_texture({x, 100, 500, 300}, tex)

		ef.finish_drawing()
		x += 1
	}
}