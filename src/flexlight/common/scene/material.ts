"use strict";

import { BufferManager } from "../buffer/buffer-manager";
import { TypedArrayView } from "../buffer/typed-array-view";
import { Vector } from "../lib/math";


export class Material {
    color: Vector<3>;
    emissive: Vector<3>;
    roughness: number;
    metallic: number;
    transmission: number;
    ior: number;
    absorption: Vector<3>;
    // Tint of the dielectric's reflectance at normal incidence and the factor scaling it, which change nothing at 1
    specularTint: Vector<3>;
    specularLevel: number;
    // Blender's Translucent BSDF's color, which the diffuse lobe transmits to the other side, none by default
    translucent: Vector<3>;
    // Blender's sheen over the base, its weight times its tint, none by default, and its roughness
    sheen: Vector<3>;
    sheenRoughness: number;
    // Whether the sheen is Blender's Sheen BSDF's Ashikhmin distribution over its Microfiber, the latter by default
    velvet: boolean;
    // Blender's coat over the base: its weight, none by default, roughness, IOR and tint, and the normal it shades by,
    // the shading normal's at zero
    coat: number;
    coatRoughness: number;
    coatIor: number;
    coatTint: Vector<3>;
    coatNormal: Vector<3>;
    // Blender's Principled Anisotropic, none by default, and its rotation in turns about the normal
    anisotropy: number;
    anisotropicRotation: number;
    // The tangent anisotropy turns about: Blender's default, radial about the object's z, or the UV map's
    tangentSource: "radial" | "uv";
    // Blender's dispersion, the reciprocal of the Abbe number, which FlexKernels' spectral walk takes, none at 0:
    // V = (n_d - 1) / (n_F - n_C), the spread of the IOR between the F and C lines over its excess at the d line
    // => n_F - n_C = (n_d - 1) / V = (n_d - 1) dispersion, dispersion = 1 / V
    dispersion: number;

    constructor(color: Vector<3> = new Vector(1, 1, 1), emissive: Vector<3> = new Vector(0, 0, 0), roughness: number = 0.5, metallic: number = 0, transmission: number = 0, ior: number = 1.5, absorption: Vector<3> = new Vector(1, 1, 1), specularTint: Vector<3> = new Vector(1, 1, 1), specularLevel: number = 1, translucent: Vector<3> = new Vector(0, 0, 0), sheen: Vector<3> = new Vector(0, 0, 0), sheenRoughness: number = 0.5, anisotropy: number = 0, anisotropicRotation: number = 0, tangentSource: "radial" | "uv" = "radial", velvet: boolean = false, coat: number = 0, coatRoughness: number = 0.03, coatIor: number = 1.5, coatTint: Vector<3> = new Vector(1, 1, 1), coatNormal: Vector<3> = new Vector(0, 0, 0), dispersion: number = 0) {
        this.color = color;
        this.emissive = emissive;
        this.roughness = roughness;
        this.metallic = metallic;
        this.transmission = transmission;
        this.ior = ior;
        this.absorption = absorption;
        this.specularTint = specularTint;
        this.specularLevel = specularLevel;
        this.translucent = translucent;
        this.sheen = sheen;
        this.sheenRoughness = sheenRoughness;
        this.anisotropy = anisotropy;
        this.anisotropicRotation = anisotropicRotation;
        this.tangentSource = tangentSource;
        this.velvet = velvet;
        this.coat = coat;
        this.coatRoughness = coatRoughness;
        this.coatIor = coatIor;
        this.coatTint = coatTint;
        this.coatNormal = coatNormal;
        this.dispersion = dispersion;
    }

    // The Abbe number V = 1 / dispersion, infinite for none
    set abbeNumber(abbeNumber: number) {
        this.dispersion = 1 / abbeNumber;
    }

    get abbeNumber(): number {
        return 1 / this.dispersion;
    }
}

export class InstanceMaterial implements Material {
    // ColorR, ColorG, ColorB, EmissiveR, EmissiveG, EmissiveB, Roughness, Metallic, Transmission, IOR, AbsorptionR, AbsorptionG, AbsorptionB, SpecularTintR, SpecularTintG, SpecularTintB, SpecularLevel, TranslucentR, TranslucentG, TranslucentB, Velvet (0 Microfiber, 1 Ashikhmin), SheenR, SheenG, SheenB, SheenRoughness, Anisotropy, AnisotropicRotation, TangentSource (0 radial, 1 UV), the tangent surfaceAt writes once anisotropy shades, Dispersion, Coat, CoatRoughness, CoatIOR, CoatTintR, CoatTintG, CoatTintB, CoatNormalX, CoatNormalY, CoatNormalZ
    private readonly _materialFloatManager: BufferManager<Float32Array<ArrayBuffer>>;
    readonly materialArray: TypedArrayView<Float32Array<ArrayBuffer>>;

