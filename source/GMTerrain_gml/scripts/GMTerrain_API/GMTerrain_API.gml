// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum TerrainError
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    BufferTooSmall = -3,
    InvalidData = -4,
    NotFound = -5,
    FileFailed = -6,
    NotLoaded = -7,
    Busy = -8,
    OutOfMemory = -9
}

enum TerrainFormat
{
    F32 = 0,
    U16 = 1,
    S16 = 2,
    U16Big = 3,
    U8 = 4
}

enum TerrainPrecision
{
    Small = 0,
    Exact = 1
}

enum TerrainStamp
{
    Add = 0,
    Highest = 1,
    Lowest = 2,
    Replace = 3
}

enum TerrainTexture
{
    Normals = 0,
    Layers1 = 1,
    Layers4 = 2,
    Layers7 = 3
}

enum TerrainVertex
{
    Position = 0,
    Normal = 1,
    Colour = 2,
    Texcoord = 4
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.TerrainInfo}
 */
function TerrainInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3020680398;

    self.cells_x = undefined;
    self.cells_y = undefined;
    self.cell_size = undefined;
    self.layers = undefined;
    self.tile = undefined;
    self.levels = undefined;
    self.size_x = undefined;
    self.size_y = undefined;
    self.low = undefined;
    self.high = undefined;
    self.state = undefined;
    self.streaming = undefined;
    self.tiles = undefined;
    self.tiles_all = undefined;
    self.loading = undefined;
    self.memory = undefined;
    self.meshes = undefined;
    self.meshes_waiting = undefined;
    self.missing = undefined;
    self.undo_steps = undefined;
    self.redo_steps = undefined;
    self.undo_bytes = undefined;
    self.stream_error = undefined;

}

/**
 * @returns {Struct.TerrainPoint}
 */
function TerrainPoint() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3317303456;

    self.hit = undefined;
    self.x = undefined;
    self.y = undefined;
    self.z = undefined;
    self.distance = undefined;
    self.normal_x = undefined;
    self.normal_y = undefined;
    self.normal_z = undefined;
    self.face_x = undefined;
    self.face_y = undefined;
    self.face_z = undefined;
    self.slope = undefined;
    self.layer = undefined;
    self.hole = undefined;
    self.below = undefined;
    self.level = undefined;

}

/**
 * @returns {Struct.TerrainArea}
 */
function TerrainArea() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3826240235;

    self.any = undefined;
    self.x1 = undefined;
    self.y1 = undefined;
    self.x2 = undefined;
    self.y2 = undefined;

}

/**
 * @returns {Struct.TerrainTextureInfo}
 */
function TerrainTextureInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1325483977;

    self.width = undefined;
    self.height = undefined;
    self.level = undefined;
    self.whole = undefined;
    self.blocks_waiting = undefined;
    self.x = undefined;
    self.y = undefined;
    self.radius = undefined;

}

/**
 * @returns {Struct.TerrainPng}
 */
function TerrainPng() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4171499745;

    self.ok = undefined;
    self.width = undefined;
    self.height = undefined;
    self.bits = undefined;

}

/**
 * @returns {Struct.TerrainRule}
 */
function TerrainRule() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1006081496;

    self.low = undefined;
    self.high = undefined;
    self.fade = undefined;
    self.slope_low = undefined;
    self.slope_high = undefined;
    self.slope_fade = undefined;
    self.wobble = undefined;
    self.wobble_size = undefined;
    self.strength = undefined;
    self.seed = undefined;

}

/**
 * @returns {Struct.TerrainScatter}
 */
function TerrainScatter() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3075586092;

    self.spacing = undefined;
    self.jitter = undefined;
    self.density = undefined;
    self.low = undefined;
    self.high = undefined;
    self.slope_low = undefined;
    self.slope_high = undefined;
    self.layer = undefined;
    self.weight = undefined;
    self.scale_low = undefined;
    self.scale_high = undefined;
    self.clump = undefined;
    self.clump_size = undefined;
    self.sink = undefined;
    self.seed = undefined;

}

/**
 * @returns {Struct.TerrainErosion}
 */
