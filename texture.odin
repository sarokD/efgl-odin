// Copyright sarokd 2026
//  This file is part of EFGL.
// 
// EFGL is free software: you can redistribute it and/or modify it under the terms of the GNU Lesser General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
// 
// EFGL is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU Lesser General Public License for more details.
// 
// You should have received a copy of the GNU Lesser General Public License along with EFGL. If not, see <https://www.gnu.org/licenses/>. 
package efgl
import gl "vendor:OpenGL"
import "core:fmt"
import stbi "vendor:stb/image"
import "core:strings"

Texture :: struct {id, w, h: u32}

load_texture_file :: proc(filepath: string, allocator := context.allocator) -> (Texture, bool) {
	cpath, err := strings.clone_to_cstring(filepath, allocator)
	if err != .None {
		fmt.eprintln("EFGL: odin error: failed to convert filepath to cstring:", filepath)
		return {}, false
	}

	width, height, nChannels: i32
	data := stbi.load(cpath, &width, &height, &nChannels, 4)
	if data == nil {
		fmt.eprintln("EFGL: stbi error: failed to load texture file:", filepath)
		return {}, false
	}

	tex := Texture {w = u32(width), h = u32(height)}
	gl.GenTextures(1, &tex.id)
	gl.ActiveTexture(gl.TEXTURE0)
	gl.BindTexture(gl.TEXTURE_2D, tex.id)

	gl.TexImage2D(gl.TEXTURE_2D, 0, gl.RGBA8, width, height, 0, gl.RGBA, gl.UNSIGNED_BYTE, data)
	gl.GenerateMipmap(gl.TEXTURE_2D)

	return tex, true
}
load_texture_data :: proc(data: []Color, width, height: i32) -> (Texture, bool) {
	if i32(len(data)) != width*height {
		fmt.eprintln("EFGL: error: incorrect image size recieved")
		return {}, false
	}
	
	tex := Texture {w = u32(width), h = u32(height)}
	gl.GenTextures(1, &tex.id)
	gl.ActiveTexture(gl.TEXTURE0)
	gl.BindTexture(gl.TEXTURE_2D, tex.id)
	set_texture(tex)
	gl.TexImage2D(gl.TEXTURE_2D, 0, gl.RGBA8, width, height, 0, gl.RGBA, gl.UNSIGNED_BYTE, raw_data(data))
	gl.GenerateMipmap(gl.TEXTURE_2D)

	return tex, true
}
load_texture :: proc{load_texture_data, load_texture_file}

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