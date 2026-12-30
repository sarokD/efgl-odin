// Copyright 2026 SarokD
// SPDX-License-Identifier: MIT
package efgl
import gl "vendor:OpenGL"
import "core:log"
import stbi "vendor:stb/image"
import "core:strings"

Texture :: struct {id: u32, w, h: f32}

// Load a texture from a file. Allocates one cstring
// Prefer using the load_texture procedure group
load_texture_file :: proc(filepath: string, allocator := context.allocator) -> (Texture, bool) {
	cpath, c_err := strings.clone_to_cstring(filepath, context.temp_allocator)
	if c_err != .None {
		log.errorf("Failed convert filepath %v to cstring: %v", filepath, c_err)
		return {}, false
	}

	width, height, nChannels: i32
	data := stbi.load(cpath, &width, &height, &nChannels, 4)
	if data == nil {
		log.errorf("Failed to load texture %v: %v", filepath, stbi.failure_reason())
		return {}, false
	}

	return load_texture_data((cast([^]Color)data)[:width*height], width, height)
}

// Load a texture from its raw color data.
// Prefer using the load_texture procedure group.
load_texture_data :: proc(data: []Color, width, height: i32) -> (Texture, bool) {
	if i32(len(data)) != width*height {
		log.errorf("Incorrect image size recieved: %vx%v", width, height)
		return {}, false
	}
	
	tex := Texture {w = f32(width), h = f32(height)}
	gl.GenTextures(1, &tex.id)
	gl.ActiveTexture(gl.TEXTURE0)
	gl.BindTexture(gl.TEXTURE_2D, tex.id)
	set_texture(tex)
	gl.TexImage2D(gl.TEXTURE_2D, 0, gl.RGBA8, width, height, 0, gl.RGBA, gl.UNSIGNED_BYTE, raw_data(data))
	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.REPEAT)
	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.REPEAT)
	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.NEAREST_MIPMAP_NEAREST)
	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.NEAREST)
	gl.GenerateMipmap(gl.TEXTURE_2D)

	return tex, true
}

// Load a texture from an image file or from color data.
load_texture :: proc{load_texture_data, load_texture_file}

// Delete the openGL texture handle.
destroy_texture :: proc(tex: Texture) {
	tex := tex
	gl.DeleteTextures(1, &tex.id)
}

@(private) set_texture :: proc(tex: Texture) {
	if tex.id != ctx.current_tex_id {
		draw_batch()
		gl.BindTexture(gl.TEXTURE_2D, tex.id)
		ctx.current_tex_id = tex.id
	}
}