    constructor(materialFloatManager: BufferManager<Float32Array<ArrayBuffer>>, material: Material, closed: boolean) {
        this._materialFloatManager = materialFloatManager;
        this.materialArray = this._materialFloatManager.allocateArray([
            // Color
            material.color.x, material.color.y, material.color.z, 0,

            // Emissive
            material.emissive.x, material.emissive.y, material.emissive.z,
            // Roughness
            material.roughness,

            // Metallic
            material.metallic,
            // Transmission
            material.transmission,
            // IOR
            material.ior, 0,

            // Absorption
            material.absorption.x, material.absorption.y, material.absorption.z, 0,

            // Specular tint
            material.specularTint.x, material.specularTint.y, material.specularTint.z,
            // Specular level
            material.specularLevel,

            // Translucent
            material.translucent.x, material.translucent.y, material.translucent.z, 0,

            // Sheen
            material.sheen.x, material.sheen.y, material.sheen.z,
            // Sheen roughness
            material.sheenRoughness,

            // Anisotropy and its rotation
            material.anisotropy, material.anisotropicRotation, 0, 0,
            // Tangent, which the hit writes, until then whether it is the UV map's over Blender's default and whether the mesh is closed
            Number(material.tangentSource === "uv"), Number(closed), 0,
            // Velvet
            Number(material.velvet),

            // Dispersion, coat, its roughness and IOR
            material.dispersion, material.coat, material.coatRoughness, material.coatIor,
            // Coat tint
            material.coatTint.x, material.coatTint.y, material.coatTint.z, 0,
            // Coat normal
            material.coatNormal.x, material.coatNormal.y, material.coatNormal.z, 0
        ]);
    }

    destroy(): void {
        this._materialFloatManager.freeArray(this.materialArray);
    }

    set color(color: Vector<3>) {
        this.materialArray[0] = color.x;
        this.materialArray[1] = color.y;
        this.materialArray[2] = color.z;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(this.materialArray.byteOffset, 3);
    }

    get color(): Vector<3> {
        return new Vector<3>(this.materialArray[0] ?? 1, this.materialArray[1] ?? 1, this.materialArray[2] ?? 1);
    }

    set emissive(emissive: Vector<3>) {
        this.materialArray[4] = emissive.x;
        this.materialArray[5] = emissive.y;
        this.materialArray[6] = emissive.z;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(this.materialArray.byteOffset + 4 * this.materialArray.BYTES_PER_ELEMENT, 3);
    }

    get emissive(): Vector<3> {
        return new Vector<3>(this.materialArray[4] ?? 0, this.materialArray[5] ?? 0, this.materialArray[6] ?? 0);
    }

    set roughness(roughness: number) {
        this.materialArray[7] = roughness;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(this.materialArray.byteOffset + 7 * this.materialArray.BYTES_PER_ELEMENT, 1);
    }

    get roughness(): number {
        return this.materialArray[7] ?? 0.5;
    }

    set metallic(metallic: number) {
        this.materialArray[8] = metallic;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(this.materialArray.byteOffset + 8 * this.materialArray.BYTES_PER_ELEMENT, 1);
    }

    get metallic(): number {
        return this.materialArray[8] ?? 0;
    }

    set transmission(transmission: number) {
        this.materialArray[9] = transmission;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(this.materialArray.byteOffset + 9 * this.materialArray.BYTES_PER_ELEMENT, 1);
    }

    get transmission(): number {
        return this.materialArray[9] ?? 0;
    }

    set ior(ior: number) {
        this.materialArray[10] = ior;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(this.materialArray.byteOffset + 10 * this.materialArray.BYTES_PER_ELEMENT, 1);
    }

    get ior(): number {
        return this.materialArray[10] ?? 1.5;
    }

    set absorption(absorption: Vector<3>) {
        this.materialArray[12] = absorption.x;
        this.materialArray[13] = absorption.y;
        this.materialArray[14] = absorption.z;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(this.materialArray.byteOffset + 12 * this.materialArray.BYTES_PER_ELEMENT, 3);
    }

    get absorption(): Vector<3> {
        return new Vector<3>(this.materialArray[12] ?? 1, this.materialArray[13] ?? 1, this.materialArray[14] ?? 1);
    }

    set specularTint(specularTint: Vector<3>) {
        this.materialArray[16] = specularTint.x;
        this.materialArray[17] = specularTint.y;
        this.materialArray[18] = specularTint.z;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(this.materialArray.byteOffset + 16 * this.materialArray.BYTES_PER_ELEMENT, 3);
    }

    get specularTint(): Vector<3> {
        return new Vector<3>(this.materialArray[16] ?? 1, this.materialArray[17] ?? 1, this.materialArray[18] ?? 1);
    }

    set specularLevel(specularLevel: number) {
        this.materialArray[19] = specularLevel;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(this.materialArray.byteOffset + 19 * this.materialArray.BYTES_PER_ELEMENT, 1);
    }

    get specularLevel(): number {
        return this.materialArray[19] ?? 1;
    }

