// Copyright 2026 SarokD
// SPDX-License-Identifier: MIT
package efgl
import "core:os"
import "core:unicode/utf8/utf8string"
import "core:log"
import stbtt "vendor:stb/truetype"
import "core:math"

ATLAS_W, ATLAS_H :: 512, 512

Font :: struct {
	height: f32,
	ascent, descent, line_gap: f32,
	tex: Texture,
	characters: [96]stbtt.bakedchar, // ASCII [32,127]
}

// Loads a ttf font with a certain size and creates a bitmap for it.
// Allocates with context.temp_allocator, make sure to free_all(context.temp_allocator).
load_font :: proc(filepath: string, height: f32, allocator := context.allocator) -> (^Font, bool) {
	font, n_err := new(Font, allocator)
	if n_err != nil {
		log.errorf("Failed to allocate memory for font %v", filepath)
		return font, false
	}
	
	data, r_err := os.read_entire_file(filepath, context.temp_allocator)
	if r_err != nil {
		log.errorf("Failed to read font file %v: %v", filepath, os.error_string(r_err))
		return font, false
	}

	alpha := make([]u8, ATLAS_W*ATLAS_H, context.temp_allocator)
	r := stbtt.BakeFontBitmap(
		raw_data(data), 0,
		height,
		raw_data(alpha), ATLAS_W, ATLAS_H,
		32, len(font.characters),
		raw_data(font.characters[:]),
	)
	if r <= 0 {
		log.errorf("Font %v at height %v doesnt fit in atlas", filepath, height)
		return font, false
	}

	pixels := make([]Color, len(alpha), context.temp_allocator)
	for a, i in alpha {
		pixels[i] = {255, 255, 255, a}
	}

	t_ok: bool
	if font.tex, t_ok = load_texture(pixels, ATLAS_W, ATLAS_H); !t_ok {
		log.errorf("Failed to load texture for font %v", filepath)
		return font, false
	}
	font.height = height
	stbtt.GetScaledFontVMetrics(raw_data(data), 0, font.height, &font.ascent, &font.descent, &font.line_gap)

	return font, true
}

// Destroys the return value of load_font.
destroy_font :: proc(font: ^Font, allocator := context.allocator) {
	destroy_texture(font.tex)
	free(font, allocator)
}

// Draws a string of text positioned at pos.
// Only accepts ASCII 32..127 and \n, \r, \t. Replaces all else with '?'.
draw_text :: proc(text: string, font: ^Font, pos: Vec2, color := WHITE) {
	current_pos := pos + {0, font.ascent}
	
	for r in text {
		c := r

		// checks for special characters
		switch c {
		case '\n':
			current_pos.x = pos.x
			current_pos.y += font.ascent - font.descent + font.line_gap
			continue
		case '\r':
			continue
		case '\t':
			current_pos.x += font.characters[0].xadvance * 4 // 4 spaces
			continue
		}

		// draws a question mark for unknown chars
		if c < 32 || c > 126 {
			c = '?'
		}

		ch := font.characters[c - 32]
		src := Rect {
			f32(ch.x0),
			f32(ch.y0),
			f32(ch.x1 - ch.x0),
			f32(ch.y1 - ch.y0),
		}
		dest := Rect {
			math.floor(current_pos.x + ch.xoff + 0.5),
			math.floor(current_pos.y + ch.yoff + 0.5),
			src.w, src.h,
		}

		draw_texture_part(src, dest, font.tex, color)
		current_pos.x += ch.xadvance
	}
}

// Draws a string of text centered around pos.
// Only accepts ASCII 32..127 and \n, \r, \t. Replaces all else with '?'.
draw_text_center :: proc(text: string, font: ^Font, pos: Vec2, color := WHITE) {
	draw_text(text, font, pos-(get_text_size(text, font).xy/2), color)
}

// Gets the size that a piece of text would have if you were to draw it.
// Only accepts ASCII 32..127 and \n, \r, \t. Replaces all else with '?'.
get_text_size :: proc(text: string, font: ^Font) -> Vec2 {
	current_pos := Vec2 {0,0}
	max_width: f32 = 0
	
	for r in text {
		c := r

		// checks for special characters
		switch c {
		case '\n':
			current_pos.x = 0
			current_pos.y += font.height
			continue
		case '\r':
			continue
		case '\t':
			current_pos.x += font.characters[0].xadvance * 4 // 4 spaces
			continue
		}

		// draws a question mark for unknown chars
		if c < 32 || c > 126 {
			c = '?'
		}
		current_pos.x += font.characters[c - 32].xadvance
		max_width = max(max_width, current_pos.x)
	}
	return {
		max_width,
		current_pos.y + font.height
	}
}