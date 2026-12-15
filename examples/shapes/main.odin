// Copyright sarokd 2026
//  This file is part of EFGL.
// 
// EFGL is free software: you can redistribute it and/or modify it under the terms of the GNU Lesser General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
// 
// EFGL is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU Lesser General Public License for more details.
// 
// You should have received a copy of the GNU Lesser General Public License along with EFGL. If not, see <https://www.gnu.org/licenses/>. 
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