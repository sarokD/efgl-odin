// Copyright 2026 SarokD
// SPDX-License-Identifier: MIT
#+private
package efgl

import "core:math/linalg"
import "core:log"
import gl "vendor:OpenGL"
import "vendor:glfw"

Vertex :: struct {
	pos: Vec2, color: Color, uv: Vec2
}

Context :: struct #packed {
	batch: [dynamic]Vertex,
	vbo, vao, program: u32,
	
	window: glfw.WindowHandle,

	proj: matrix[4,4]f32,
	
	current_tex_id: u32,
	no_tex: Texture,

	cur_keys, prev_keys: bit_set[Key; [6]u64],
	cur_mouse_btns, prev_mouse_btns: bit_set[Mouse_Button],
	mouse_pos, mouse_scroll: Vec2,
	
	dt, lf: f32,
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
		log.errorf("Failed to load shaders")
		return false
	}
	gl.UseProgram(ctx.program)
	defer gl.UseProgram(0)

	update_proj_matrix(width, height)
	end_camera()
	gl.Uniform1i(gl.GetUniformLocation(ctx.program, "uSampler"), 0)

	data := [1]Color {WHITE}
	ctx.no_tex, ok = load_texture(data[:], 1, 1)
	if !ok {
		log.errorf("Failed to load white texture")
		return false
	}
	set_texture(ctx.no_tex)
	
	return true
}

update_proj_matrix :: proc(width, height: i32) {
	gl.UseProgram(ctx.program)
	ctx.proj = linalg.matrix_ortho3d(0, f32(width), f32(height), 0, 0, 1)
	gl.UniformMatrix4fv(gl.GetUniformLocation(ctx.program, "uProj"), 1, false, &ctx.proj[0][0]) 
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