// GMTerrain helpers written in GML. Part of the extension: copy this script with GMTerrain_API, ExtensionCore_api and the shaders
// shd_terrain and shd_terrain_lite.
//
//   view = terrain_view_create(terrain, [grass, rock, sand, snow]);     // Create event
//   terrain_view_update(view, cam_x, cam_y, cam_z, view_matrix, projection_matrix);   // once a frame, before drawing
//   terrain_view_draw(view);                                            // Draw event, with the 3D camera set
//   terrain_view_destroy(view);                                         // Clean Up event
//
// docs/DRAWING.md explains what they do, for games that draw the land in their own way.

if (os_type == os_android || os_type == os_ios) __terrain_set_save_area(game_save_id);

/// @func terrain_scratch(size)
/// @desc A buffer of at least `size` bytes, shared by all helpers: use what you read before the next helper runs. Don't delete it, and
///       ask for it again each time: it is replaced when it has to grow.
/// @param {Real} size bytes
/// @returns {Id.Buffer}
function terrain_scratch(_size)
{
    static _buffer = -1;
    if (_buffer == -1 || buffer_get_size(_buffer) < _size)
    {
        if (_buffer != -1) buffer_delete(_buffer);
        _buffer = __terrain_buffer(max(65536, _size + (_size >> 1)));
    }
    return _buffer;
}

/// A buffer whose "used size" is all of it: the extension's writes don't move that size, and GameMaker copies only what is used
function __terrain_buffer(_size)
{
    var _b = buffer_create(_size, buffer_fixed, 1);
    buffer_fill(_b, 0, buffer_u8, 0, _size);
    return _b;
}

/// @func terrain_result_buffer()
/// @desc The last result (terrain_scatter, terrain_bake, terrain_mesh_build, terrain_save_result...) as a new buffer of exactly its size.
///       Delete it when you are done. -1 if there is none.
/// @returns {Id.Buffer}
function terrain_result_buffer()
{
    var _n = terrain_result_size();
    if (_n <= 0) return -1;
    var _b = __terrain_buffer(_n);
    terrain_result_read(_b, 0);
    return _b;
}

/// @func terrain_load_png(terrain, path, low, high)
/// @desc terrain_import_png from an included file or one in the save area. On HTML5 only included files that are already there can be read.
/// @returns {Real} TerrainError
function terrain_load_png(_terrain, _path, _low, _high)
{
    var _b = buffer_load(_path);
    if (_b == -1) return TerrainError.NotFound;
    var _r = terrain_import_png(_terrain, _b, 0, buffer_get_size(_b), _low, _high);
    buffer_delete(_b);
    return _r;
}

/// @func terrain_load_raw(terrain, path, format, width, height, low, high)
/// @desc terrain_import from a RAW file: only numbers, no header. format: TerrainFormat
/// @returns {Real} TerrainError
function terrain_load_raw(_terrain, _path, _format, _width, _height, _low, _high)
{
    var _b = buffer_load(_path);
    if (_b == -1) return TerrainError.NotFound;
    var _r = terrain_import(_terrain, _b, 0, _format, _width, _height, _low, _high);
    buffer_delete(_b);
    return _r;
}

// ---------------------------------------------------------------------------------------------------------------------
// Drawing the land
// ---------------------------------------------------------------------------------------------------------------------

/// @func terrain_projection(fov, aspect, near, far)
/// @desc A projection matrix for a world where z goes up, to use with matrix_build_lookat(..., 0, 0, 1). The picture is the right way up
///       and the culling (cull_counterclockwise) the same on every platform: matrix_build_projection_perspective_fov needs a positive
///       fov and aspect in a Windows game, and negative ones everywhere else.
/// @param {Real} fov degrees from the top to the bottom of the picture
/// @param {Real} aspect width / height
/// @param {Real} near
/// @param {Real} far
/// @returns {Array<Real>}
function terrain_projection(_fov, _aspect, _near, _far)
{
    var _way = os_type == os_windows && os_browser == browser_not_a_browser ? 1 : -1;
    return matrix_build_projection_perspective_fov(_way * _fov, _way * _aspect, _near, _far);
}

