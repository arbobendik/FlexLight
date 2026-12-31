"use strict";

import { BufferManager } from "../buffer/buffer-manager";
import { TypedArrayView } from "../buffer/typed-array-view";
import { Vector, Matrix, IdentityMatrix, moore_penrose, ZeroVector, SphericalRotationMatrix, vector_scale, matrix_mul, normalize } from "../lib/math";



export class Transform {
  // M11 M12 M13 M21 M22 M23 M31 M32 M33 X Y Z S
  // private static _instanceFloatManager = new BufferManager(Float32Array);
  //static get transformManager () { return Transform._instanceFloatManager; }
  private readonly _instanceFloatManager;
  readonly transformArray: TypedArrayView<Float32Array<ArrayBuffer>>;

  // Add one identity matrix transform at position 0 to default to.
  // static readonly DEFAULT_TRANSFORM: Transform = new Transform();

  private _rotationMatrix: Matrix<3, 3>;
  private _position: Vector<3>;
  private _scaleVector: Vector<3>;

  private updateMatrix(): void {
    // const matrix: Matrix<3, 3> = matrix_mul(this._rotationMatrix, new Matrix(
    //   [this._scaleVector.x, 0, 0],
    //   [0, this._scaleVector.y, 0],
    //   [0, 0, this._scaleVector.z]
    // ));
    const matrix: Matrix<3, 3> = this.matrix;
    // Compute inverse matrix
    const inverse: Matrix<3, 3> = moore_penrose(matrix);
    // Set transform array
    this.transformArray.set(matrix[0]!, 0);
    this.transformArray.set(matrix[1]!, 4);
    this.transformArray.set(matrix[2]!, 8);
    // Set inverse rotation matrix
    this.transformArray.set(inverse[0]!, 16);
    this.transformArray.set(inverse[1]!, 20);
    this.transformArray.set(inverse[2]!, 24);
    // Update gpu buffer if it exists
    // For matrix and inverse matrix
    this._instanceFloatManager.gpuBufferManager?.update(this.transformArray.byteOffset, 12);
    this._instanceFloatManager.gpuBufferManager?.update(this.transformArray.byteOffset + 16 * this.transformArray.BYTES_PER_ELEMENT, 12);
  }
  
  set rotationMatrix(matrix: Matrix<3, 3>) {
    // Set rotation matrix
    this._rotationMatrix = matrix;
    this.updateMatrix();
  }

  get rotationMatrix(): Matrix<3, 3> {
    return this._rotationMatrix;
  }

  get matrix(): Matrix<3, 3> {
    // Rows upload as GPU columns (M_gpu = matrix^T), so S * R yields M_gpu = R^T * S (local scale before rotation)
    return matrix_mul(new Matrix<3, 3>(
      [this._scaleVector.x, 0, 0],
      [0, this._scaleVector.y, 0],
      [0, 0, this._scaleVector.z]
    ), this._rotationMatrix);
  }

  set position(position: Vector<3> ) {
    this._position = position;
    this.transformArray.set(this._position, 12);
    this.transformArray.set(vector_scale(this._position, - 1), 28);
    // console.log("TRANSFORM ARRAY", Array.from(... this.transformArray));
    // Update gpu buffer if it exists for position and negative position
    this._instanceFloatManager.gpuBufferManager?.update(this.transformArray.byteOffset + 12 * this.transformArray.BYTES_PER_ELEMENT, 4);
    this._instanceFloatManager.gpuBufferManager?.update(this.transformArray.byteOffset + 28 * this.transformArray.BYTES_PER_ELEMENT, 4);
  }

  move (x: number, y: number, z: number): void {
    this.position = new Vector(x, y, z);
  }

  get position(): Vector<3> {
    return this._position;
  }

  scale (s: number | Vector<3>): void {
    if (s instanceof Vector) {
      this._scaleVector = s;
    } else {
      this._scaleVector = new Vector(s, s, s);
    }
    this.updateMatrix();
  }

  scaleX (x: number): void {
    this._scaleVector.x = x;
    this.updateMatrix();
  }

  scaleY (y: number): void {
    this._scaleVector.y = y;
    this.updateMatrix();
  }

  scaleZ (z: number): void {
    this._scaleVector.z = z;
    this.updateMatrix();
  }

  get scaleVector(): Vector<3> {
    return this._scaleVector;
  }

  set scaleVector(scaleVector: Vector<3>) {
    this.scale(scaleVector);
  }

  rotateAxis (normal: Vector<3>, theta: number): void {
    let n: Vector<3> = normal;
    let sT: number = Math.sin(theta);
    let cT: number = Math.cos(theta);
    this._rotationMatrix = new Matrix(
      [n.x * n.x * (1 - cT) + cT,          n.x * n.y * (1 - cT) - n.z * sT,    n.x * n.z * (1 - cT) + n.y * sT],
      [n.x * n.y * (1 - cT) + n.z * sT,    n.y * n.y * (1 - cT) + cT,          n.y * n.z * (1 - cT) - n.x * sT],
      [n.x * n.z * (1 - cT) - n.y * sT,    n.y * n.z * (1 - cT) + n.x * sT,    n.z * n.z * (1 - cT) + cT]
    );
    this.updateMatrix();
  }

  rotateDirection(direction: Vector<3>): void {
    // Ensure the vector is normalized
    const normalized = normalize(direction);
    // Calculate yaw (horizontal angle, left/right)
    const yaw = Math.atan2(normalized.x, - normalized.z);
    // Calculate pitch (vertical angle, up/down)
    const pitch = Math.asin(Math.min(Math.max(normalized.y, -1), 1)) - Math.PI / 2;

    this.rotateSpherical(yaw, pitch);
  }

  rotateSpherical (theta: number, psi: number): void {
    this._rotationMatrix = new SphericalRotationMatrix(theta, psi);
    this.updateMatrix();
  }

  constructor (instanceFloatManager: BufferManager<Float32Array<ArrayBuffer>>) {
    this._instanceFloatManager = instanceFloatManager;
    // Default to identity matrix.
    this._rotationMatrix = new IdentityMatrix(3);
    this._position = new ZeroVector(3);
    this._scaleVector = new Vector(1, 1, 1);
    // Assign next larger available number.
    this.transformArray = this._instanceFloatManager.allocateArray([
      // rotation matrix
      1, 0, 0, 0,
      0, 1, 0, 0,
      0, 0, 1, 0,
      // position
      0, 0, 0, 0,
      // inverse rotation matrix
      1, 0, 0, 0,
      0, 1, 0, 0,
      0, 0, 1, 0,
      // negative position
      0, 0, 0, 0
    ]);
    // Update gpu buffer if it exists
    // this._instanceFloatManager.gpuBufferManager?.update(this.transformArray.byteOffset, 32);
  }
  
  destroy (): void {
    this._instanceFloatManager.freeArray(this.transformArray);
  }
}
