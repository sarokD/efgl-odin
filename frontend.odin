// Copyright 2026 SarokD
// SPDX-License-Identifier: MIT
package efgl
import "core:math"
import "core:math/linalg"

Vec2, Vec3, Vec4 :: [2]f32, [3]f32, [4]f32
Color :: [4]u8
Rect :: struct {x, y, w, h: f32}

WHITE :: Color {255, 255, 255, 255}
BLACK :: Color {0, 0, 0, 255}
TRANSPARENT :: Color {0, 0, 0, 0}
RED :: Color {255, 0, 0, 255}
YELLOW :: Color {255, 255, 0, 255}
GREEN :: Color {0, 255, 0, 255}
PINK :: Color {255, 0, 255, 255}
BLUE :: Color {0, 0, 255, 255}
CYAN :: Color {0, 255, 255, 255}

// Draw a filled out triangle to the screen.
// Does not check if a triangle is invalid.
draw_triangle :: proc(first, second, third: Vec2, color: Color) {
	set_texture(ctx.no_tex)
	append(&ctx.batch,
		Vertex {first, color, {0,0}},
		Vertex {second, color, {0,0}},
		Vertex {third, color, {0,0}}
	)
}

// Draw a filled out rectangle to the screen.
draw_rect :: proc(rect: Rect, color: Color) {
	set_texture(ctx.no_tex)
	tl := Vertex {{rect.x, rect.y}, color, {0,0}}
	bl := Vertex {{rect.x, rect.y + rect.h}, color, {0,1}}
	br := Vertex {{rect.x + rect.w, rect.y + rect.h}, color, {1,1}}
	tr := Vertex {{rect.x + rect.w, rect.y}, color, {1,0}}
	append(&ctx.batch, tl, bl, br, tl, tr, br)
}

// Draw the lines of a rectangle
draw_rect_lines :: proc(rect: Rect, thickness: f32, color: Color) {
	// If the thickness is atleast half of the rectangle, it can be filled normally
	if thickness * 2 >= rect.w || thickness * 2 >= rect.h {
		draw_rect(rect, color)
		return
	}

	draw_rect({rect.x, rect.y, rect.w, thickness}, color) // top
	draw_rect({rect.x, rect.y + rect.h - thickness, rect.w, thickness}, color) // bottom
	draw_rect({rect.x, rect.y + thickness, thickness, rect.h - thickness * 2}, color) // left
	draw_rect({rect.x + rect.w - thickness, rect.y + thickness, thickness, rect.h - thickness * 2}, color) // right
	
}

// Project a texture onto a rectangle, apply a tint, and draw the texture.
draw_texture :: proc(rect: Rect, tex: Texture, tint := WHITE) {
	set_texture(tex)
	tl := Vertex {{rect.x, rect.y}, tint, {0,0}}
	bl := Vertex {{rect.x, rect.y + rect.h}, tint, {0,1}}
	br := Vertex {{rect.x + rect.w, rect.y + rect.h}, tint, {1,1}}
	tr := Vertex {{rect.x + rect.w, rect.y}, tint, {1,0}}
	append(&ctx.batch, tl, bl, br, tl, br, tr)
}
// Project a part of a texture src onto rectangle dest, apply a tint, and draw the texture.
draw_texture_part :: proc(src, dest: Rect, tex: Texture, tint := WHITE) {
	set_texture(tex)
	
	u0 := src.x / tex.w
	v0 := src.y / tex.h
	u1 := (src.x + src.w) / tex.w
	v1 := (src.y + src.h) / tex.h
	
	tl := Vertex {{dest.x, dest.y}, tint, {u0, v0}}
	bl := Vertex {{dest.x, dest.y + dest.h}, tint, {u0, v1}}
	br := Vertex {{dest.x + dest.w, dest.y + dest.h}, tint, {u1, v1}}
	tr := Vertex {{dest.x + dest.w, dest.y}, tint, {u1, v0}}
	
	append(&ctx.batch, tl, bl, br, tl, br, tr)
}

// Draw a filled out circle to the screen.
// Technically draws a regular polygon with n segments, but circle sounds nicer.
draw_circle :: proc(center: Vec2, radius: f32, color: Color, segments := u32(64)) {
	set_texture(ctx.no_tex)
	prev_pos := center + Vec2 {radius, 0}
	for i in 1..=segments {
		angle := f32(i)/f32(segments) * math.to_radians(f32(360))
		pos := Vec2(center + {math.cos(angle) * radius, math.sin(angle) * radius})
		append(&ctx.batch, 
			Vertex {pos, color, {0,0}},
			Vertex {center, color, {0,0}},
			Vertex {prev_pos, color, {0,0}}
		)
		prev_pos = pos
	}
}

// Draw a line between two points to the screen.
draw_line :: proc(a, b: Vec2, thickness: f32, color: Color) {
	dir := linalg.normalize0(b - a)
	normal := Vec2 {-dir.y, dir.x} * thickness * 0.5
	p0 := a + normal
	p1 := a - normal
	p2 := b - normal
	p3 := b + normal
	draw_triangle(p0, p1, p2, color)
	draw_triangle(p0, p2, p3, color)
}