function TerrainErosion() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1946510455;

    self.drops = undefined;
    self.life = undefined;
    self.inertia = undefined;
    self.capacity = undefined;
    self.erode = undefined;
    self.deposit = undefined;
    self.evaporate = undefined;
    self.radius = undefined;
    self.seed = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __TerrainInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.TerrainInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __TerrainInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: cells_x, type: Float64
        if (!is_numeric(self.cells_x)) show_error($"{_where} :: self.cells_x expected number", true);
        buffer_write(_buffer, buffer_f64, self.cells_x);

        // field: cells_y, type: Float64
        if (!is_numeric(self.cells_y)) show_error($"{_where} :: self.cells_y expected number", true);
        buffer_write(_buffer, buffer_f64, self.cells_y);

        // field: cell_size, type: Float64
        if (!is_numeric(self.cell_size)) show_error($"{_where} :: self.cell_size expected number", true);
        buffer_write(_buffer, buffer_f64, self.cell_size);

        // field: layers, type: Float64
        if (!is_numeric(self.layers)) show_error($"{_where} :: self.layers expected number", true);
        buffer_write(_buffer, buffer_f64, self.layers);

        // field: tile, type: Float64
        if (!is_numeric(self.tile)) show_error($"{_where} :: self.tile expected number", true);
        buffer_write(_buffer, buffer_f64, self.tile);

        // field: levels, type: Float64
        if (!is_numeric(self.levels)) show_error($"{_where} :: self.levels expected number", true);
        buffer_write(_buffer, buffer_f64, self.levels);

        // field: size_x, type: Float64
        if (!is_numeric(self.size_x)) show_error($"{_where} :: self.size_x expected number", true);
        buffer_write(_buffer, buffer_f64, self.size_x);

        // field: size_y, type: Float64
        if (!is_numeric(self.size_y)) show_error($"{_where} :: self.size_y expected number", true);
        buffer_write(_buffer, buffer_f64, self.size_y);

        // field: low, type: Float64
        if (!is_numeric(self.low)) show_error($"{_where} :: self.low expected number", true);
        buffer_write(_buffer, buffer_f64, self.low);

        // field: high, type: Float64
        if (!is_numeric(self.high)) show_error($"{_where} :: self.high expected number", true);
        buffer_write(_buffer, buffer_f64, self.high);

        // field: state, type: Int32
        if (!is_numeric(self.state)) show_error($"{_where} :: self.state expected number", true);
        buffer_write(_buffer, buffer_s32, self.state);

        // field: streaming, type: Bool
        if (!is_bool(self.streaming)) show_error($"{_where} :: self.streaming expected bool", true);
        buffer_write(_buffer, buffer_bool, self.streaming);

        // field: tiles, type: Float64
        if (!is_numeric(self.tiles)) show_error($"{_where} :: self.tiles expected number", true);
        buffer_write(_buffer, buffer_f64, self.tiles);

        // field: tiles_all, type: Float64
        if (!is_numeric(self.tiles_all)) show_error($"{_where} :: self.tiles_all expected number", true);
        buffer_write(_buffer, buffer_f64, self.tiles_all);

        // field: loading, type: Float64
        if (!is_numeric(self.loading)) show_error($"{_where} :: self.loading expected number", true);
        buffer_write(_buffer, buffer_f64, self.loading);

        // field: memory, type: Float64
        if (!is_numeric(self.memory)) show_error($"{_where} :: self.memory expected number", true);
        buffer_write(_buffer, buffer_f64, self.memory);

        // field: meshes, type: Float64
        if (!is_numeric(self.meshes)) show_error($"{_where} :: self.meshes expected number", true);
        buffer_write(_buffer, buffer_f64, self.meshes);

        // field: meshes_waiting, type: Float64
        if (!is_numeric(self.meshes_waiting)) show_error($"{_where} :: self.meshes_waiting expected number", true);
        buffer_write(_buffer, buffer_f64, self.meshes_waiting);

        // field: missing, type: Float64
        if (!is_numeric(self.missing)) show_error($"{_where} :: self.missing expected number", true);
        buffer_write(_buffer, buffer_f64, self.missing);

        // field: undo_steps, type: Float64
        if (!is_numeric(self.undo_steps)) show_error($"{_where} :: self.undo_steps expected number", true);
        buffer_write(_buffer, buffer_f64, self.undo_steps);

        // field: redo_steps, type: Float64
        if (!is_numeric(self.redo_steps)) show_error($"{_where} :: self.redo_steps expected number", true);
        buffer_write(_buffer, buffer_f64, self.redo_steps);

        // field: undo_bytes, type: Float64
        if (!is_numeric(self.undo_bytes)) show_error($"{_where} :: self.undo_bytes expected number", true);
        buffer_write(_buffer, buffer_f64, self.undo_bytes);

        // field: stream_error, type: String
        if (!is_string(self.stream_error)) show_error($"{_where} :: self.stream_error expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.stream_error));
        buffer_write(_buffer, buffer_string, self.stream_error);

    }
}

/**
 * @func __TerrainInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.TerrainInfo}
 * @ignore
 */
function __TerrainInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new TerrainInfo();
    with (_inst)
    {
        // field: cells_x, type: Float64
        self.cells_x = buffer_read(_buffer, buffer_f64);

        // field: cells_y, type: Float64
        self.cells_y = buffer_read(_buffer, buffer_f64);

        // field: cell_size, type: Float64
        self.cell_size = buffer_read(_buffer, buffer_f64);

        // field: layers, type: Float64
        self.layers = buffer_read(_buffer, buffer_f64);

        // field: tile, type: Float64
        self.tile = buffer_read(_buffer, buffer_f64);

        // field: levels, type: Float64
        self.levels = buffer_read(_buffer, buffer_f64);

        // field: size_x, type: Float64
        self.size_x = buffer_read(_buffer, buffer_f64);

        // field: size_y, type: Float64
        self.size_y = buffer_read(_buffer, buffer_f64);

        // field: low, type: Float64
        self.low = buffer_read(_buffer, buffer_f64);

        // field: high, type: Float64
        self.high = buffer_read(_buffer, buffer_f64);

        // field: state, type: Int32
        self.state = buffer_read(_buffer, buffer_s32);

        // field: streaming, type: Bool
        self.streaming = bool(buffer_read(_buffer, buffer_bool));

        // field: tiles, type: Float64
        self.tiles = buffer_read(_buffer, buffer_f64);

        // field: tiles_all, type: Float64
        self.tiles_all = buffer_read(_buffer, buffer_f64);

        // field: loading, type: Float64
        self.loading = buffer_read(_buffer, buffer_f64);

        // field: memory, type: Float64
        self.memory = buffer_read(_buffer, buffer_f64);

        // field: meshes, type: Float64
        self.meshes = buffer_read(_buffer, buffer_f64);

        // field: meshes_waiting, type: Float64
        self.meshes_waiting = buffer_read(_buffer, buffer_f64);

        // field: missing, type: Float64
        self.missing = buffer_read(_buffer, buffer_f64);

        // field: undo_steps, type: Float64
        self.undo_steps = buffer_read(_buffer, buffer_f64);

        // field: redo_steps, type: Float64
        self.redo_steps = buffer_read(_buffer, buffer_f64);

        // field: undo_bytes, type: Float64
        self.undo_bytes = buffer_read(_buffer, buffer_f64);

        // field: stream_error, type: String
        buffer_read(_buffer, buffer_u32);
        self.stream_error = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __TerrainPoint_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.TerrainPoint} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __TerrainPoint_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: hit, type: Bool
        if (!is_bool(self.hit)) show_error($"{_where} :: self.hit expected bool", true);
        buffer_write(_buffer, buffer_bool, self.hit);

        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: z, type: Float64
        if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
        buffer_write(_buffer, buffer_f64, self.z);

        // field: distance, type: Float64
        if (!is_numeric(self.distance)) show_error($"{_where} :: self.distance expected number", true);
        buffer_write(_buffer, buffer_f64, self.distance);

        // field: normal_x, type: Float64
        if (!is_numeric(self.normal_x)) show_error($"{_where} :: self.normal_x expected number", true);
        buffer_write(_buffer, buffer_f64, self.normal_x);

        // field: normal_y, type: Float64
        if (!is_numeric(self.normal_y)) show_error($"{_where} :: self.normal_y expected number", true);
        buffer_write(_buffer, buffer_f64, self.normal_y);

        // field: normal_z, type: Float64
        if (!is_numeric(self.normal_z)) show_error($"{_where} :: self.normal_z expected number", true);
        buffer_write(_buffer, buffer_f64, self.normal_z);

        // field: face_x, type: Float64
        if (!is_numeric(self.face_x)) show_error($"{_where} :: self.face_x expected number", true);
        buffer_write(_buffer, buffer_f64, self.face_x);

        // field: face_y, type: Float64
        if (!is_numeric(self.face_y)) show_error($"{_where} :: self.face_y expected number", true);
        buffer_write(_buffer, buffer_f64, self.face_y);

        // field: face_z, type: Float64
        if (!is_numeric(self.face_z)) show_error($"{_where} :: self.face_z expected number", true);
        buffer_write(_buffer, buffer_f64, self.face_z);

        // field: slope, type: Float64
        if (!is_numeric(self.slope)) show_error($"{_where} :: self.slope expected number", true);
        buffer_write(_buffer, buffer_f64, self.slope);

        // field: layer, type: Int32
        if (!is_numeric(self.layer)) show_error($"{_where} :: self.layer expected number", true);
        buffer_write(_buffer, buffer_s32, self.layer);

        // field: hole, type: Bool
        if (!is_bool(self.hole)) show_error($"{_where} :: self.hole expected bool", true);
        buffer_write(_buffer, buffer_bool, self.hole);

        // field: below, type: Bool
        if (!is_bool(self.below)) show_error($"{_where} :: self.below expected bool", true);
        buffer_write(_buffer, buffer_bool, self.below);

        // field: level, type: Int32
        if (!is_numeric(self.level)) show_error($"{_where} :: self.level expected number", true);
        buffer_write(_buffer, buffer_s32, self.level);

    }
}