/// @func terrain_view_create(terrain, grounds)
/// @desc What draws a terrain. Change its fields at any time:
///         grounds      4 textures (sprite_get_texture) of layers 0 to 3, each on its own texture page (the sprite's "Separate texture page")
///                      and in a texture group that generates mipmaps: without them the land far away is grainy
///         mip_filter   tf_linear, or tf_anisotropic: sharper at a flat angle, more work for the graphics chip
///         sizes        [units] that each texture covers before it repeats
///         shader       shd_terrain, shd_terrain_lite (for phones) or your own with the same uniforms
///         prepare      a function that is called right after the shader is set: for uniforms and textures of your own shader
///         sun, sun_colour, ambient     direction the light comes from [x, y, z]; colours [r, g, b]
///         fog_colour, fog_start, fog_end   units; fog_end 0 = no fog
///         cliff        0 to 1: how steep land must be for layer 1 (rock) to be projected from the side. 0 = never
///         brush        [x, y, radius, strength]: a ring on the land, to show where an editor's brush is. Radius 0 = none
/// @param {Real} terrain
/// @param {Array<Pointer.Texture>} grounds
/// @returns {Struct.TerrainView}
function terrain_view_create(_terrain, _grounds) { return new TerrainView(_terrain, _grounds); }

/// @func terrain_view_update(view, x, y, z, view_matrix, projection_matrix)
/// @desc Once a frame, before drawing: also calls terrain_update. Not between draw calls of a surface you set
/// @param {Struct.TerrainView} view
/// @param {Real} x the camera
/// @param {Real} y
/// @param {Real} z
/// @param {Array<Real>} view_matrix matrix_build_lookat(...)
/// @param {Array<Real>} projection_matrix terrain_projection(...)
/// @returns {Bool} true when there is something to draw
function terrain_view_update(_view, _x, _y, _z, _view_matrix, _projection_matrix) { return _view.update(_x, _y, _z, _view_matrix, _projection_matrix); }

/// @func terrain_view_draw(view)
/// @param {Struct.TerrainView} view
function terrain_view_draw(_view) { _view.draw(); }

/// @func terrain_view_destroy(view)
/// @param {Struct.TerrainView} view
function terrain_view_destroy(_view) { _view.destroy(); }

/// The vertex format of the land: x, y in points of the mesh's level, height, height in the next level
function __terrain_format()
{
    static _format = undefined;
    if (_format == undefined)
    {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_custom(vertex_type_float1, vertex_usage_texcoord);
        _format = vertex_format_end();
    }
    return _format;
}

/// Where the uniforms of a shader are: looked up once
function __terrain_uniforms(_shader)
{
    static _all = {};
    var _key = string(real(_shader));
    if (!variable_struct_exists(_all, _key))
    {
        var _u = {};
        _u.lod = shader_get_uniform(_shader, "u_lod");
        _u.camera = shader_get_uniform(_shader, "u_camera");
        _u.middle = shader_get_uniform(_shader, "u_middle");
        _u.eye = shader_get_uniform(_shader, "u_eye");
        _u.near = shader_get_uniform(_shader, "u_near");
        _u.near_info = shader_get_uniform(_shader, "u_near_info");
        _u.far = shader_get_uniform(_shader, "u_far");
        _u.sizes = shader_get_uniform(_shader, "u_sizes");
        _u.sun = shader_get_uniform(_shader, "u_sun");
        _u.sun_colour = shader_get_uniform(_shader, "u_sun_colour");
        _u.ambient = shader_get_uniform(_shader, "u_ambient");
        _u.fog_colour = shader_get_uniform(_shader, "u_fog_colour");
        _u.fog = shader_get_uniform(_shader, "u_fog");
        _u.brush = shader_get_uniform(_shader, "u_brush");
        _u.ground1 = shader_get_sampler_index(_shader, "u_ground1");
        _u.ground2 = shader_get_sampler_index(_shader, "u_ground2");
        _u.ground3 = shader_get_sampler_index(_shader, "u_ground3");
        _u.layers_near = shader_get_sampler_index(_shader, "u_layers_near");
        _u.layers_far = shader_get_sampler_index(_shader, "u_layers_far");
        _u.normals_near = shader_get_sampler_index(_shader, "u_normals_near");
        _u.normals_far = shader_get_sampler_index(_shader, "u_normals_far");
        variable_struct_set(_all, _key, _u);
    }
    return variable_struct_get(_all, _key);
}

