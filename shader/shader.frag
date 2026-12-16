// Copyright 2026 SarokD
// SPDX-License-Identifier: MIT
#version 330 core
in vec4 vColor;
in vec2 vTexCoords;
out vec4 Color;

uniform sampler2D uSampler;

void main() {
    Color = texture(uSampler, vTexCoords) * vColor;
}