/**
 * @func __TerrainPoint_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.TerrainPoint}
 * @ignore
 */
function __TerrainPoint_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new TerrainPoint();
    with (_inst)
    {
        // field: hit, type: Bool
        self.hit = bool(buffer_read(_buffer, buffer_bool));

        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: z, type: Float64
        self.z = buffer_read(_buffer, buffer_f64);

        // field: distance, type: Float64
        self.distance = buffer_read(_buffer, buffer_f64);

        // field: normal_x, type: Float64
        self.normal_x = buffer_read(_buffer, buffer_f64);

        // field: normal_y, type: Float64
        self.normal_y = buffer_read(_buffer, buffer_f64);

        // field: normal_z, type: Float64
        self.normal_z = buffer_read(_buffer, buffer_f64);

        // field: face_x, type: Float64
        self.face_x = buffer_read(_buffer, buffer_f64);

        // field: face_y, type: Float64
        self.face_y = buffer_read(_buffer, buffer_f64);

        // field: face_z, type: Float64
        self.face_z = buffer_read(_buffer, buffer_f64);

        // field: slope, type: Float64
        self.slope = buffer_read(_buffer, buffer_f64);

        // field: layer, type: Int32
        self.layer = buffer_read(_buffer, buffer_s32);

        // field: hole, type: Bool
        self.hole = bool(buffer_read(_buffer, buffer_bool));

        // field: below, type: Bool
        self.below = bool(buffer_read(_buffer, buffer_bool));

        // field: level, type: Int32
        self.level = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __TerrainArea_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.TerrainArea} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __TerrainArea_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: any, type: Bool
        if (!is_bool(self.any)) show_error($"{_where} :: self.any expected bool", true);
        buffer_write(_buffer, buffer_bool, self.any);

        // field: x1, type: Float64
        if (!is_numeric(self.x1)) show_error($"{_where} :: self.x1 expected number", true);
        buffer_write(_buffer, buffer_f64, self.x1);

        // field: y1, type: Float64
        if (!is_numeric(self.y1)) show_error($"{_where} :: self.y1 expected number", true);
        buffer_write(_buffer, buffer_f64, self.y1);

        // field: x2, type: Float64
        if (!is_numeric(self.x2)) show_error($"{_where} :: self.x2 expected number", true);
        buffer_write(_buffer, buffer_f64, self.x2);

        // field: y2, type: Float64
        if (!is_numeric(self.y2)) show_error($"{_where} :: self.y2 expected number", true);
        buffer_write(_buffer, buffer_f64, self.y2);

    }
}

/**
 * @func __TerrainArea_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.TerrainArea}
 * @ignore
 */
function __TerrainArea_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new TerrainArea();
    with (_inst)
    {
        // field: any, type: Bool
        self.any = bool(buffer_read(_buffer, buffer_bool));

        // field: x1, type: Float64
        self.x1 = buffer_read(_buffer, buffer_f64);

        // field: y1, type: Float64
        self.y1 = buffer_read(_buffer, buffer_f64);

        // field: x2, type: Float64
        self.x2 = buffer_read(_buffer, buffer_f64);

        // field: y2, type: Float64
        self.y2 = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __TerrainTextureInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.TerrainTextureInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __TerrainTextureInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: width, type: Float64
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_f64, self.width);

        // field: height, type: Float64
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_f64, self.height);

        // field: level, type: Int32
        if (!is_numeric(self.level)) show_error($"{_where} :: self.level expected number", true);
        buffer_write(_buffer, buffer_s32, self.level);

        // field: whole, type: Bool
        if (!is_bool(self.whole)) show_error($"{_where} :: self.whole expected bool", true);
        buffer_write(_buffer, buffer_bool, self.whole);

        // field: blocks_waiting, type: Float64
        if (!is_numeric(self.blocks_waiting)) show_error($"{_where} :: self.blocks_waiting expected number", true);
        buffer_write(_buffer, buffer_f64, self.blocks_waiting);

        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: radius, type: Float64
        if (!is_numeric(self.radius)) show_error($"{_where} :: self.radius expected number", true);
        buffer_write(_buffer, buffer_f64, self.radius);

    }
}

/**
 * @func __TerrainTextureInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.TerrainTextureInfo}
 * @ignore
 */
