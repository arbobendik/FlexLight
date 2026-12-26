// Based on http://www.oscars.org/science-technology/sci-tech-projects/aces
fn aces_tonemap(color: vec3<f32>) -> vec3<f32> {	
	let m1: mat3x3<f32> = mat3x3(
        0.59719, 0.07600, 0.02840,
        0.35458, 0.90834, 0.13383,
        0.04823, 0.01566, 0.83777
	);
	let m2: mat3x3<f32> = mat3x3(
        1.60475, -0.10208, -0.00327,
        -0.53108,  1.10813, -0.07276,
        -0.07367, -0.00605,  1.07602
	);
	let v: vec3<f32> = m1 * color;    
	let a: vec3<f32> = v * (v + 0.0245786) - 0.000090537;
	let b: vec3<f32> = v * (0.983729 * v + 0.4329510) + 0.238081;
	return pow(clamp(m2 * (a / b), vec3<f32>(0.0), vec3<f32>(1.0)), vec3<f32>(1.0 / 2.2));	
}

// Applies tone mapping if required, for the canvas pass and the average that draws on the canvas itself
fn toned(color: vec3<f32>, mapping: u32) -> vec3<f32> {
    if (mapping == 1u) {
        // Apply Reinhard tone mapping.
        // median_color = median_color / (median_color + vec3<f32>(1.0f));
        return aces_tonemap(color);
    }
    return color;
}

