'use strict';

import { Matrix, Vector, vector_scale, ZeroVector } from '../lib/math.js';


export class Camera {
  // Camera and frustrum settings
  position: Vector<3> = new ZeroVector(3);
  direction: Vector<2> = new ZeroVector(2);
  fov: number = 60;

  // Rotation from the world to the camera, scaled to the field of view, of an image as many times as wide as high as aspect says
  viewMatrix(aspect: number, jitter: { x: number, y: number }): Matrix<3, 3> {
    const fov_x_rad: number = this.fov * Math.PI / 180.0;
    const focal_x: number = 1.0 / Math.tan(fov_x_rad / 2.0);
    const focal_y: number = focal_x * aspect;
    const cos_x: number = Math.cos(this.direction.x + jitter.x);
    const sin_x: number = Math.sin(this.direction.x + jitter.x);
    const cos_y: number = Math.cos(this.direction.y + jitter.y);
    const sin_y: number = Math.sin(this.direction.y + jitter.y);
    // Camera basis vectors in world space, rows of the matrix.
    const right_vec: Vector<3> = new Vector<3>(cos_x, 0, -sin_x);
    const up_vec: Vector<3> = new Vector<3>(-sin_x * sin_y, cos_y, -cos_x * sin_y);
    const forward_vec: Vector<3> = new Vector<3>(sin_x * cos_y, sin_y, cos_x * cos_y);
    return new Matrix<3, 3>(vector_scale(right_vec, focal_x), vector_scale(up_vec, focal_y), vector_scale(forward_vec, -1));
  }
}
