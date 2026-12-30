// Copyright 2026 SarokD
// SPDX-License-Identifier: MIT
#+private
package efgl

import "core:math/linalg"
import "core:log"
import gl "vendor:OpenGL"
import "vendor:glfw"

Vertex :: struct {
	pos: [2]f32, color: Color, uv: [2]f32
}

Context :: struct #packed {
	batch: [dynamic]Vertex,
	vbo, vao, program: u32,
	
	window: glfw.WindowHandle,

	proj_loc, view_loc: i32,
	
	current_tex_id: u32,
	no_tex: Texture,

	cur_keys, prev_keys: bit_set[Key; [6]u64],
	cur_mouse_btns, prev_mouse_btns: bit_set[Mouse_Button],
	mouse_pos, mouse_scroll: [2]f32,
	
	dt, lf: f32,
}
ctx: Context

init_context :: proc(width, height: i32) -> bool {
	gl.GenBuffers(1, &ctx.vbo)
	gl.BindBuffer(gl.ARRAY_BUFFER, ctx.vbo)
	
	gl.GenVertexArrays(1, &ctx.vao)
	gl.BindVertexArray(ctx.vao)

	// layout (location = 0) in vec2 aPos;
	gl.VertexAttribPointer(0, 2, gl.FLOAT, false, size_of(Vertex), offset_of(Vertex, pos))
	gl.EnableVertexAttribArray(0)

	// layout (location = 1) in vec4 aColor;
	gl.VertexAttribPointer(1, 4, gl.UNSIGNED_BYTE, true, size_of(Vertex), offset_of(Vertex, color))
	gl.EnableVertexAttribArray(1)

	// layout (location = 2) in vec2 aUV;
	gl.VertexAttribPointer(2, 2, gl.FLOAT, false, size_of(Vertex), offset_of(Vertex, uv))
	gl.EnableVertexAttribArray(2)

	p_ok: bool
	ctx.program, p_ok = gl.load_shaders_source(
		#load("shader/shader.vert", string), 
		#load("shader/shader.frag", string),
	)
	if !p_ok {
		log.errorf("Failed to load shaders")
		return false
	}
	
	gl.UseProgram(ctx.program)

	ctx.proj_loc = gl.GetUniformLocation(ctx.program, "uProj")
	ctx.view_loc = gl.GetUniformLocation(ctx.program, "uView")

	update_proj_matrix(width, height)
	end_camera() // set default view matrix
	gl.Uniform1i(gl.GetUniformLocation(ctx.program, "uSampler"), 0)

	// load default texture
	data := [1]Color {WHITE}
	t_ok: bool
	ctx.no_tex, t_ok = load_texture(data[:], 1, 1)
	if !t_ok {
		log.error("Failed to load default white texture")
		return false
	}
	
	return true
}

update_proj_matrix :: proc(width, height: i32) {
	proj := linalg.matrix_ortho3d(0, f32(width), f32(height), 0, 0, 1)
	gl.UniformMatrix4fv(ctx.proj_loc, 1, false, &proj[0][0]) 
}

destroy_context :: proc() {
	destroy_texture(ctx.no_tex)
	
	gl.DeleteBuffers(1, &ctx.vbo)
	gl.DeleteVertexArrays(1, &ctx.vao)
	gl.DeleteProgram(ctx.program)
}

draw_batch :: proc() {
	if len(ctx.batch) == 0 do return // Avoid uselessly drawing nothing
	
	// We don't bind anything since there's only one one vbo/vao/program anyways
	gl.BufferData(gl.ARRAY_BUFFER, len(ctx.batch)*size_of(Vertex), raw_data(ctx.batch), gl.DYNAMIC_DRAW)
	gl.DrawArrays(gl.TRIANGLES, 0, i32(len(ctx.batch)))
	clear(&ctx.batch)
}