function __TerrainTextureInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new TerrainTextureInfo();
    with (_inst)
    {
        // field: width, type: Float64
        self.width = buffer_read(_buffer, buffer_f64);

        // field: height, type: Float64
        self.height = buffer_read(_buffer, buffer_f64);

        // field: level, type: Int32
        self.level = buffer_read(_buffer, buffer_s32);

        // field: whole, type: Bool
        self.whole = bool(buffer_read(_buffer, buffer_bool));

        // field: blocks_waiting, type: Float64
        self.blocks_waiting = buffer_read(_buffer, buffer_f64);

        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: radius, type: Float64
        self.radius = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __TerrainPng_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.TerrainPng} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __TerrainPng_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: ok, type: Bool
        if (!is_bool(self.ok)) show_error($"{_where} :: self.ok expected bool", true);
        buffer_write(_buffer, buffer_bool, self.ok);

        // field: width, type: Float64
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_f64, self.width);

        // field: height, type: Float64
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_f64, self.height);

        // field: bits, type: Float64
        if (!is_numeric(self.bits)) show_error($"{_where} :: self.bits expected number", true);
        buffer_write(_buffer, buffer_f64, self.bits);

    }
}

/**
 * @func __TerrainPng_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.TerrainPng}
 * @ignore
 */
function __TerrainPng_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new TerrainPng();
    with (_inst)
    {
        // field: ok, type: Bool
        self.ok = bool(buffer_read(_buffer, buffer_bool));

        // field: width, type: Float64
        self.width = buffer_read(_buffer, buffer_f64);

        // field: height, type: Float64
        self.height = buffer_read(_buffer, buffer_f64);

        // field: bits, type: Float64
        self.bits = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __TerrainRule_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.TerrainRule} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __TerrainRule_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: low, type: optional<Float64>
        if (is_undefined(self.low))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.low)) show_error($"{_where} :: self.low expected number", true);
            buffer_write(_buffer, buffer_f64, self.low);
        }

        // field: high, type: optional<Float64>
        if (is_undefined(self.high))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.high)) show_error($"{_where} :: self.high expected number", true);
            buffer_write(_buffer, buffer_f64, self.high);
        }

        // field: fade, type: optional<Float64>
        if (is_undefined(self.fade))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.fade)) show_error($"{_where} :: self.fade expected number", true);
            buffer_write(_buffer, buffer_f64, self.fade);
        }

        // field: slope_low, type: optional<Float64>
        if (is_undefined(self.slope_low))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.slope_low)) show_error($"{_where} :: self.slope_low expected number", true);
            buffer_write(_buffer, buffer_f64, self.slope_low);
        }

        // field: slope_high, type: optional<Float64>
        if (is_undefined(self.slope_high))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.slope_high)) show_error($"{_where} :: self.slope_high expected number", true);
            buffer_write(_buffer, buffer_f64, self.slope_high);
        }

        // field: slope_fade, type: optional<Float64>
        if (is_undefined(self.slope_fade))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.slope_fade)) show_error($"{_where} :: self.slope_fade expected number", true);
            buffer_write(_buffer, buffer_f64, self.slope_fade);
        }

        // field: wobble, type: optional<Float64>
        if (is_undefined(self.wobble))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.wobble)) show_error($"{_where} :: self.wobble expected number", true);
            buffer_write(_buffer, buffer_f64, self.wobble);
        }

        // field: wobble_size, type: optional<Float64>
        if (is_undefined(self.wobble_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.wobble_size)) show_error($"{_where} :: self.wobble_size expected number", true);
            buffer_write(_buffer, buffer_f64, self.wobble_size);
        }

        // field: strength, type: optional<Float64>
        if (is_undefined(self.strength))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.strength)) show_error($"{_where} :: self.strength expected number", true);
            buffer_write(_buffer, buffer_f64, self.strength);
        }

        // field: seed, type: optional<Int32>
        if (is_undefined(self.seed))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.seed)) show_error($"{_where} :: self.seed expected number", true);
            buffer_write(_buffer, buffer_s32, self.seed);
        }

    }
}

/**
 * @func __TerrainRule_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.TerrainRule}
 * @ignore
 */
function __TerrainRule_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new TerrainRule();
    with (_inst)
    {
        // field: low, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.low = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.low = undefined;
        }

        // field: high, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.high = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.high = undefined;
        }

        // field: fade, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.fade = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.fade = undefined;
        }

        // field: slope_low, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.slope_low = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.slope_low = undefined;
        }

        // field: slope_high, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.slope_high = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.slope_high = undefined;
        }

        // field: slope_fade, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.slope_fade = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.slope_fade = undefined;
        }

        // field: wobble, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.wobble = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.wobble = undefined;
        }

        // field: wobble_size, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.wobble_size = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.wobble_size = undefined;
        }

        // field: strength, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.strength = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.strength = undefined;
        }

        // field: seed, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.seed = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.seed = undefined;
        }

    }

    return _inst;
}

/**
 * @func __TerrainScatter_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.TerrainScatter} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __TerrainScatter_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: spacing, type: optional<Float64>
        if (is_undefined(self.spacing))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.spacing)) show_error($"{_where} :: self.spacing expected number", true);
            buffer_write(_buffer, buffer_f64, self.spacing);
        }

        // field: jitter, type: optional<Float64>
        if (is_undefined(self.jitter))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.jitter)) show_error($"{_where} :: self.jitter expected number", true);
            buffer_write(_buffer, buffer_f64, self.jitter);
        }

        // field: density, type: optional<Float64>
        if (is_undefined(self.density))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.density)) show_error($"{_where} :: self.density expected number", true);
            buffer_write(_buffer, buffer_f64, self.density);
        }

        // field: low, type: optional<Float64>
        if (is_undefined(self.low))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.low)) show_error($"{_where} :: self.low expected number", true);
            buffer_write(_buffer, buffer_f64, self.low);
        }

        // field: high, type: optional<Float64>
        if (is_undefined(self.high))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.high)) show_error($"{_where} :: self.high expected number", true);
            buffer_write(_buffer, buffer_f64, self.high);
        }

        // field: slope_low, type: optional<Float64>
        if (is_undefined(self.slope_low))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.slope_low)) show_error($"{_where} :: self.slope_low expected number", true);
            buffer_write(_buffer, buffer_f64, self.slope_low);
        }

        // field: slope_high, type: optional<Float64>
        if (is_undefined(self.slope_high))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.slope_high)) show_error($"{_where} :: self.slope_high expected number", true);
            buffer_write(_buffer, buffer_f64, self.slope_high);
        }

        // field: layer, type: optional<Int32>
        if (is_undefined(self.layer))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.layer)) show_error($"{_where} :: self.layer expected number", true);
            buffer_write(_buffer, buffer_s32, self.layer);
        }

        // field: weight, type: optional<Float64>
        if (is_undefined(self.weight))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.weight)) show_error($"{_where} :: self.weight expected number", true);
            buffer_write(_buffer, buffer_f64, self.weight);
        }

        // field: scale_low, type: optional<Float64>
        if (is_undefined(self.scale_low))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.scale_low)) show_error($"{_where} :: self.scale_low expected number", true);
            buffer_write(_buffer, buffer_f64, self.scale_low);
        }

        // field: scale_high, type: optional<Float64>
        if (is_undefined(self.scale_high))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.scale_high)) show_error($"{_where} :: self.scale_high expected number", true);
            buffer_write(_buffer, buffer_f64, self.scale_high);
        }

        // field: clump, type: optional<Float64>
        if (is_undefined(self.clump))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.clump)) show_error($"{_where} :: self.clump expected number", true);
            buffer_write(_buffer, buffer_f64, self.clump);
        }

        // field: clump_size, type: optional<Float64>
        if (is_undefined(self.clump_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.clump_size)) show_error($"{_where} :: self.clump_size expected number", true);
            buffer_write(_buffer, buffer_f64, self.clump_size);
        }

        // field: sink, type: optional<Float64>
        if (is_undefined(self.sink))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.sink)) show_error($"{_where} :: self.sink expected number", true);
            buffer_write(_buffer, buffer_f64, self.sink);
        }

        // field: seed, type: optional<Int32>
        if (is_undefined(self.seed))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.seed)) show_error($"{_where} :: self.seed expected number", true);
            buffer_write(_buffer, buffer_s32, self.seed);
        }

    }
}

/**
 * @func __TerrainScatter_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.TerrainScatter}
 * @ignore
 */
