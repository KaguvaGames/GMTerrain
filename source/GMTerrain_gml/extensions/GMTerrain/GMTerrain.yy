{
  "$GMExtension": "",
  "%Name": "GMTerrain",
  "androidactivityinject": null,
  "androidclassname": "GMTerrain",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMTerrain",
  "copyToTargets": -1,
  "description": "Large 3D landscapes from height maps",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMTerrain.ext",
      "final": "terrain_destroy_all",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__terrain_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__terrain_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_set_threads",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} enable\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_set_threads",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_set_threads",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_get_threads",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_get_threads",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_get_threads",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_set_save_area",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE____terrain_set_save_area",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__terrain_set_save_area",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_destroy_all",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_destroy_all",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_destroy_all",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_result_size",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_result_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_result_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_result_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_result_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_result_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_result_clear",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_result_clear",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_result_clear",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_create",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} cells_x\n@param {Real} cells_y\n@param {Real} cell_size\n@param {Real} layers\n@param {Real} tile\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} terrain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_exists",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} terrain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_open",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {String} path\n@param {Real} stream\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_open",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_open",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_open_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_open_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_open_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_is_ready",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} terrain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_save",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {String} path\n@param {Real} precision\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_save",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_save",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_save_result",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} precision\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_save_result",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_save_result",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_changes_save",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} terrain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_changes_save",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_changes_save",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_changes_load",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_changes_load",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_changes_load",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_mark_saved",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} terrain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_mark_saved",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_mark_saved",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_checksum",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} terrain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_checksum",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_checksum",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_update",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} milliseconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_update",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_update",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_keep",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} x\n@param {Real} y\n@param {Real} radius\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_keep",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_keep",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_load_all",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} terrain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_load_all",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_load_all",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_is_loaded",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} x1\n@param {Real} y1\n@param {Real} x2\n@param {Real} y2\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_is_loaded",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_is_loaded",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_set_memory_limit",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} megabytes\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_set_memory_limit",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_set_memory_limit",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_get_height",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} x\n@param {Real} y\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_get_height",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_get_height",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_get_slope",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} x\n@param {Real} y\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_get_slope",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_get_slope",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_get_weight",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} x\n@param {Real} y\n@param {Real} layer\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_get_weight",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_get_weight",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_is_hole",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} x\n@param {Real} y\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_is_hole",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_is_hole",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_sample",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_sample",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_sample",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_get_heights",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_get_heights",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_get_heights",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_raycast",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_raycast",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_raycast",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_raycast_distance",
          "argCount": 8,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} dir_x\n@param {Real} dir_y\n@param {Real} dir_z\n@param {Real} distance\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_raycast_distance",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_raycast_distance",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_raise",
          "argCount": 6,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} x\n@param {Real} y\n@param {Real} radius\n@param {Real} hardness\n@param {Real} amount\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_raise",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_raise",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_flatten",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} x\n@param {Real} y\n@param {Real} radius\n@param {Real} hardness\n@param {Real} height\n@param {Real} strength\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_flatten",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_flatten",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_smooth",
          "argCount": 6,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} x\n@param {Real} y\n@param {Real} radius\n@param {Real} hardness\n@param {Real} strength\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_smooth",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_smooth",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_roughen",
          "argCount": 8,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} x\n@param {Real} y\n@param {Real} radius\n@param {Real} hardness\n@param {Real} amount\n@param {Real} size\n@param {Real} seed\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_roughen",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_roughen",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_paint",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} x\n@param {Real} y\n@param {Real} radius\n@param {Real} hardness\n@param {Real} layer\n@param {Real} strength\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_paint",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_paint",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_dig",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} x\n@param {Real} y\n@param {Real} radius\n@param {Real} make\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_dig",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_dig",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_stamp",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_stamp",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_stamp",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_rain",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} x\n@param {Real} y\n@param {Real} radius\n@param {Real} hardness\n@param {Real} drops\n@param {Real} seed\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_rain",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_rain",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_erode",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_erode",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_erode",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_take_changes",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_take_changes",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_take_changes",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_undo_begin",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} terrain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_undo_begin",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_undo_begin",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_undo_end",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} terrain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_undo_end",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_undo_end",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_undo",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} terrain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_undo",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_undo",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_redo",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} terrain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_redo",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_redo",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_undo_clear",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} terrain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_undo_clear",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_undo_clear",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_undo_limit",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} megabytes\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_undo_limit",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_undo_limit",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_import",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_import",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_import",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_import_png",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_import_png",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_import_png",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_png_get_info",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_png_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_png_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_export_png",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} low\n@param {Real} high\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_export_png",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_export_png",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_read_heights",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_read_heights",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_read_heights",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_write_heights",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_write_heights",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_write_heights",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_read_weights",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_read_weights",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_read_weights",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_write_weights",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_write_weights",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_write_weights",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_read_holes",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_read_holes",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_read_holes",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_write_holes",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_write_holes",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_write_holes",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_rule_add",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_rule_add",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_rule_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_rules_clear",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} terrain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_rules_clear",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_rules_clear",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_rules_apply",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} x1\n@param {Real} y1\n@param {Real} x2\n@param {Real} y2\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_rules_apply",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_rules_apply",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_scatter",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_scatter",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_scatter",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_bake",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_bake",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_bake",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_mesh_build",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} x1\n@param {Real} y1\n@param {Real} x2\n@param {Real} y2\n@param {Real} step\n@param {Real} parts\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_mesh_build",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_mesh_build",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_lod_set_range",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} cells\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_lod_set_range",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_lod_set_range",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_lod_select",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_lod_select",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_lod_select",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_lod_take",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_lod_take",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_lod_take",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_lod_take_dropped",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} terrain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_lod_take_dropped",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_lod_take_dropped",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_lod_max_bytes",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} terrain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_lod_max_bytes",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_lod_max_bytes",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_lod_reset",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} terrain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_lod_reset",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_lod_reset",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_texture_create",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} kind\n@param {Real} size\n@param {Real} level\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_texture_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_texture_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_texture_destroy",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} texture\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_texture_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_texture_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_texture_move",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} texture\n@param {Real} x\n@param {Real} y\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_texture_move",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_texture_move",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_texture_get_info",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} texture\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_texture_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_texture_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_texture_take",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_texture_take",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_texture_take",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__terrain_texture_take_all",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_texture_take_all",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__terrain_texture_take_all",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "terrain_texture_reset",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} terrain\n@param {Real} texture\n@returns {Real}",
          "externalName": "__EXT_NATIVE__terrain_texture_reset",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "terrain_texture_reset",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMTerrain_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMTerrain_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMTerrain_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMTerrain.js",
          "name": "GMTerrain.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMTerrain.dll",
          "name": "GMTerrain.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMTerrain.dylib",
          "name": "libGMTerrain.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMTerrain.so",
          "name": "libGMTerrain.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMTerrain.xcframework",
      "embed": 0,
      "name": "GMTerrain.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMTerrain",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMTerrain",
    "path": "folders/GMTerrain.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}