/// A surface with a part of the map (terrain_texture_create), kept up to date
function __TerrainMap(_terrain, _kind, _size, _level) constructor
{
    terrain = _terrain;
    number = terrain_texture_create(_terrain, _kind, _size, _level);
    var _i = terrain_texture_get_info(_terrain, number);
    width = _i.width;
    height = _i.height;
    level = _i.level;
    whole = _i.whole;
    radius = 0;
    surface = -1;
    // a small surface that the blocks go through. Each map has its own: HTML5 draws from it later than it says
    __strip = -1;
    __blocks = -1;
    // the bytes of the whole texture: on a Pixel 9 buffer_set_surface reads them after it returns, so they stay a few frames
    __all = -1;
    __all_frames = 0;

    static BLOCKS = 16; // at most, in one frame

    /// Copies what is new into the surface
    static update = function(_x, _y, _blocks)
    {
        if (!whole) terrain_texture_move(terrain, number, _x, _y);
        if (__all != -1 && ++__all_frames > 3) { buffer_delete(__all); __all = -1; }
        if (!surface_exists(surface))
        {
            var _depth = surface_get_depth_disable();
            surface_depth_disable(true);
            surface = surface_create(width, height);
            surface_depth_disable(_depth);
            if (__all == -1) __all = __terrain_buffer(width * height * 4);
            __all_frames = 0;
            terrain_texture_take_all(terrain, number, __all);
            buffer_set_surface(__all, surface, 0);
        }
        else
        {
            if (__blocks == -1) __blocks = __terrain_buffer(BLOCKS * (16384 + 8));
            var _buffer = __blocks, _n = terrain_texture_take(terrain, number, _buffer, min(BLOCKS, _blocks));
            if (_n > 0)
            {
                if (!surface_exists(__strip))
                {
                    var _d = surface_get_depth_disable();
                    surface_depth_disable(true);
                    __strip = surface_create(64, 64 * BLOCKS);
                    surface_depth_disable(_d);
                }
                buffer_set_surface(_buffer, __strip, 0);
                var _blend = gpu_get_blendenable(), _filter = gpu_get_texfilter(), _test = gpu_get_ztestenable(), _write = gpu_get_zwriteenable();
                var _cull = gpu_get_cullmode(), _fog = gpu_get_fog(), _world = matrix_get(matrix_world), _at = min(BLOCKS, _blocks) * 16384;
                gpu_set_blendenable(false);
                gpu_set_texfilter(false);
                gpu_set_ztestenable(false);
                gpu_set_zwriteenable(false);
                gpu_set_cullmode(cull_noculling);
                gpu_set_fog(false, c_black, 0, 1);
                matrix_set(matrix_world, matrix_build_identity());
                surface_set_target(surface);
                for (var _i = 0; _i < _n; _i++)
                    draw_surface_part_ext(__strip, 0, _i * 64, 64, 64, buffer_peek(_buffer, _at + _i * 8, buffer_s32), buffer_peek(_buffer, _at + _i * 8 + 4, buffer_s32), 1, 1, c_white, 1);
                draw_flush();
                surface_reset_target();
                matrix_set(matrix_world, _world);
                gpu_set_fog(_fog[0], _fog[1], _fog[2], _fog[3]);
                gpu_set_cullmode(_cull);
                gpu_set_zwriteenable(_write);
                gpu_set_ztestenable(_test);
                gpu_set_texfilter(_filter);
                gpu_set_blendenable(_blend);
            }
        }
        radius = whole ? 1000000000 : terrain_texture_get_info(terrain, number).radius;
    };

    static texture = function() { return surface_get_texture(surface); };

    static destroy = function()
    {
        if (surface_exists(surface)) surface_free(surface);
        if (surface_exists(__strip)) surface_free(__strip);
        if (__blocks != -1) buffer_delete(__blocks);
        __blocks = -1;
        if (__all != -1) buffer_delete(__all);
        __all = -1;
        if (terrain_exists(terrain)) terrain_texture_destroy(terrain, number);
    };
}