function __TerrainScatter_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new TerrainScatter();
    with (_inst)
    {
        // field: spacing, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.spacing = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.spacing = undefined;
        }

        // field: jitter, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.jitter = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.jitter = undefined;
        }

        // field: density, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.density = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.density = undefined;
        }

        // field: low, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.low = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.low = undefined;
        }

        // field: high, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.high = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.high = undefined;
        }

        // field: slope_low, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.slope_low = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.slope_low = undefined;
        }

        // field: slope_high, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.slope_high = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.slope_high = undefined;
        }

        // field: layer, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.layer = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.layer = undefined;
        }

        // field: weight, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.weight = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.weight = undefined;
        }

        // field: scale_low, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.scale_low = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.scale_low = undefined;
        }

        // field: scale_high, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.scale_high = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.scale_high = undefined;
        }

        // field: clump, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.clump = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.clump = undefined;
        }

        // field: clump_size, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.clump_size = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.clump_size = undefined;
        }

        // field: sink, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.sink = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.sink = undefined;
        }

        // field: seed, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.seed = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.seed = undefined;
        }

    }

    return _inst;
}

/**
 * @func __TerrainErosion_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.TerrainErosion} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __TerrainErosion_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: drops, type: optional<Int32>
        if (is_undefined(self.drops))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.drops)) show_error($"{_where} :: self.drops expected number", true);
            buffer_write(_buffer, buffer_s32, self.drops);
        }

        // field: life, type: optional<Int32>
        if (is_undefined(self.life))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.life)) show_error($"{_where} :: self.life expected number", true);
            buffer_write(_buffer, buffer_s32, self.life);
        }

        // field: inertia, type: optional<Float64>
        if (is_undefined(self.inertia))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.inertia)) show_error($"{_where} :: self.inertia expected number", true);
            buffer_write(_buffer, buffer_f64, self.inertia);
        }

        // field: capacity, type: optional<Float64>
        if (is_undefined(self.capacity))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.capacity)) show_error($"{_where} :: self.capacity expected number", true);
            buffer_write(_buffer, buffer_f64, self.capacity);
        }

        // field: erode, type: optional<Float64>
        if (is_undefined(self.erode))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.erode)) show_error($"{_where} :: self.erode expected number", true);
            buffer_write(_buffer, buffer_f64, self.erode);
        }

        // field: deposit, type: optional<Float64>
        if (is_undefined(self.deposit))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.deposit)) show_error($"{_where} :: self.deposit expected number", true);
            buffer_write(_buffer, buffer_f64, self.deposit);
        }

        // field: evaporate, type: optional<Float64>
        if (is_undefined(self.evaporate))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.evaporate)) show_error($"{_where} :: self.evaporate expected number", true);
            buffer_write(_buffer, buffer_f64, self.evaporate);
        }

        // field: radius, type: optional<Int32>
        if (is_undefined(self.radius))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.radius)) show_error($"{_where} :: self.radius expected number", true);
            buffer_write(_buffer, buffer_s32, self.radius);
        }

        // field: seed, type: optional<Int32>
        if (is_undefined(self.seed))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.seed)) show_error($"{_where} :: self.seed expected number", true);
            buffer_write(_buffer, buffer_s32, self.seed);
        }

    }
}

/**
 * @func __TerrainErosion_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.TerrainErosion}
 * @ignore
 */
function __TerrainErosion_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new TerrainErosion();
    with (_inst)
    {
        // field: drops, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.drops = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.drops = undefined;
        }

        // field: life, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.life = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.life = undefined;
        }

        // field: inertia, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.inertia = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.inertia = undefined;
        }

        // field: capacity, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.capacity = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.capacity = undefined;
        }

        // field: erode, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.erode = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.erode = undefined;
        }

        // field: deposit, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.deposit = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.deposit = undefined;
        }

        // field: evaporate, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.evaporate = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.evaporate = undefined;
        }

        // field: radius, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.radius = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.radius = undefined;
        }

        // field: seed, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.seed = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.seed = undefined;
        }

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function terrain_get_version (no wrapper is required)


// Skipping function terrain_last_error_code (no wrapper is required)


// Skipping function terrain_last_error (no wrapper is required)


// Skipping function terrain_set_threads (no wrapper is required)


// Skipping function terrain_get_threads (no wrapper is required)


// Skipping function __terrain_set_save_area (no wrapper is required)


// Skipping function terrain_destroy_all (no wrapper is required)


// Skipping function terrain_result_size (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function terrain_result_read(_buffer, _offset)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    var __return_value__ = __terrain_result_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function terrain_result_clear (no wrapper is required)


