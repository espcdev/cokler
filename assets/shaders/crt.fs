// crt.fs
// VERSIÓN CORREGIDA PARA LÖVE 11+ (¡AHORA SÍ!)

// 'uniform' son variables que pasamos desde LÖVE
uniform vec2 resolution;
uniform float time;

// Ajustes del efecto
const float curvature = 3.0;
const float scanline_intensity = 0.1;
const float vignette_intensity = 0.6;

// 1. VERTEX SHADER
// Esta función se ejecuta para cada vértice (esquina) de nuestro canvas.
// Su único trabajo es decir dónde poner la esquina en la pantalla.
// Esta es la función 'position()' que faltaba.
vec2 position(mat4 transform_projection, vec2 vertex_position) {
    return (transform_projection * vec4(vertex_position, 0.0, 1.0)).xy;
}

// 2. PIXEL (FRAGMENT) SHADER
// Esta es la función 'effect()' que LÖVE esperaba.
// Se ejecuta para CADA PÍXEL en el canvas. Aquí ocurre la magia.
vec4 effect(vec4 color, Image tex, vec2 texcoord, vec2 screencoord) {
    
    // 1. Coordenadas de Textura (texcoord ya está en 0-1)
    // Normalizamos de 0-1 a -1 a 1 (para centrar)
    vec2 uv = texcoord - 0.5;

    // 2. Curvatura (Barrel Distortion)
    float r2 = uv.x * uv.x + uv.y * uv.y;
    vec2 uv_curved = uv * (1.0 + curvature * r2);
    
    // Volver a 0-1
    uv_curved = uv_curved + 0.5;

    // 3. Obtener el color del píxel del juego
    // Texel() es la nueva forma de decir texture2D()
    // color es v_color (el color del vértice, usualmente blanco)
    vec4 pixel_color = color * Texel(tex, uv_curved);

    // 4. Scanlines (Líneas de Escaneo)
    // Usamos screencoord (coordenadas de la pantalla real)
    float scanline = sin(uv_curved.y * resolution.y * 0.5 + time * 5.0) * scanline_intensity;
    pixel_color.rgb = pixel_color.rgb - scanline;
    
    // 5. Vignette (Oscurecer Esquinas)
    float vignette = 1.0 - length(uv) * vignette_intensity;
    pixel_color.rgb *= vignette;

    // 6. Comprobar si estamos fuera de la pantalla (por la curvatura)
    if (uv_curved.x < 0.0 || uv_curved.x > 1.0 || uv_curved.y < 0.0 || uv_curved.y > 1.0) {
        pixel_color = vec4(0.0, 0.0, 0.0, 1.0); // Píxel negro
    }
    
    // Devolver el píxel final
    return pixel_color;
}