/// See terrain_view_create
function TerrainView(_terrain, _grounds) constructor
{
    terrain = _terrain;
    grounds = _grounds;
    sizes = [6, 12, 5, 8];
    shader = shd_terrain;
    prepare = undefined;
    sun = [0.5, -0.4, 0.75];
    sun_colour = [1.05, 1, 0.9];
    ambient = [0.34, 0.39, 0.47];
    fog_colour = [0.7, 0.8, 0.9];
    fog_start = 0;
    fog_end = 0;
    cliff = 0.75;
    brush = [0, 0, 0, 0];
    mip_filter = tf_linear;
    near_size = 1024;      // texels of the textures that follow the camera. Set it before the first terrain_view_update
    far_size = 1024;       // at most, of those with the whole map
    blocks_per_frame = 12; // of 64 x 64 texels, copied into each texture in one frame
    work_ms = 3;           // milliseconds a frame for tiles and meshes, where there are no threads
    wait_first = true;     // the first frame makes everything it needs, however long it takes (a map from a file waits for it, too)

    info = undefined;      // TerrainInfo of the moment the map was ready
    draws = 0;             // of the last update
    triangles = 0;
    missing = 0;           // pieces that are still coarser than they should be
    changes = undefined;   // TerrainArea of the last update: what was edited since the one before
    buffers = [];          // a vertex buffer for each mesh
    counts = [];
    camera = [0, 0, 0];
    near_layers = undefined; near_normals = undefined; far_layers = undefined; far_normals = undefined;
    __list = -1;
    __first = true;

    static __start = function()
    {
        info = terrain_get_info(terrain);
        __list = __terrain_buffer(272 + 16 * 1024);
        __upload = __terrain_buffer(terrain_lod_max_bytes(terrain));
        var _most = max(info.cells_x, info.cells_y), _level = 0;
        if (_most <= near_size)
        {
            // one texture has it all
            near_layers = new __TerrainMap(terrain, TerrainTexture.Layers1, 0, 0);
            near_normals = new __TerrainMap(terrain, TerrainTexture.Normals, 0, 0);
            far_layers = near_layers;
            far_normals = near_normals;
        }
        else
        {
            while ((_most >> _level) > far_size && _level < info.levels - 1) _level++;
            near_layers = new __TerrainMap(terrain, TerrainTexture.Layers1, near_size, 0);
            near_normals = new __TerrainMap(terrain, TerrainTexture.Normals, near_size, 0);
            far_layers = new __TerrainMap(terrain, TerrainTexture.Layers1, 0, _level);
            far_normals = new __TerrainMap(terrain, TerrainTexture.Normals, 0, _level);
        }
    };

    static update = function(_x, _y, _z, _view_matrix, _projection_matrix)
    {
        terrain_update(terrain, work_ms);
        if (info == undefined)
        {
            if (!terrain_is_ready(terrain)) return false;
            __start();
        }
        changes = terrain_take_changes(terrain);

        // which meshes
        for (var _i = 0; _i < 16; _i++)
        {
            buffer_poke(__list, _i * 4, buffer_f32, _view_matrix[_i]);
            buffer_poke(__list, 64 + _i * 4, buffer_f32, _projection_matrix[_i]);
        }
        var _wait = __first && wait_first;
        draws = terrain_lod_select(terrain, _x, _y, _z, __list, _wait);
        if (draws == TerrainError.BufferTooSmall)
        {
            var _more = __terrain_buffer(buffer_get_size(__list) * 4);
            buffer_copy(__list, 0, 128, _more, 0);
            buffer_delete(__list);
            __list = _more;
            draws = terrain_lod_select(terrain, _x, _y, _z, __list, _wait);
        }
        if (draws < 0) { draws = 0; return false; }
        missing = buffer_peek(__list, 140, buffer_s32);

        // new meshes become vertex buffers
        var _format = __terrain_format();
        for (var _slot = terrain_lod_take_dropped(terrain); _slot >= 0; _slot = terrain_lod_take_dropped(terrain)) __free(_slot);
        while (terrain_lod_take(terrain, __upload))
        {
            var _slot = buffer_peek(__upload, 0, buffer_s32), _n = buffer_peek(__upload, 4, buffer_s32);
            __free(_slot);
            if (_n > 0)
            {
                var _vb = vertex_create_buffer_from_buffer_ext(__upload, _format, 16, _n);
                vertex_freeze(_vb);
                buffers[_slot] = _vb;
            }
        }

        // textures
        var _blocks = __first ? 1024 : blocks_per_frame;
        near_layers.update(_x, _y, _blocks);
        near_normals.update(_x, _y, _blocks);
        if (far_layers != near_layers)
        {
            far_layers.update(_x, _y, 4);
            far_normals.update(_x, _y, 4);
        }
        camera[0] = _x; camera[1] = _y; camera[2] = _z;
        __first = false;
        return true;
    };

    static __free = function(_slot)
    {
        while (array_length(buffers) <= _slot) array_push(buffers, -1);
        if (buffers[_slot] != -1) vertex_delete_buffer(buffers[_slot]);
        buffers[_slot] = -1;
    };

    static draw = function()
    {
        if (info == undefined || !surface_exists(near_layers.surface) || !surface_exists(near_normals.surface) || !surface_exists(far_layers.surface) || !surface_exists(far_normals.surface)) return;
        var _u = __terrain_uniforms(shader), _cell = info.cell_size, _old = shader_current();
        shader_set(shader);
        shader_set_uniform_f(_u.camera, camera[0], camera[1], buffer_peek(__list, 136, buffer_f32), _cell);
        shader_set_uniform_f(_u.middle, camera[0], camera[1], _cell);
        shader_set_uniform_f(_u.eye, camera[0], camera[1], camera[2]);
        // units -> texture coordinates: scale, and half a texel
        var _near = 1 / (_cell * power(2, near_layers.level)), _far = 1 / (_cell * power(2, far_layers.level));
        shader_set_uniform_f(_u.near, _near / near_layers.width, _near / near_layers.height, 0.5 / near_layers.width, 0.5 / near_layers.height);
        shader_set_uniform_f(_u.far, _far / far_layers.width, _far / far_layers.height, 0.5 / far_layers.width, 0.5 / far_layers.height);
        // the near textures are right up to here; the far ones take over before. A small map has only far ones, which end at the map's border
        shader_set_uniform_f(_u.near_info, near_layers.whole ? 0 : max(0, min(near_layers.radius, near_normals.radius)) / _cell, cliff);
        shader_set_uniform_f(_u.sizes, 1 / sizes[0], 1 / sizes[1], 1 / sizes[2], 1 / sizes[3]);
        var _l = sqrt(sun[0] * sun[0] + sun[1] * sun[1] + sun[2] * sun[2]);
        shader_set_uniform_f(_u.sun, sun[0] / _l, sun[1] / _l, sun[2] / _l);
        shader_set_uniform_f(_u.sun_colour, sun_colour[0], sun_colour[1], sun_colour[2]);
        shader_set_uniform_f(_u.ambient, ambient[0], ambient[1], ambient[2]);
        shader_set_uniform_f(_u.fog_colour, fog_colour[0], fog_colour[1], fog_colour[2]);
        shader_set_uniform_f(_u.fog, fog_start, fog_end > fog_start ? 1 / (fog_end - fog_start) : 0);
        shader_set_uniform_f(_u.brush, brush[0], brush[1], brush[2], brush[3]);
        texture_set_stage(_u.ground1, grounds[1]);
        texture_set_stage(_u.ground2, grounds[2]);
        texture_set_stage(_u.ground3, grounds[3]);
        texture_set_stage(_u.layers_near, near_layers.texture());
        texture_set_stage(_u.layers_far, far_layers.texture());
        texture_set_stage(_u.normals_near, near_normals.texture());
        texture_set_stage(_u.normals_far, far_normals.texture());
        if (prepare != undefined) prepare();
        var _repeat = gpu_get_texrepeat(), _filter = gpu_get_texfilter(), _mip = gpu_get_tex_mip_filter();
        gpu_set_tex_mip_filter(mip_filter);
        gpu_set_texfilter(true);
        gpu_set_texrepeat(true);

        var _level = -1, _tex = grounds[0];
        triangles = 0;
        for (var _i = 0; _i < draws; _i++)
        {
            var _p = 272 + _i * 16, _slot = buffer_peek(__list, _p, buffer_s32), _l2 = buffer_peek(__list, _p + 4, buffer_s32);
            if (_slot >= array_length(buffers) || buffers[_slot] == -1) continue;
            if (_l2 != _level)
            {
                _level = _l2;
                var _end = buffer_peek(__list, 144 + _l2 * 8, buffer_f32), _start = buffer_peek(__list, 148 + _l2 * 8, buffer_f32);
                shader_set_uniform_f(_u.lod, _cell * power(2, _l2), _start, 1 / (_end - _start));
            }
            var _n = buffer_peek(__list, _p + 12, buffer_s32);
            vertex_submit_ext(buffers[_slot], pr_trianglestrip, _tex, buffer_peek(__list, _p + 8, buffer_s32), _n);
            triangles += _n - 2;
        }
        // let go of the textures before repeat goes off again: on a Pixel 9 a ground that stayed bound kept "no repeat" in the next frame.
        // Not in a browser: there texture_set_stage wants a real texture (-1 stops the game), and WebGL never needed it
        if (os_browser == browser_not_a_browser)
        {
            texture_set_stage(_u.ground1, -1);
            texture_set_stage(_u.ground2, -1);
            texture_set_stage(_u.ground3, -1);
            texture_set_stage(_u.layers_near, -1);
            texture_set_stage(_u.layers_far, -1);
            texture_set_stage(_u.normals_near, -1);
            texture_set_stage(_u.normals_far, -1);
        }
        gpu_set_texrepeat(_repeat);
        gpu_set_texfilter(_filter);
        gpu_set_tex_mip_filter(_mip);
        if (_old == -1) shader_reset(); else shader_set(_old);
    };

    /// Makes every vertex buffer and texture again
    static reset = function()
    {
        for (var _i = 0; _i < array_length(buffers); _i++) if (buffers[_i] != -1) vertex_delete_buffer(buffers[_i]);
        buffers = [];
        if (info != undefined)
        {
            near_layers.destroy();
            near_normals.destroy();
            if (far_layers != near_layers) { far_layers.destroy(); far_normals.destroy(); }
            buffer_delete(__list);
            buffer_delete(__upload);
        }
        info = undefined;
        __first = true;
        if (terrain_exists(terrain)) terrain_lod_reset(terrain);
    };

    static destroy = function() { reset(); };
}