// Skipping function terrain_create (no wrapper is required)


// Skipping function terrain_destroy (no wrapper is required)


// Skipping function terrain_exists (no wrapper is required)


/**
 * @param {Real} _terrain
 * @returns {Struct.TerrainInfo}
 */
function terrain_get_info(_terrain)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __terrain_get_info(_terrain, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __TerrainInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function terrain_open (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Bool} _stream
 * @returns {Real}
 */
function terrain_open_buffer(_buffer, _offset, _size, _stream)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _stream, type: Bool
    if (!is_bool(_stream)) show_error($"{_GMFUNCTION_} :: _stream expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _stream);

    var __return_value__ = __terrain_open_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function terrain_is_ready (no wrapper is required)


// Skipping function terrain_save (no wrapper is required)


// Skipping function terrain_save_result (no wrapper is required)


// Skipping function terrain_changes_save (no wrapper is required)


/**
 * @param {Real} _terrain
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function terrain_changes_load(_terrain, _buffer, _offset, _size)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    var __return_value__ = __terrain_changes_load(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function terrain_mark_saved (no wrapper is required)


// Skipping function terrain_checksum (no wrapper is required)


// Skipping function terrain_update (no wrapper is required)


// Skipping function terrain_keep (no wrapper is required)


// Skipping function terrain_load_all (no wrapper is required)


// Skipping function terrain_is_loaded (no wrapper is required)


// Skipping function terrain_set_memory_limit (no wrapper is required)


// Skipping function terrain_get_height (no wrapper is required)


// Skipping function terrain_get_slope (no wrapper is required)


// Skipping function terrain_get_weight (no wrapper is required)


// Skipping function terrain_is_hole (no wrapper is required)


/**
 * @param {Real} _terrain
 * @param {Real} _x
 * @param {Real} _y
 * @returns {Struct.TerrainPoint}
 */
function terrain_sample(_terrain, _x, _y)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __terrain_sample(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __TerrainPoint_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _terrain
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _count
 * @param {Real} _stride
 * @returns {Real}
 */
function terrain_get_heights(_terrain, _buffer, _offset, _count, _stride)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    // param: _stride, type: Int32
    if (!is_numeric(_stride)) show_error($"{_GMFUNCTION_} :: _stride expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _stride);

    var __return_value__ = __terrain_get_heights(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _terrain
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Real} _dir_x
 * @param {Real} _dir_y
 * @param {Real} _dir_z
 * @param {Real} _distance
 * @returns {Struct.TerrainPoint}
 */
function terrain_raycast(_terrain, _x, _y, _z, _dir_x, _dir_y, _dir_z, _distance)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _dir_x, type: Float64
    if (!is_numeric(_dir_x)) show_error($"{_GMFUNCTION_} :: _dir_x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dir_x);

    // param: _dir_y, type: Float64
    if (!is_numeric(_dir_y)) show_error($"{_GMFUNCTION_} :: _dir_y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dir_y);

    // param: _dir_z, type: Float64
    if (!is_numeric(_dir_z)) show_error($"{_GMFUNCTION_} :: _dir_z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dir_z);

    // param: _distance, type: Float64
    if (!is_numeric(_distance)) show_error($"{_GMFUNCTION_} :: _distance expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _distance);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __terrain_raycast(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __TerrainPoint_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function terrain_raycast_distance (no wrapper is required)


// Skipping function terrain_raise (no wrapper is required)


// Skipping function terrain_flatten (no wrapper is required)


// Skipping function terrain_smooth (no wrapper is required)


// Skipping function terrain_roughen (no wrapper is required)


// Skipping function terrain_paint (no wrapper is required)


// Skipping function terrain_dig (no wrapper is required)


/**
 * @param {Real} _terrain
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _width
 * @param {Real} _height
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _size_x
 * @param {Real} _size_y
 * @param {Real} _angle
 * @param {Real} _amount
 * @param {Real} _mode
 * @returns {Real}
 */
function terrain_stamp(_terrain, _buffer, _offset, _width, _height, _x, _y, _size_x, _size_y, _angle, _amount, _mode)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _size_x, type: Float64
    if (!is_numeric(_size_x)) show_error($"{_GMFUNCTION_} :: _size_x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size_x);

    // param: _size_y, type: Float64
    if (!is_numeric(_size_y)) show_error($"{_GMFUNCTION_} :: _size_y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size_y);

    // param: _angle, type: Float64
    if (!is_numeric(_angle)) show_error($"{_GMFUNCTION_} :: _angle expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _angle);

    // param: _amount, type: Float64
    if (!is_numeric(_amount)) show_error($"{_GMFUNCTION_} :: _amount expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _amount);

    // param: _mode, type: Int32
    if (!is_numeric(_mode)) show_error($"{_GMFUNCTION_} :: _mode expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _mode);

    var __return_value__ = __terrain_stamp(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function terrain_rain (no wrapper is required)


/**
 * @param {Real} _terrain
 * @param {Real} _x1
 * @param {Real} _y1
 * @param {Real} _x2
 * @param {Real} _y2
 * @param {Struct.TerrainErosion} _options
 * @returns {Real}
 */
function terrain_erode(_terrain, _x1, _y1, _x2, _y2, _options)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _x1, type: Float64
    if (!is_numeric(_x1)) show_error($"{_GMFUNCTION_} :: _x1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x1);

    // param: _y1, type: Float64
    if (!is_numeric(_y1)) show_error($"{_GMFUNCTION_} :: _y1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y1);

    // param: _x2, type: Float64
    if (!is_numeric(_x2)) show_error($"{_GMFUNCTION_} :: _x2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x2);

    // param: _y2, type: Float64
    if (!is_numeric(_y2)) show_error($"{_GMFUNCTION_} :: _y2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y2);

    // param: _options, type: struct TerrainErosion
    if (_options.__uid != 1946510455) show_error($"{_GMFUNCTION_} :: _options expected TerrainErosion", true);
    __TerrainErosion_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    var __return_value__ = __terrain_erode(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _terrain
 * @returns {Struct.TerrainArea}
 */
function terrain_take_changes(_terrain)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __terrain_take_changes(_terrain, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __TerrainArea_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function terrain_undo_begin (no wrapper is required)


// Skipping function terrain_undo_end (no wrapper is required)


// Skipping function terrain_undo (no wrapper is required)


// Skipping function terrain_redo (no wrapper is required)


// Skipping function terrain_undo_clear (no wrapper is required)


// Skipping function terrain_undo_limit (no wrapper is required)


/**
 * @param {Real} _terrain
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _format
 * @param {Real} _width
 * @param {Real} _height
 * @param {Real} _low
 * @param {Real} _high
 * @returns {Real}
 */
function terrain_import(_terrain, _buffer, _offset, _format, _width, _height, _low, _high)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _format, type: Int32
    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _format);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _low, type: Float64
    if (!is_numeric(_low)) show_error($"{_GMFUNCTION_} :: _low expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _low);

    // param: _high, type: Float64
    if (!is_numeric(_high)) show_error($"{_GMFUNCTION_} :: _high expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _high);

    var __return_value__ = __terrain_import(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _terrain
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Real} _low
 * @param {Real} _high
 * @returns {Real}
 */
function terrain_import_png(_terrain, _buffer, _offset, _size, _low, _high)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _low, type: Float64
    if (!is_numeric(_low)) show_error($"{_GMFUNCTION_} :: _low expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _low);

    // param: _high, type: Float64
    if (!is_numeric(_high)) show_error($"{_GMFUNCTION_} :: _high expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _high);

    var __return_value__ = __terrain_import_png(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Struct.TerrainPng}
 */
function terrain_png_get_info(_buffer, _offset, _size)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __terrain_png_get_info(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __TerrainPng_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function terrain_export_png (no wrapper is required)


/**
 * @param {Real} _terrain
 * @param {Real} _point_x
 * @param {Real} _point_y
 * @param {Real} _width
 * @param {Real} _height
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function terrain_read_heights(_terrain, _point_x, _point_y, _width, _height, _buffer, _offset)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _point_x, type: Int32
    if (!is_numeric(_point_x)) show_error($"{_GMFUNCTION_} :: _point_x expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _point_x);

    // param: _point_y, type: Int32
    if (!is_numeric(_point_y)) show_error($"{_GMFUNCTION_} :: _point_y expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _point_y);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    var __return_value__ = __terrain_read_heights(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _terrain
 * @param {Real} _point_x
 * @param {Real} _point_y
 * @param {Real} _width
 * @param {Real} _height
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function terrain_write_heights(_terrain, _point_x, _point_y, _width, _height, _buffer, _offset)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _point_x, type: Int32
    if (!is_numeric(_point_x)) show_error($"{_GMFUNCTION_} :: _point_x expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _point_x);

    // param: _point_y, type: Int32
    if (!is_numeric(_point_y)) show_error($"{_GMFUNCTION_} :: _point_y expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _point_y);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    var __return_value__ = __terrain_write_heights(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _terrain
 * @param {Real} _point_x
 * @param {Real} _point_y
 * @param {Real} _width
 * @param {Real} _height
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function terrain_read_weights(_terrain, _point_x, _point_y, _width, _height, _buffer, _offset)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _point_x, type: Int32
    if (!is_numeric(_point_x)) show_error($"{_GMFUNCTION_} :: _point_x expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _point_x);

    // param: _point_y, type: Int32
    if (!is_numeric(_point_y)) show_error($"{_GMFUNCTION_} :: _point_y expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _point_y);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    var __return_value__ = __terrain_read_weights(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _terrain
 * @param {Real} _point_x
 * @param {Real} _point_y
 * @param {Real} _width
 * @param {Real} _height
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function terrain_write_weights(_terrain, _point_x, _point_y, _width, _height, _buffer, _offset)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _point_x, type: Int32
    if (!is_numeric(_point_x)) show_error($"{_GMFUNCTION_} :: _point_x expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _point_x);

    // param: _point_y, type: Int32
    if (!is_numeric(_point_y)) show_error($"{_GMFUNCTION_} :: _point_y expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _point_y);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    var __return_value__ = __terrain_write_weights(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _terrain
 * @param {Real} _cell_x
 * @param {Real} _cell_y
 * @param {Real} _width
 * @param {Real} _height
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function terrain_read_holes(_terrain, _cell_x, _cell_y, _width, _height, _buffer, _offset)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _cell_x, type: Int32
    if (!is_numeric(_cell_x)) show_error($"{_GMFUNCTION_} :: _cell_x expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _cell_x);

    // param: _cell_y, type: Int32
    if (!is_numeric(_cell_y)) show_error($"{_GMFUNCTION_} :: _cell_y expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _cell_y);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    var __return_value__ = __terrain_read_holes(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _terrain
 * @param {Real} _cell_x
 * @param {Real} _cell_y
 * @param {Real} _width
 * @param {Real} _height
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function terrain_write_holes(_terrain, _cell_x, _cell_y, _width, _height, _buffer, _offset)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _cell_x, type: Int32
    if (!is_numeric(_cell_x)) show_error($"{_GMFUNCTION_} :: _cell_x expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _cell_x);

    // param: _cell_y, type: Int32
    if (!is_numeric(_cell_y)) show_error($"{_GMFUNCTION_} :: _cell_y expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _cell_y);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    var __return_value__ = __terrain_write_holes(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _terrain
 * @param {Real} _layer
 * @param {Struct.TerrainRule} _options
 * @returns {Real}
 */
function terrain_rule_add(_terrain, _layer, _options)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _layer, type: Int32
    if (!is_numeric(_layer)) show_error($"{_GMFUNCTION_} :: _layer expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _layer);

    // param: _options, type: struct TerrainRule
    if (_options.__uid != 1006081496) show_error($"{_GMFUNCTION_} :: _options expected TerrainRule", true);
    __TerrainRule_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    var __return_value__ = __terrain_rule_add(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function terrain_rules_clear (no wrapper is required)


// Skipping function terrain_rules_apply (no wrapper is required)


/**
 * @param {Real} _terrain
 * @param {Real} _x1
 * @param {Real} _y1
 * @param {Real} _x2
 * @param {Real} _y2
 * @param {Struct.TerrainScatter} _options
 * @returns {Real}
 */
function terrain_scatter(_terrain, _x1, _y1, _x2, _y2, _options)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _x1, type: Float64
    if (!is_numeric(_x1)) show_error($"{_GMFUNCTION_} :: _x1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x1);

    // param: _y1, type: Float64
    if (!is_numeric(_y1)) show_error($"{_GMFUNCTION_} :: _y1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y1);

    // param: _x2, type: Float64
    if (!is_numeric(_x2)) show_error($"{_GMFUNCTION_} :: _x2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x2);

    // param: _y2, type: Float64
    if (!is_numeric(_y2)) show_error($"{_GMFUNCTION_} :: _y2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y2);

    // param: _options, type: struct TerrainScatter
    if (_options.__uid != 3075586092) show_error($"{_GMFUNCTION_} :: _options expected TerrainScatter", true);
    __TerrainScatter_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    var __return_value__ = __terrain_scatter(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _model
 * @param {Real} _model_offset
 * @param {Real} _vertices
 * @param {Real} _stride
 * @param {Bool} _normals
 * @param {Id.Buffer} _places
 * @param {Real} _places_offset
 * @param {Real} _count
 * @param {Real} _lean
 * @returns {Real}
 */
function terrain_bake(_model, _model_offset, _vertices, _stride, _normals, _places, _places_offset, _count, _lean)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _model, type: Buffer
    if (!buffer_exists(_model)) show_error($"{_GMFUNCTION_} :: _model expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_model), buffer_get_size(_model));

    // param: _model_offset, type: Float64
    if (!is_numeric(_model_offset)) show_error($"{_GMFUNCTION_} :: _model_offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _model_offset);

    // param: _vertices, type: Int32
    if (!is_numeric(_vertices)) show_error($"{_GMFUNCTION_} :: _vertices expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _vertices);

    // param: _stride, type: Int32
    if (!is_numeric(_stride)) show_error($"{_GMFUNCTION_} :: _stride expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _stride);

    // param: _normals, type: Bool
    if (!is_bool(_normals)) show_error($"{_GMFUNCTION_} :: _normals expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _normals);

    // param: _places, type: Buffer
    if (!buffer_exists(_places)) show_error($"{_GMFUNCTION_} :: _places expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_places), buffer_get_size(_places));

    // param: _places_offset, type: Float64
    if (!is_numeric(_places_offset)) show_error($"{_GMFUNCTION_} :: _places_offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _places_offset);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    // param: _lean, type: Float64
    if (!is_numeric(_lean)) show_error($"{_GMFUNCTION_} :: _lean expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _lean);

    var __return_value__ = __terrain_bake(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function terrain_mesh_build (no wrapper is required)


// Skipping function terrain_lod_set_range (no wrapper is required)


/**
 * @param {Real} _terrain
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Id.Buffer} _buffer
 * @param {Bool} _wait
 * @returns {Real}
 */
function terrain_lod_select(_terrain, _x, _y, _z, _buffer, _wait)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _wait, type: Bool
    if (!is_bool(_wait)) show_error($"{_GMFUNCTION_} :: _wait expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _wait);

    var __return_value__ = __terrain_lod_select(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _terrain
 * @param {Id.Buffer} _buffer
 * @returns {Bool}
 */
function terrain_lod_take(_terrain, _buffer)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    var __return_value__ = __terrain_lod_take(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

// Skipping function terrain_lod_take_dropped (no wrapper is required)


// Skipping function terrain_lod_max_bytes (no wrapper is required)


// Skipping function terrain_lod_reset (no wrapper is required)


// Skipping function terrain_texture_create (no wrapper is required)


// Skipping function terrain_texture_destroy (no wrapper is required)


// Skipping function terrain_texture_move (no wrapper is required)


/**
 * @param {Real} _terrain
 * @param {Real} _texture
 * @returns {Struct.TerrainTextureInfo}
 */
function terrain_texture_get_info(_terrain, _texture)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __terrain_texture_get_info(_terrain, _texture, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __TerrainTextureInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _terrain
 * @param {Real} _texture
 * @param {Id.Buffer} _buffer
 * @param {Real} _blocks
 * @returns {Real}
 */
function terrain_texture_take(_terrain, _texture, _buffer, _blocks)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _texture, type: Int32
    if (!is_numeric(_texture)) show_error($"{_GMFUNCTION_} :: _texture expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _texture);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _blocks, type: Int32
    if (!is_numeric(_blocks)) show_error($"{_GMFUNCTION_} :: _blocks expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _blocks);

    var __return_value__ = __terrain_texture_take(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _terrain
 * @param {Real} _texture
 * @param {Id.Buffer} _buffer
 * @returns {Bool}
 */
function terrain_texture_take_all(_terrain, _texture, _buffer)
{
    var __available__ = __GMTerrain_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _terrain, type: Float64
    if (!is_numeric(_terrain)) show_error($"{_GMFUNCTION_} :: _terrain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _terrain);

    // param: _texture, type: Int32
    if (!is_numeric(_texture)) show_error($"{_GMFUNCTION_} :: _texture expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _texture);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMTerrain_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    var __return_value__ = __terrain_texture_take_all(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

// Skipping function terrain_texture_reset (no wrapper is required)


/// @ignore
function __GMTerrain_get_decoders()
{
    static __decoders__ = [
        __TerrainInfo_decode,
        __TerrainPoint_decode,
        __TerrainArea_decode,
        __TerrainTextureInfo_decode,
        __TerrainPng_decode,
        __TerrainRule_decode,
        __TerrainScatter_decode,
        __TerrainErosion_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMTerrain_is_available()
{
    static __available__ = extension_exists("GMTerrain");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export TerrainError, TerrainFormat, TerrainPrecision, TerrainStamp, TerrainTexture, TerrainVertex, TerrainInfo, TerrainPoint, TerrainArea, TerrainTextureInfo, TerrainPng, TerrainRule, TerrainScatter, TerrainErosion, terrain_result_read, terrain_get_info, terrain_open_buffer, terrain_changes_load, terrain_sample, terrain_get_heights, terrain_raycast, terrain_stamp, terrain_erode, terrain_take_changes, terrain_import, terrain_import_png, terrain_png_get_info, terrain_read_heights, terrain_write_heights, terrain_read_weights, terrain_write_weights, terrain_read_holes, terrain_write_holes, terrain_rule_add, terrain_scatter, terrain_bake, terrain_lod_select, terrain_lod_take, terrain_texture_get_info, terrain_texture_take, terrain_texture_take_all
