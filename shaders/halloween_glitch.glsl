// Halloween Glitch Shader for LÖVE 11.x
// Creates broken-screen style glitch lines with Halloween color palette

// Uniforms
extern float time;
extern float intensity;          // 0..1 - overall effect strength
extern float line_density;       // 8..60 - number of glitch bands per screen
extern float line_thickness;     // 0.5..6 - thickness of glitch lines in pixels
extern float flicker_amount;     // 0..1 - flicker intensity
extern float flicker_speed;      // 3..20 - flicker speed multiplier
extern float seed;               // random seed per run
extern float rgb_split;          // 0..2 - chromatic aberration in pixels
extern float scanline_strength;  // 0..1 - horizontal scanline overlay
extern vec2 resolution;          // canvas size in pixels
extern vec3 palette_black;       // Halloween black
extern vec3 palette_orange;      // Halloween orange
extern vec3 palette_yellow;      // Halloween yellow accent

// Simple hash function for pseudo-random values
float hash(float n) {
    return fract(sin(n) * 43758.5453123);
}

float hash2(vec2 p) {
    return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

// 2D noise function
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    
    float a = hash2(i);
    float b = hash2(i + vec2(1.0, 0.0));
    float c = hash2(i + vec2(0.0, 1.0));
    float d = hash2(i + vec2(1.0, 1.0));
    
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// Rotate UV coordinates
vec2 rotate(vec2 uv, float angle) {
    float s = sin(angle);
    float c = cos(angle);
    mat2 rot = mat2(c, -s, s, c);
    return rot * (uv - 0.5) + 0.5;
}

vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {
    vec2 uv = texture_coords;
    vec2 pixelUV = uv * resolution;
    
    // Base color sampling
    vec3 baseColor = Texel(texture, uv).rgb;
    
    // Calculate flicker effect
    float flickerNoise = noise(vec2(time * flicker_speed * 2.0, seed));
    float flickerPulse = sin(time * flicker_speed * 6.28) * 0.5 + 0.5;
    float flicker = mix(1.0, 0.7 + flickerNoise * 0.6, flicker_amount * flickerPulse);
    
    // Generate glitch bands at multiple angles
    vec2 rotatedUV1 = rotate(uv, 0.2618);  // ~15 degrees
    vec2 rotatedUV2 = rotate(uv, -0.3491); // ~-20 degrees
    vec2 rotatedUV3 = rotate(uv, 0.0);     // horizontal
    
    float band1 = floor(rotatedUV1.y * line_density + seed);
    float band2 = floor(rotatedUV2.y * line_density * 0.7 + seed * 1.3);
    float band3 = floor(rotatedUV3.y * line_density * 1.2 + seed * 0.7);
    
    // Hash bands to determine which are "glitched"
    float isBand1 = hash(band1 + seed) > 0.65 ? 1.0 : 0.0;
    float isBand2 = hash(band2 + seed * 1.7) > 0.7 ? 1.0 : 0.0;
    float isBand3 = hash(band3 + seed * 2.3) > 0.75 ? 1.0 : 0.0;
    
    // Time-varying offsets for each band
    float offset1 = hash(band1 + floor(time * 2.0)) * 0.02;
    float offset2 = hash(band2 + floor(time * 3.0)) * 0.015;
    float offset3 = hash(band3 + floor(time * 1.5)) * 0.025;
    
    // Apply UV offset based on bands
    vec2 glitchUV = uv;
    float totalBand = 0.0;
    
    if (isBand1 > 0.5) {
        glitchUV.x += offset1 * intensity * sign(hash(band1) - 0.5);
        totalBand += 1.0;
    }
    if (isBand2 > 0.5) {
        glitchUV.x += offset2 * intensity * sign(hash(band2 * 1.1) - 0.5);
        glitchUV.y += offset2 * 0.3 * intensity * sign(hash(band2 * 1.3) - 0.5);
        totalBand += 1.0;
    }
    if (isBand3 > 0.5) {
        glitchUV.x += offset3 * intensity * sign(hash(band3) - 0.5);
        totalBand += 1.0;
    }
    
    // Clamp UV to prevent sampling outside texture
    glitchUV = clamp(glitchUV, 0.0, 1.0);
    
    // Sample with glitched UV
    vec3 finalColor = Texel(texture, glitchUV).rgb;
    
    // RGB split / chromatic aberration
    if (rgb_split > 0.0) {
        vec2 splitOffset = vec2(rgb_split / resolution.x, 0.0) * intensity;
        
        float r = Texel(texture, clamp(glitchUV + splitOffset, 0.0, 1.0)).r;
        float g = finalColor.g;
        float b = Texel(texture, clamp(glitchUV - splitOffset, 0.0, 1.0)).b;
        
        finalColor = vec3(r, g, b);
    }
    
    // Draw glitch line artifacts (visible breaks)
    float lineThickness = line_thickness / resolution.y;
    
    // Check if we're on a glitch line edge
    float bandEdge1 = fract(rotatedUV1.y * line_density);
    float bandEdge2 = fract(rotatedUV2.y * line_density);
    float bandEdge3 = fract(rotatedUV3.y * line_density);
    
    float isOnLine = 0.0;
    if (isBand1 > 0.5 && bandEdge1 < lineThickness) {
        isOnLine = 1.0;
    }
    if (isBand2 > 0.5 && bandEdge2 < lineThickness * 0.8) {
        isOnLine = max(isOnLine, 0.8);
    }
    if (isBand3 > 0.5 && bandEdge3 < lineThickness * 1.2) {
        isOnLine = max(isOnLine, 0.9);
    }
    
    // Apply Halloween palette to glitch lines
    if (isOnLine > 0.0) {
        float lineVariation = hash(band1 + band2 + band3);
        vec3 lineColor;
        
        if (lineVariation > 0.7) {
            lineColor = palette_orange;
        } else if (lineVariation > 0.4) {
            lineColor = palette_yellow;
        } else {
            lineColor = palette_black;
        }
        
        finalColor = mix(finalColor, lineColor, isOnLine * intensity * 0.7);
    }
    
    // Palette bias during flicker (push toward Halloween colors)
    float brightness = (finalColor.r + finalColor.g + finalColor.b) / 3.0;
    vec3 halloweenTint = mix(palette_orange, palette_yellow, brightness);
    finalColor = mix(finalColor, halloweenTint, flicker_amount * (1.0 - flicker) * intensity * 0.3);
    
    // Apply flicker to brightness
    finalColor *= flicker;
    
    // Scanlines
    if (scanline_strength > 0.0) {
        float scanline = sin(pixelUV.y * 3.14159 * 2.0) * 0.5 + 0.5;
        scanline = mix(1.0, scanline, scanline_strength * 0.3);
        finalColor *= scanline;
    }
    
    // Subtle vignette during high intensity
    vec2 vignetteUV = uv * 2.0 - 1.0;
    float vignette = 1.0 - dot(vignetteUV, vignetteUV) * 0.3 * intensity;
    finalColor *= vignette;
    
    return vec4(finalColor, 1.0) * color;
}