// ---------------------------------------------------------------------------------------------------------------------
// Grass, trees, rocks
// ---------------------------------------------------------------------------------------------------------------------

/// @func terrain_props_create(view, model, stride, format, options, distance)
/// @desc Many copies of one model on the land by rule, in square pieces around the camera that come and go. They follow edits of the land.
///       Fields: lean 0 to 1 (0 = upright, 1 = along the ground), normals (the model has a normal after its position), piece (units),
///       per_frame (pieces made in one frame), area [x1, y1, x2, y2] or undefined.
/// @param {Struct.TerrainView} view
/// @param {Id.Buffer} model a triangle list: x, y, z as f32 first, with z = 0 on the ground. Keep it as long as the props
/// @param {Real} stride bytes of a vertex
/// @param {Id.VertexFormat} format the same vertices as a format
/// @param {Struct.TerrainScatter} options
/// @param {Real} distance units around the camera
/// @returns {Struct.TerrainProps}
function terrain_props_create(_view, _model, _stride, _format, _options, _distance) { return new TerrainProps(_view, _model, _stride, _format, _options, _distance); }

/// See terrain_props_create
function TerrainProps(_view, _model, _stride, _format, _options, _distance) constructor
{
    view = _view;
    model = _model;
    stride = _stride;
    format = _format;
    options = _options;
    distance = _distance;
    vertices = buffer_get_size(_model) div _stride;
    normals = true;
    lean = 0;
    piece = max(8, _distance / 4);
    per_frame = 1;
    pieces = {};   // "i,j" -> { i, j, buffer, count, old }
    count = 0;     // things in all pieces
    drawn = 0;     // pieces of the last draw
    area = undefined;
    __first = true;
    __cell_x = undefined; __cell_y = undefined;
    __pending = true;    // some pieces are missing or old
    __order = undefined; // the pieces as an array, for drawing

    static __remove = function(_key)
    {
        var _p = pieces[$ _key];
        if (_p.buffer != -1) vertex_delete_buffer(_p.buffer);
        count -= _p.count;
        __order = undefined;
        variable_struct_remove(pieces, _key);
    };

    /// Makes one piece. false = the land there isn't loaded yet
    static __make = function(_i, _j)
    {
        var _x1 = _i * piece, _y1 = _j * piece, _x2 = _x1 + piece, _y2 = _y1 + piece;
        if (area != undefined) { _x1 = max(_x1, area[0]); _y1 = max(_y1, area[1]); _x2 = min(_x2, area[2]); _y2 = min(_y2, area[3]); }
        if (!terrain_is_loaded(view.terrain, _x1, _y1, _x2, _y2)) { terrain_keep(view.terrain, (_x1 + _x2) / 2, (_y1 + _y2) / 2, piece / 2); return false; }
        var _key = string(_i) + "," + string(_j), _buffer = -1, _n = 0;
        if (_x2 > _x1 && _y2 > _y1) _n = terrain_scatter(view.terrain, _x1, _y1, _x2, _y2, options);
        if (_n > 0)
        {
            var _places = terrain_scratch(terrain_result_size());
            terrain_result_read(_places, 0);
            var _v = terrain_bake(model, 0, vertices, stride, normals, _places, 0, _n, lean);
            if (_v > 0)
            {
                var _b = terrain_scratch(terrain_result_size());
                terrain_result_read(_b, 0);
                _buffer = vertex_create_buffer_from_buffer_ext(_b, format, 0, _v);
                vertex_freeze(_buffer);
            }
            terrain_result_clear();
        }
        if (variable_struct_exists(pieces, _key)) __remove(_key);
        count += max(0, _n);
        __order = undefined;
        pieces[$ _key] = { i: _i, j: _j, buffer: _buffer, count: max(0, _n), old: false };
        return true;
    };

    /// Once a frame, after terrain_view_update
    static update = function(_x, _y)
    {
        if (view.info == undefined) return;
        var _c = view.changes, _cell_x = floor(_x * 2 / piece), _cell_y = floor(_y * 2 / piece);
        if (!__pending && _cell_x == __cell_x && _cell_y == __cell_y && (_c == undefined || !_c.any)) return;
        __cell_x = _cell_x; __cell_y = _cell_y;
        var _names = variable_struct_get_names(pieces);
        for (var _k = 0; _k < array_length(_names); _k++)
        {
            var _p = pieces[$ _names[_k]];
            if (_c != undefined && _c.any && _c.x1 <= (_p.i + 1) * piece && _c.x2 >= _p.i * piece && _c.y1 <= (_p.j + 1) * piece && _c.y2 >= _p.j * piece) _p.old = true;
            if (point_distance(_x, _y, (_p.i + 0.5) * piece, (_p.j + 0.5) * piece) > distance + piece * 1.5) __remove(_names[_k]);
        }
        // the nearest ones that are missing or old
        var _i0 = max(0, floor((_x - distance) / piece)), _i1 = min(ceil(view.info.size_x / piece) - 1, floor((_x + distance) / piece));
        var _j0 = max(0, floor((_y - distance) / piece)), _j1 = min(ceil(view.info.size_y / piece) - 1, floor((_y + distance) / piece));
        var _todo = __first ? 100000 : per_frame;
        var _list = [];
        for (var _j = _j0; _j <= _j1; _j++)
            for (var _i = _i0; _i <= _i1; _i++)
            {
                var _d = point_distance(_x, _y, (_i + 0.5) * piece, (_j + 0.5) * piece);
                if (_d > distance + piece * 0.75) continue;
                var _q = pieces[$ string(_i) + "," + string(_j)];
                if (_q == undefined || _q.old) array_push(_list, [_d, _i, _j]);
            }
        __pending = false;
        if (array_length(_list) > 0)
        {
            array_sort(_list, function(_a, _b) { return sign(_a[0] - _b[0]); });
            var _made = 0, _until = __first ? infinity : get_timer() + view.work_ms * 1000, _tries = __first ? 100000 : per_frame + 12; // the land under the next ones may still be loading
            for (var _k = 0; _k < array_length(_list) && _made < _todo && _tries > 0 && (_made == 0 || get_timer() < _until); _k++)
            {
                if (__make(_list[_k][1], _list[_k][2])) _made++;
                else _tries--;
            }
            __pending = _made < array_length(_list);
        }
        __first = false;
    };

    /// Draws them with the shader that is set. forward_x, forward_y: where the camera looks, to leave out what is behind it; 0, 0 = draws all
    static draw = function(_texture, _x, _y, _forward_x = 0, _forward_y = 0)
    {
        drawn = 0;
        if (__order == undefined)
        {
            var _names = variable_struct_get_names(pieces);
            __order = [];
            for (var _k = 0; _k < array_length(_names); _k++) if (pieces[$ _names[_k]].buffer != -1) array_push(__order, pieces[$ _names[_k]]);
        }
        for (var _k = 0; _k < array_length(__order); _k++)
        {
            var _p = __order[_k];
            if (((_p.i + 0.5) * piece - _x) * _forward_x + ((_p.j + 0.5) * piece - _y) * _forward_y < -piece) continue;
            vertex_submit(_p.buffer, pr_trianglelist, _texture);
            drawn++;
        }
    };

    static destroy = function()
    {
        var _names = variable_struct_get_names(pieces);
        for (var _k = 0; _k < array_length(_names); _k++) __remove(_names[_k]);
    };
}

/// @desc The name under which `terrain_open` can read an included file. On Android included files are inside the app's package, where
/// only GameMaker can read them: there it copies the file to the save area, once in each run of the game. Elsewhere it returns `_fname` itself.
/// @param {String} _fname
/// @return {String}
function terrain_included_file(_fname)
{
    static _copied = {};
    if (os_type != os_android || os_browser != browser_not_a_browser) return _fname;
    if (!variable_struct_exists(_copied, _fname))
    {
        var _b = buffer_load(_fname);
        if (_b < 0) return _fname;
        var _to = "included_" + string_replace_all(_fname, "/", "_");
        buffer_save(_b, _to);
        buffer_delete(_b);
        _copied[$ _fname] = _to;
    }
    return _copied[$ _fname];
}
