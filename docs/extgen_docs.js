/**
 * @function_partial terrain_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial terrain_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial terrain_set_threads
 * @param {Bool} enable
 * @function_end
 */

/**
 * @function_partial terrain_get_threads
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __terrain_set_save_area
 * @param {String} path
 * @function_end
 */

/**
 * @function_partial terrain_destroy_all
 * @function_end
 */

/**
 * @function_partial terrain_result_size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_result_read
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_result_clear
 * @function_end
 */

/**
 * @function_partial terrain_create
 * @param {Real} cells_x
 * @param {Real} cells_y
 * @param {Real} cell_size
 * @param {Real} layers
 * @param {Real} tile
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_destroy
 * @param {Real} terrain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_exists
 * @param {Real} terrain
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial terrain_get_info
 * @param {Real} terrain
 * @returns {Struct.TerrainInfo}
 * @function_end
 */

/**
 * @function_partial terrain_open
 * @param {String} path
 * @param {Bool} stream
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_open_buffer
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Bool} stream
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_is_ready
 * @param {Real} terrain
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial terrain_save
 * @param {Real} terrain
 * @param {String} path
 * @param {Real} precision
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_save_result
 * @param {Real} terrain
 * @param {Real} precision
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_changes_save
 * @param {Real} terrain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_changes_load
 * @param {Real} terrain
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_mark_saved
 * @param {Real} terrain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_checksum
 * @param {Real} terrain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_update
 * @param {Real} terrain
 * @param {Real} milliseconds
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_keep
 * @param {Real} terrain
 * @param {Real} x
 * @param {Real} y
 * @param {Real} radius
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_load_all
 * @param {Real} terrain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_is_loaded
 * @param {Real} terrain
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} x2
 * @param {Real} y2
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial terrain_set_memory_limit
 * @param {Real} terrain
 * @param {Real} megabytes
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_get_height
 * @param {Real} terrain
 * @param {Real} x
 * @param {Real} y
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_get_slope
 * @param {Real} terrain
 * @param {Real} x
 * @param {Real} y
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_get_weight
 * @param {Real} terrain
 * @param {Real} x
 * @param {Real} y
 * @param {Real} layer
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_is_hole
 * @param {Real} terrain
 * @param {Real} x
 * @param {Real} y
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial terrain_sample
 * @param {Real} terrain
 * @param {Real} x
 * @param {Real} y
 * @returns {Struct.TerrainPoint}
 * @function_end
 */

/**
 * @function_partial terrain_get_heights
 * @param {Real} terrain
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} count
 * @param {Real} stride
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_raycast
 * @param {Real} terrain
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} dir_x
 * @param {Real} dir_y
 * @param {Real} dir_z
 * @param {Real} distance
 * @returns {Struct.TerrainPoint}
 * @function_end
 */

/**
 * @function_partial terrain_raycast_distance
 * @param {Real} terrain
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} dir_x
 * @param {Real} dir_y
 * @param {Real} dir_z
 * @param {Real} distance
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_raise
 * @param {Real} terrain
 * @param {Real} x
 * @param {Real} y
 * @param {Real} radius
 * @param {Real} hardness
 * @param {Real} amount
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_flatten
 * @param {Real} terrain
 * @param {Real} x
 * @param {Real} y
 * @param {Real} radius
 * @param {Real} hardness
 * @param {Real} height
 * @param {Real} strength
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_smooth
 * @param {Real} terrain
 * @param {Real} x
 * @param {Real} y
 * @param {Real} radius
 * @param {Real} hardness
 * @param {Real} strength
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_roughen
 * @param {Real} terrain
 * @param {Real} x
 * @param {Real} y
 * @param {Real} radius
 * @param {Real} hardness
 * @param {Real} amount
 * @param {Real} size
 * @param {Real} seed
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_paint
 * @param {Real} terrain
 * @param {Real} x
 * @param {Real} y
 * @param {Real} radius
 * @param {Real} hardness
 * @param {Real} layer
 * @param {Real} strength
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_dig
 * @param {Real} terrain
 * @param {Real} x
 * @param {Real} y
 * @param {Real} radius
 * @param {Bool} make
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_stamp
 * @param {Real} terrain
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} width
 * @param {Real} height
 * @param {Real} x
 * @param {Real} y
 * @param {Real} size_x
 * @param {Real} size_y
 * @param {Real} angle
 * @param {Real} amount
 * @param {Real} mode
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_rain
 * @param {Real} terrain
 * @param {Real} x
 * @param {Real} y
 * @param {Real} radius
 * @param {Real} hardness
 * @param {Real} drops
 * @param {Real} seed
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_erode
 * @param {Real} terrain
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Struct.TerrainErosion} options
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_take_changes
 * @param {Real} terrain
 * @returns {Struct.TerrainArea}
 * @function_end
 */

