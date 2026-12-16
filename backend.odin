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
import "vendor:glfw"

Vertex :: struct {
	pos: Vec2, color: Color, uv: Vec2
}

GL_Backend :: struct {
	batch: [dynamic]Vertex,
	vbo, vao, program: u32,
}

Context :: struct {
	batch: [dynamic]Vertex,
	vbo, vao, program: u32,
	window: glfw.WindowHandle,
	current_tex_id: u32,
	no_tex: Texture,
}
ctx: Context

init_context :: proc(width, height: i32) -> bool {
	gl.GenBuffers(1, &ctx.vbo)
	gl.BindBuffer(gl.ARRAY_BUFFER, ctx.vbo)
	defer gl.BindBuffer(gl.ARRAY_BUFFER, 0)
	
	gl.GenVertexArrays(1, &ctx.vao)
	gl.BindVertexArray(ctx.vao)
	defer gl.BindVertexArray(0)

	gl.VertexAttribPointer(0, 2, gl.FLOAT, false, size_of(Vertex), offset_of(Vertex, pos))
	gl.EnableVertexAttribArray(0)

	gl.VertexAttribPointer(1, 4, gl.UNSIGNED_BYTE, true, size_of(Vertex), offset_of(Vertex, color))
	gl.EnableVertexAttribArray(1)

	gl.VertexAttribPointer(2, 2, gl.FLOAT, false, size_of(Vertex), offset_of(Vertex, uv))
	gl.EnableVertexAttribArray(2)

	ok: bool
	ctx.program, ok = gl.load_shaders_source(
		#load("shader/shader.vert", string), #load("shader/shader.frag", string),
	)
	if !ok {
		fmt.eprintln("EFGL: Error: Failed to load shaders")
		return false
	}
	gl.UseProgram(ctx.program)
	defer gl.UseProgram(0)
	proj := linalg.matrix_ortho3d(0, f32(width), f32(height), 0, 0, 1)
	gl.UniformMatrix4fv(gl.GetUniformLocation(ctx.program, "uProj"), 1, false, &proj[0][0]) 
	gl.Uniform1i(gl.GetUniformLocation(ctx.program, "uSampler"), 0)

	data := [1]Color {WHITE}
	ctx.no_tex, _ = load_texture(data[:], 1, 1)
	set_texture(ctx.no_tex)
	
	return true
}

destroy_context :: proc() {
	destroy_texture(ctx.no_tex)
	
	gl.DeleteBuffers(1, &ctx.vbo)
	gl.DeleteVertexArrays(1, &ctx.vao)
	gl.DeleteProgram(ctx.program)
}

draw_batch :: proc() {
	if len(ctx.batch) == 0 do return
	gl.BindVertexArray(ctx.vao)
	defer gl.BindVertexArray(0)
	gl.BindBuffer(gl.ARRAY_BUFFER, ctx.vbo)
	defer gl.BindBuffer(gl.ARRAY_BUFFER, 0)
	gl.UseProgram(ctx.program)
	defer gl.UseProgram(0)

	gl.BufferData(gl.ARRAY_BUFFER, len(ctx.batch)*size_of(Vertex), raw_data(ctx.batch), gl.DYNAMIC_DRAW)
	gl.DrawArrays(gl.TRIANGLES, 0, i32(len(ctx.batch)))
	clear(&ctx.batch)
}