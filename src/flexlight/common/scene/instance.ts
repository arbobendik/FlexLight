"use strict";

import { Scene } from "./scene";
import { Transform } from "./transform";
import { InstanceMaterial, Material } from "./material";
import { Prototype } from "./prototype";
import { AlbedoTexture, EmissiveTexture, MetallicTexture, NormalTexture, RoughnessTexture } from "./texture";

export class Instance {
    readonly scene: Scene;
    readonly prototype: Prototype;

    transform: Transform;
    _material: InstanceMaterial;
    // Cycles' Mix and Add Shaders flattened: up to four materials shaded together, each with its weight; none for a
    // surface of its material alone
    private _closures: Array<{ material: InstanceMaterial, weight: number }> = [];

    // Texture instances
    albedo: AlbedoTexture | undefined = undefined;
    normal: NormalTexture | undefined = undefined;
    emissive: EmissiveTexture | undefined = undefined;
    roughness: RoughnessTexture | undefined = undefined;
    metallic: MetallicTexture | undefined = undefined;

    constructor(scene: Scene, prototype: Prototype) {
        // Set scene
        this.scene = scene;
        // Set prototype
        this.prototype = prototype;
        // Set transform
        this.transform = new Transform(scene.instanceTransformManager);
        // Set material
        this._material = new InstanceMaterial(scene.instanceMaterialManager, prototype.material);
    }

    set material(material: Material) {
        // Set all material properties to instance material
        this._material.color = material.color;
        this._material.emissive = material.emissive;
        this._material.roughness = material.roughness;
        this._material.metallic = material.metallic;
        this._material.transmission = material.transmission;
        this._material.ior = material.ior;
        this._material.absorption = material.absorption;
        this._material.specularTint = material.specularTint;
        this._material.specularLevel = material.specularLevel;
        this._material.translucent = material.translucent;
        this._material.sheen = material.sheen;
        this._material.sheenRoughness = material.sheenRoughness;
        this._material.velvet = material.velvet;
        this._material.coat = material.coat;
        this._material.coatRoughness = material.coatRoughness;
        this._material.coatIor = material.coatIor;
        this._material.coatTint = material.coatTint;
        this._material.coatNormal = material.coatNormal;
        this._material.anisotropy = material.anisotropy;
        this._material.anisotropicRotation = material.anisotropicRotation;
        this._material.tangentSource = material.tangentSource;
        this._material.dispersion = material.dispersion;
    }

    get material(): Material {
        return this._material;
    }

    set closures(closures: Array<{ material: Material, weight: number }>) {
        for (const closure of this._closures) closure.material.destroy();
        this._closures = closures.slice(0, 4).map(({ material, weight }) =>
            ({ material: new InstanceMaterial(this.scene.closureSourceManager, material), weight }));
    }

    get closures(): Array<{ material: InstanceMaterial, weight: number }> {
        return this._closures;
    }

    destroy(): void {
        this.transform?.destroy();
        this._material.destroy();
        for (const closure of this._closures) closure.material.destroy();
    }
}