/**
 * @function_partial terrain_undo_begin
 * @param {Real} terrain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_undo_end
 * @param {Real} terrain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_undo
 * @param {Real} terrain
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial terrain_redo
 * @param {Real} terrain
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial terrain_undo_clear
 * @param {Real} terrain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_undo_limit
 * @param {Real} terrain
 * @param {Real} megabytes
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_import
 * @param {Real} terrain
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} format
 * @param {Real} width
 * @param {Real} height
 * @param {Real} low
 * @param {Real} high
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_import_png
 * @param {Real} terrain
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Real} low
 * @param {Real} high
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_png_get_info
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Struct.TerrainPng}
 * @function_end
 */

/**
 * @function_partial terrain_export_png
 * @param {Real} terrain
 * @param {Real} low
 * @param {Real} high
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_read_heights
 * @param {Real} terrain
 * @param {Real} point_x
 * @param {Real} point_y
 * @param {Real} width
 * @param {Real} height
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_write_heights
 * @param {Real} terrain
 * @param {Real} point_x
 * @param {Real} point_y
 * @param {Real} width
 * @param {Real} height
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_read_weights
 * @param {Real} terrain
 * @param {Real} point_x
 * @param {Real} point_y
 * @param {Real} width
 * @param {Real} height
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_write_weights
 * @param {Real} terrain
 * @param {Real} point_x
 * @param {Real} point_y
 * @param {Real} width
 * @param {Real} height
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_read_holes
 * @param {Real} terrain
 * @param {Real} cell_x
 * @param {Real} cell_y
 * @param {Real} width
 * @param {Real} height
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_write_holes
 * @param {Real} terrain
 * @param {Real} cell_x
 * @param {Real} cell_y
 * @param {Real} width
 * @param {Real} height
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_rule_add
 * @param {Real} terrain
 * @param {Real} layer
 * @param {Struct.TerrainRule} options
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_rules_clear
 * @param {Real} terrain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_rules_apply
 * @param {Real} terrain
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} x2
 * @param {Real} y2
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_scatter
 * @param {Real} terrain
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Struct.TerrainScatter} options
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_bake
 * @param {Buffer} model
 * @param {Real} model_offset
 * @param {Real} vertices
 * @param {Real} stride
 * @param {Bool} normals
 * @param {Buffer} places
 * @param {Real} places_offset
 * @param {Real} count
 * @param {Real} lean
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_mesh_build
 * @param {Real} terrain
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} step
 * @param {Real} parts
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_lod_set_range
 * @param {Real} terrain
 * @param {Real} cells
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_lod_select
 * @param {Real} terrain
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Buffer} buffer
 * @param {Bool} wait
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_lod_take
 * @param {Real} terrain
 * @param {Buffer} buffer
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial terrain_lod_take_dropped
 * @param {Real} terrain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_lod_max_bytes
 * @param {Real} terrain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_lod_reset
 * @param {Real} terrain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_texture_create
 * @param {Real} terrain
 * @param {Real} kind
 * @param {Real} size
 * @param {Real} level
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_texture_destroy
 * @param {Real} terrain
 * @param {Real} texture
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_texture_move
 * @param {Real} terrain
 * @param {Real} texture
 * @param {Real} x
 * @param {Real} y
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_texture_get_info
 * @param {Real} terrain
 * @param {Real} texture
 * @returns {Struct.TerrainTextureInfo}
 * @function_end
 */

