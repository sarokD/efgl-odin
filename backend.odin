// Copyright sarokd 2026
//  This file is part of EFGL.
// 
// EFGL is free software: you can redistribute it and/or modify it under the terms of the GNU Lesser General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
// 
// EFGL is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU Lesser General Public License for more details.
// 
// You should have received a copy of the GNU Lesser General Public License along with EFGL. If not, see <https://www.gnu.org/licenses/>. 
#+private
package efgl

import "core:math/linalg"
import "core:fmt"
import gl "vendor:OpenGL"

Vertex :: struct #packed {
	pos: Vec2, color: Color, uv: Vec2
}

GL_Backend :: struct {
	batch: [dynamic]Vertex,
	vbo, vao, program: u32,
}

b: GL_Backend
init_backend :: proc(width, height: i32) -> bool {
	gl.GenBuffers(1, &b.vbo)
	gl.BindBuffer(gl.ARRAY_BUFFER, b.vbo)
	defer gl.BindBuffer(gl.ARRAY_BUFFER, 0)
	
	gl.GenVertexArrays(1, &b.vao)
	gl.BindVertexArray(b.vao)
	defer gl.BindVertexArray(0)

	gl.VertexAttribPointer(0, 2, gl.FLOAT, false, size_of(Vertex), offset_of(Vertex, pos))
	gl.EnableVertexAttribArray(0)

	gl.VertexAttribPointer(1, 4, gl.UNSIGNED_BYTE, true, size_of(Vertex), offset_of(Vertex, color))
	gl.EnableVertexAttribArray(1)

	gl.VertexAttribPointer(2, 2, gl.FLOAT, false, size_of(Vertex), offset_of(Vertex, uv))
	gl.EnableVertexAttribArray(2)

	ok: bool
	b.program, ok = gl.load_shaders_source(
		#load("shader/shader.vert", string), #load("shader/shader.frag", string),
	)
	if !ok {
		fmt.eprintln("EFGL: Error: Failed to load shaders")
		return false
	}
	gl.UseProgram(b.program)
	defer gl.UseProgram(0)
	proj := linalg.matrix_ortho3d(0, f32(width), f32(height), 0, 0, 1)
	gl.UniformMatrix4fv(gl.GetUniformLocation(b.program, "uProj"), 1, false, &proj[0][0]) 
	gl.Uniform1i(gl.GetUniformLocation(b.program, "uSampler"), 0)

	data := [1]Color {WHITE}
	no_tex, _ = load_texture(data[:], 1, 1)
	set_texture(no_tex)
	
	return true
}

destroy_backend :: proc() {
	gl.DeleteBuffers(1, &b.vbo)
	gl.DeleteVertexArrays(1, &b.vao)
	gl.DeleteProgram(b.program)
}

backend_draw :: proc() {
	if len(b.batch) == 0 do return
	gl.BindVertexArray(b.vao)
	defer gl.BindVertexArray(0)
	gl.BindBuffer(gl.ARRAY_BUFFER, b.vbo)
	defer gl.BindBuffer(gl.ARRAY_BUFFER, 0)
	gl.UseProgram(b.program)
	defer gl.UseProgram(0)

	gl.BufferData(gl.ARRAY_BUFFER, len(b.batch)*size_of(Vertex), raw_data(b.batch), gl.DYNAMIC_DRAW)
	gl.DrawArrays(gl.TRIANGLES, 0, i32(len(b.batch)))
	clear(&b.batch)
}