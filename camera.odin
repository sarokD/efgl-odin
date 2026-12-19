// Copyright 2026 SarokD
// SPDX-License-Identifier: MIT
package efgl
import "core:math/linalg"
import gl "vendor:OpenGL"

Camera :: struct {
	pos, offset: Vec2,
	zoom, rotation: f32,

}

// Set a camera to draw with.
set_camera :: proc(camera: ^Camera) {
	draw_batch()
	origin := linalg.matrix4_translate({-camera.pos.x, -camera.pos.y, 0})
	rotation := linalg.matrix4_rotate(camera.rotation, {0, 0, 1})
	scale := linalg.matrix4_scale({camera.zoom, camera.zoom, 1})
	translation := linalg.matrix4_translate({camera.offset.x, camera.offset.y, 0})

	view := translation * rotation * scale * origin
	gl.UniformMatrix4fv(gl.GetUniformLocation(ctx.program, "uView"), 1, false, &view[0][0])
}

// Return to the default drawing mode. (Set view matrix to identity).
end_camera :: proc() {
	draw_batch()
	mat4_identity := linalg.MATRIX4F32_IDENTITY
	gl.UniformMatrix4fv(gl.GetUniformLocation(ctx.program, "uView"), 1, false, &mat4_identity[0][0])
}
