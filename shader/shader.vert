// Copyright 2026 SarokD
// SPDX-License-Identifier: MIT
#version 330 core
layout (location = 0) in vec2 aPos;
layout (location = 1) in vec4 aColor;
layout (location = 2) in vec2 aTexCoords;
out vec4 vColor;
out vec2 vTexCoords;

uniform mat4 uProj;

void main() {
    gl_Position = uProj * vec4(aPos, 0.0, 1.0);
    vColor = aColor;
    vTexCoords = aTexCoords;
}