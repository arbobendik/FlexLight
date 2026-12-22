"use strict";

import { Scene } from "./scene";
import { Transform } from "./transform";
import { InstanceMaterial, Material } from "./material";
import { Prototype } from "./prototype";
import { AlbedoTexture, EmissiveTexture, MetallicTexture, NormalTexture, RoughnessTexture } from "./texture";

const MATERIAL_PROPERTIES = Object.keys(new Material()) as Array<keyof Material>;

export class Instance {
    readonly scene: Scene;
    readonly prototype: Prototype;

    transform: Transform;
    _material: InstanceMaterial;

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
        this._material = new InstanceMaterial(scene.instanceMaterialManager, prototype.material, prototype.closed);
    }

    set material(material: Material) {
        // Set all material properties to instance material
        for (const property of MATERIAL_PROPERTIES) (this._material as any)[property] = material[property];
    }

    get material(): Material {
        return this._material;
    }

    destroy(): void {
        this.transform?.destroy();
        this._material.destroy();
    }
}