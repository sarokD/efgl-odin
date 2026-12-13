// Copyright sarokd 2026
//  This file is part of EFGL.
// 
// EFGL is free software: you can redistribute it and/or modify it under the terms of the GNU Lesser General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
// 
// EFGL is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU Lesser General Public License for more details.
// 
// You should have received a copy of the GNU Lesser General Public License along with EFGL. If not, see <https://www.gnu.org/licenses/>. 
package efgl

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

draw_triangle :: proc(first, second, third: Vec2, color: Color) {
	append(&b.batch, Vertex {first, color})
	append(&b.batch, Vertex {second, color})
	append(&b.batch, Vertex {third, color})
}

draw_rect :: proc(rect: Rect, color: Color) {
	append(&b.batch, Vertex {{rect.x, rect.y}, color})
	append(&b.batch, Vertex {{rect.x, rect.y+rect.h}, color})
	append(&b.batch, Vertex {{rect.x+rect.w, rect.y+rect.h}, color})

	append(&b.batch, Vertex {{rect.x, rect.y}, color})
	append(&b.batch, Vertex {{rect.x+rect.w, rect.y}, color})
	append(&b.batch, Vertex {{rect.x+rect.w, rect.y+rect.h}, color})
}