/**
 * @function_partial terrain_texture_take
 * @param {Real} terrain
 * @param {Real} texture
 * @param {Buffer} buffer
 * @param {Real} blocks
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial terrain_texture_take_all
 * @param {Real} terrain
 * @param {Real} texture
 * @param {Buffer} buffer
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial terrain_texture_reset
 * @param {Real} terrain
 * @param {Real} texture
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial TerrainInfo
 * @member {Real} cells_x
 * @member {Real} cells_y
 * @member {Real} cell_size
 * @member {Real} layers
 * @member {Real} tile
 * @member {Real} levels
 * @member {Real} size_x
 * @member {Real} size_y
 * @member {Real} low
 * @member {Real} high
 * @member {Real} state
 * @member {Bool} streaming
 * @member {Real} tiles
 * @member {Real} tiles_all
 * @member {Real} loading
 * @member {Real} memory
 * @member {Real} meshes
 * @member {Real} meshes_waiting
 * @member {Real} missing
 * @member {Real} undo_steps
 * @member {Real} redo_steps
 * @member {Real} undo_bytes
 * @member {String} stream_error
 * @struct_end
 */

/**
 * @struct_partial TerrainPoint
 * @member {Bool} hit
 * @member {Real} x
 * @member {Real} y
 * @member {Real} z
 * @member {Real} distance
 * @member {Real} normal_x
 * @member {Real} normal_y
 * @member {Real} normal_z
 * @member {Real} face_x
 * @member {Real} face_y
 * @member {Real} face_z
 * @member {Real} slope
 * @member {Real} layer
 * @member {Bool} hole
 * @member {Bool} below
 * @member {Real} level
 * @struct_end
 */

/**
 * @struct_partial TerrainArea
 * @member {Bool} any
 * @member {Real} x1
 * @member {Real} y1
 * @member {Real} x2
 * @member {Real} y2
 * @struct_end
 */

/**
 * @struct_partial TerrainTextureInfo
 * @member {Real} width
 * @member {Real} height
 * @member {Real} level
 * @member {Bool} whole
 * @member {Real} blocks_waiting
 * @member {Real} x
 * @member {Real} y
 * @member {Real} radius
 * @struct_end
 */

/**
 * @struct_partial TerrainPng
 * @member {Bool} ok
 * @member {Real} width
 * @member {Real} height
 * @member {Real} bits
 * @struct_end
 */

/**
 * @struct_partial TerrainRule
 * @member {Real} [low]
 * @member {Real} [high]
 * @member {Real} [fade]
 * @member {Real} [slope_low]
 * @member {Real} [slope_high]
 * @member {Real} [slope_fade]
 * @member {Real} [wobble]
 * @member {Real} [wobble_size]
 * @member {Real} [strength]
 * @member {Real} [seed]
 * @struct_end
 */

/**
 * @struct_partial TerrainScatter
 * @member {Real} [spacing]
 * @member {Real} [jitter]
 * @member {Real} [density]
 * @member {Real} [low]
 * @member {Real} [high]
 * @member {Real} [slope_low]
 * @member {Real} [slope_high]
 * @member {Real} [layer]
 * @member {Real} [weight]
 * @member {Real} [scale_low]
 * @member {Real} [scale_high]
 * @member {Real} [clump]
 * @member {Real} [clump_size]
 * @member {Real} [sink]
 * @member {Real} [seed]
 * @struct_end
 */

/**
 * @struct_partial TerrainErosion
 * @member {Real} [drops]
 * @member {Real} [life]
 * @member {Real} [inertia]
 * @member {Real} [capacity]
 * @member {Real} [erode]
 * @member {Real} [deposit]
 * @member {Real} [evaporate]
 * @member {Real} [radius]
 * @member {Real} [seed]
 * @struct_end
 */

/**
 * @enum_partial TerrainError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member BufferTooSmall
 * @member InvalidData
 * @member NotFound
 * @member FileFailed
 * @member NotLoaded
 * @member Busy
 * @member OutOfMemory
 * @enum_end
 */

/**
 * @enum_partial TerrainFormat
 * @member F32
 * @member U16
 * @member S16
 * @member U16Big
 * @member U8
 * @enum_end
 */

/**
 * @enum_partial TerrainPrecision
 * @member Small
 * @member Exact
 * @enum_end
 */

/**
 * @enum_partial TerrainStamp
 * @member Add
 * @member Highest
 * @member Lowest
 * @member Replace
 * @enum_end
 */

/**
 * @enum_partial TerrainTexture
 * @member Normals
 * @member Layers1
 * @member Layers4
 * @member Layers7
 * @enum_end
 */

/**
 * @enum_partial TerrainVertex
 * @member Position
 * @member Normal
 * @member Colour
 * @member Texcoord
 * @enum_end
 */