    set translucent(translucent: Vector<3>) {
        this.materialArray[20] = translucent.x;
        this.materialArray[21] = translucent.y;
        this.materialArray[22] = translucent.z;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(this.materialArray.byteOffset + 20 * this.materialArray.BYTES_PER_ELEMENT, 3);
    }

    get translucent(): Vector<3> {
        return new Vector<3>(this.materialArray[20] ?? 0, this.materialArray[21] ?? 0, this.materialArray[22] ?? 0);
    }

    set sheen(sheen: Vector<3>) {
        this.materialArray[24] = sheen.x;
        this.materialArray[25] = sheen.y;
        this.materialArray[26] = sheen.z;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(this.materialArray.byteOffset + 24 * this.materialArray.BYTES_PER_ELEMENT, 3);
    }

    get sheen(): Vector<3> {
        return new Vector<3>(this.materialArray[24] ?? 0, this.materialArray[25] ?? 0, this.materialArray[26] ?? 0);
    }

    set sheenRoughness(sheenRoughness: number) {
        this.materialArray[27] = sheenRoughness;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(this.materialArray.byteOffset + 27 * this.materialArray.BYTES_PER_ELEMENT, 1);
    }

    get sheenRoughness(): number {
        return this.materialArray[27] ?? 0.5;
    }

    set anisotropy(anisotropy: number) {
        this.materialArray[28] = anisotropy;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(this.materialArray.byteOffset + 28 * this.materialArray.BYTES_PER_ELEMENT, 1);
    }

    get anisotropy(): number {
        return this.materialArray[28] ?? 0;
    }

    set anisotropicRotation(anisotropicRotation: number) {
        this.materialArray[29] = anisotropicRotation;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(this.materialArray.byteOffset + 29 * this.materialArray.BYTES_PER_ELEMENT, 1);
    }

    get anisotropicRotation(): number {
        return this.materialArray[29] ?? 0;
    }

    set tangentSource(tangentSource: "radial" | "uv") {
        this.materialArray[32] = Number(tangentSource === "uv");
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(this.materialArray.byteOffset + 32 * this.materialArray.BYTES_PER_ELEMENT, 1);
    }

    get tangentSource(): "radial" | "uv" {
        return this.materialArray[32] === 1 ? "uv" : "radial";
    }

    set velvet(velvet: boolean) {
        this.materialArray[35] = Number(velvet);
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(this.materialArray.byteOffset + 35 * this.materialArray.BYTES_PER_ELEMENT, 1);
    }

    get velvet(): boolean {
        return this.materialArray[35] === 1;
    }

    set coat(coat: number) {
        this.materialArray[37] = coat;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(
            this.materialArray.byteOffset + 37 * this.materialArray.BYTES_PER_ELEMENT, 1);
    }

    get coat(): number {
        return this.materialArray[37] ?? 0;
    }

    set coatRoughness(coatRoughness: number) {
        this.materialArray[38] = coatRoughness;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(
            this.materialArray.byteOffset + 38 * this.materialArray.BYTES_PER_ELEMENT, 1);
    }

    get coatRoughness(): number {
        return this.materialArray[38] ?? 0.03;
    }

    set coatIor(coatIor: number) {
        this.materialArray[39] = coatIor;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(
            this.materialArray.byteOffset + 39 * this.materialArray.BYTES_PER_ELEMENT, 1);
    }

    get coatIor(): number {
        return this.materialArray[39] ?? 1.5;
    }

    set coatTint(coatTint: Vector<3>) {
        this.materialArray[40] = coatTint.x;
        this.materialArray[41] = coatTint.y;
        this.materialArray[42] = coatTint.z;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(
            this.materialArray.byteOffset + 40 * this.materialArray.BYTES_PER_ELEMENT, 3);
    }

    get coatTint(): Vector<3> {
        return new Vector<3>(this.materialArray[40] ?? 1, this.materialArray[41] ?? 1, this.materialArray[42] ?? 1);
    }

    set coatNormal(coatNormal: Vector<3>) {
        this.materialArray[44] = coatNormal.x;
        this.materialArray[45] = coatNormal.y;
        this.materialArray[46] = coatNormal.z;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(
            this.materialArray.byteOffset + 44 * this.materialArray.BYTES_PER_ELEMENT, 3);
    }

    get coatNormal(): Vector<3> {
        return new Vector<3>(this.materialArray[44] ?? 0, this.materialArray[45] ?? 0, this.materialArray[46] ?? 0);
    }

    set dispersion(dispersion: number) {
        this.materialArray[36] = dispersion;
        // Update gpu buffer if it exists
        this._materialFloatManager.gpuBufferManager?.update(this.materialArray.byteOffset + 36 * this.materialArray.BYTES_PER_ELEMENT, 1);
    }

    get dispersion(): number {
        return this.materialArray[36] ?? 0;
    }

    // The Abbe number V = 1 / dispersion, infinite for none
    set abbeNumber(abbeNumber: number) {
        this.dispersion = 1 / abbeNumber;
    }

    get abbeNumber(): number {
        return 1 / this.dispersion;
    }
}