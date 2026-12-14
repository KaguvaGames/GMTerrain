/// @desc The page in 3D
if (scene != undefined)
{
    var _view = matrix_get(matrix_view), _projection = matrix_get(matrix_projection);
    scene.draw();
    matrix_set(matrix_view, _view);
    matrix_set(matrix_projection, _projection);
    gpu_set_ztestenable(false);
    gpu_set_zwriteenable(false);
}
