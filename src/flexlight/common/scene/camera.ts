'use strict';

import { Matrix, Vector, vector_add, vector_scale, ZeroVector } from '../lib/math.js';


export class Camera {
  // Camera and frustrum settings
  position: Vector<3> = new ZeroVector(3);
  direction: Vector<2> = new ZeroVector(2);
  fov: number = 60;

  // From world space to the picture of the given ratio of width to height, moved in it by the jitter
  viewMatrix (aspect: number, jitter: { x: number, y: number }): Matrix<3, 3> {
    // Calculate projection matrix
    // let dir = { x: this.camera.direction.x, y: this.camera.direction.y };
    const fov_x_rad: number = this.fov * Math.PI / 180.0;
    const focal_x: number = 1.0 / Math.tan(fov_x_rad / 2.0);
    const focal_y: number = focal_x * aspect;
    // 2. View matrix (camera orientation)
    const cos_x: number = Math.cos(this.direction.x);
    const sin_x: number = Math.sin(this.direction.x);
    const cos_y: number = Math.cos(this.direction.y);
    const sin_y: number = Math.sin(this.direction.y);
    // Camera basis vectors in world space.
    const right_vec: Vector<3> = new Vector<3>(cos_x, 0, -sin_x);
    const up_vec: Vector<3> = new Vector<3>(-sin_x * sin_y, cos_y, -cos_x * sin_y);
    const forward_vec: Vector<3> = new Vector<3>(sin_x * cos_y, sin_y, cos_x * cos_y);

    // World-to-camera rotation matrix has camera basis vectors as rows.
    const worldToCamera: Matrix<3, 3> = new Matrix<3, 3>(
      right_vec,
      up_vec,
      vector_scale(forward_vec, -1)
    );

    return new Matrix<3, 3>(
      vector_add(vector_scale(worldToCamera[0]!, focal_x), vector_scale(worldToCamera[2]!, jitter.x)),
      vector_add(vector_scale(worldToCamera[1]!, focal_y), vector_scale(worldToCamera[2]!, jitter.y)),
      worldToCamera[2]!
    );
  }
}
