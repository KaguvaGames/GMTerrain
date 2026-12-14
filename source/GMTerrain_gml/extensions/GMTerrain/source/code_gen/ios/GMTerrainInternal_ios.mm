// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMTerrainInternal_ios.h"
#import "native/GMTerrainInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMTerrainInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMTerrainInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__terrain_get_version
{
    return __EXT_NATIVE__terrain_get_version();
}
- (double)__EXT_NATIVE__terrain_last_error_code
{
    return __EXT_NATIVE__terrain_last_error_code();
}
- (char*)__EXT_NATIVE__terrain_last_error
{
    return __EXT_NATIVE__terrain_last_error();
}
- (double)__EXT_NATIVE__terrain_set_threads:(double)enable
{
    return __EXT_NATIVE__terrain_set_threads(enable);
}
- (double)__EXT_NATIVE__terrain_get_threads
{
    return __EXT_NATIVE__terrain_get_threads();
}
- (double)__EXT_NATIVE____terrain_set_save_area:(char*)path
{
    return __EXT_NATIVE____terrain_set_save_area(path);
}
- (double)__EXT_NATIVE__terrain_destroy_all
{
    return __EXT_NATIVE__terrain_destroy_all();
}
- (double)__EXT_NATIVE__terrain_result_size
{
    return __EXT_NATIVE__terrain_result_size();
}
- (double)__EXT_NATIVE__terrain_result_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_result_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_result_clear
{
    return __EXT_NATIVE__terrain_result_clear();
}
- (double)__EXT_NATIVE__terrain_create:(double)cells_x arg1:(double)cells_y arg2:(double)cell_size arg3:(double)layers arg4:(double)tile
{
    return __EXT_NATIVE__terrain_create(cells_x, cells_y, cell_size, layers, tile);
}
- (double)__EXT_NATIVE__terrain_destroy:(double)terrain
{
    return __EXT_NATIVE__terrain_destroy(terrain);
}
- (double)__EXT_NATIVE__terrain_exists:(double)terrain
{
    return __EXT_NATIVE__terrain_exists(terrain);
}
- (double)__EXT_NATIVE__terrain_get_info:(double)terrain arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__terrain_get_info(terrain, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__terrain_open:(char*)path arg1:(double)stream
{
    return __EXT_NATIVE__terrain_open(path, stream);
}
- (double)__EXT_NATIVE__terrain_open_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_open_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_is_ready:(double)terrain
{
    return __EXT_NATIVE__terrain_is_ready(terrain);
}
- (double)__EXT_NATIVE__terrain_save:(double)terrain arg1:(char*)path arg2:(double)precision
{
    return __EXT_NATIVE__terrain_save(terrain, path, precision);
}
- (double)__EXT_NATIVE__terrain_save_result:(double)terrain arg1:(double)precision
{
    return __EXT_NATIVE__terrain_save_result(terrain, precision);
}
- (double)__EXT_NATIVE__terrain_changes_save:(double)terrain
{
    return __EXT_NATIVE__terrain_changes_save(terrain);
}
- (double)__EXT_NATIVE__terrain_changes_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_changes_load(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_mark_saved:(double)terrain
{
    return __EXT_NATIVE__terrain_mark_saved(terrain);
}
- (double)__EXT_NATIVE__terrain_checksum:(double)terrain
{
    return __EXT_NATIVE__terrain_checksum(terrain);
}
- (double)__EXT_NATIVE__terrain_update:(double)terrain arg1:(double)milliseconds
{
    return __EXT_NATIVE__terrain_update(terrain, milliseconds);
}
- (double)__EXT_NATIVE__terrain_keep:(double)terrain arg1:(double)x arg2:(double)y arg3:(double)radius
{
    return __EXT_NATIVE__terrain_keep(terrain, x, y, radius);
}
- (double)__EXT_NATIVE__terrain_load_all:(double)terrain
{
    return __EXT_NATIVE__terrain_load_all(terrain);
}
- (double)__EXT_NATIVE__terrain_is_loaded:(double)terrain arg1:(double)x1 arg2:(double)y1 arg3:(double)x2 arg4:(double)y2
{
    return __EXT_NATIVE__terrain_is_loaded(terrain, x1, y1, x2, y2);
}
- (double)__EXT_NATIVE__terrain_set_memory_limit:(double)terrain arg1:(double)megabytes
{
    return __EXT_NATIVE__terrain_set_memory_limit(terrain, megabytes);
}
- (double)__EXT_NATIVE__terrain_get_height:(double)terrain arg1:(double)x arg2:(double)y
{
    return __EXT_NATIVE__terrain_get_height(terrain, x, y);
}
- (double)__EXT_NATIVE__terrain_get_slope:(double)terrain arg1:(double)x arg2:(double)y
{
    return __EXT_NATIVE__terrain_get_slope(terrain, x, y);
}
- (double)__EXT_NATIVE__terrain_get_weight:(double)terrain arg1:(double)x arg2:(double)y arg3:(double)layer
{
    return __EXT_NATIVE__terrain_get_weight(terrain, x, y, layer);
}
- (double)__EXT_NATIVE__terrain_is_hole:(double)terrain arg1:(double)x arg2:(double)y
{
    return __EXT_NATIVE__terrain_is_hole(terrain, x, y);
}
- (double)__EXT_NATIVE__terrain_sample:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__terrain_sample(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__terrain_get_heights:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_get_heights(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_raycast:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__terrain_raycast(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__terrain_raycast_distance:(double)terrain arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)dir_x arg5:(double)dir_y arg6:(double)dir_z arg7:(double)distance
{
    return __EXT_NATIVE__terrain_raycast_distance(terrain, x, y, z, dir_x, dir_y, dir_z, distance);
}
- (double)__EXT_NATIVE__terrain_raise:(double)terrain arg1:(double)x arg2:(double)y arg3:(double)radius arg4:(double)hardness arg5:(double)amount
{
    return __EXT_NATIVE__terrain_raise(terrain, x, y, radius, hardness, amount);
}
- (double)__EXT_NATIVE__terrain_flatten:(double)terrain arg1:(double)x arg2:(double)y arg3:(double)radius arg4:(double)hardness arg5:(double)height arg6:(double)strength
{
    return __EXT_NATIVE__terrain_flatten(terrain, x, y, radius, hardness, height, strength);
}
- (double)__EXT_NATIVE__terrain_smooth:(double)terrain arg1:(double)x arg2:(double)y arg3:(double)radius arg4:(double)hardness arg5:(double)strength
{
    return __EXT_NATIVE__terrain_smooth(terrain, x, y, radius, hardness, strength);
}
- (double)__EXT_NATIVE__terrain_roughen:(double)terrain arg1:(double)x arg2:(double)y arg3:(double)radius arg4:(double)hardness arg5:(double)amount arg6:(double)size arg7:(double)seed
{
    return __EXT_NATIVE__terrain_roughen(terrain, x, y, radius, hardness, amount, size, seed);
}
- (double)__EXT_NATIVE__terrain_paint:(double)terrain arg1:(double)x arg2:(double)y arg3:(double)radius arg4:(double)hardness arg5:(double)layer arg6:(double)strength
{
    return __EXT_NATIVE__terrain_paint(terrain, x, y, radius, hardness, layer, strength);
}
- (double)__EXT_NATIVE__terrain_dig:(double)terrain arg1:(double)x arg2:(double)y arg3:(double)radius arg4:(double)make
{
    return __EXT_NATIVE__terrain_dig(terrain, x, y, radius, make);
}
- (double)__EXT_NATIVE__terrain_stamp:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_stamp(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_rain:(double)terrain arg1:(double)x arg2:(double)y arg3:(double)radius arg4:(double)hardness arg5:(double)drops arg6:(double)seed
{
    return __EXT_NATIVE__terrain_rain(terrain, x, y, radius, hardness, drops, seed);
}
- (double)__EXT_NATIVE__terrain_erode:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_erode(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_take_changes:(double)terrain arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__terrain_take_changes(terrain, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__terrain_undo_begin:(double)terrain
{
    return __EXT_NATIVE__terrain_undo_begin(terrain);
}
- (double)__EXT_NATIVE__terrain_undo_end:(double)terrain
{
    return __EXT_NATIVE__terrain_undo_end(terrain);
}
- (double)__EXT_NATIVE__terrain_undo:(double)terrain
{
    return __EXT_NATIVE__terrain_undo(terrain);
}
- (double)__EXT_NATIVE__terrain_redo:(double)terrain
{
    return __EXT_NATIVE__terrain_redo(terrain);
}
- (double)__EXT_NATIVE__terrain_undo_clear:(double)terrain
{
    return __EXT_NATIVE__terrain_undo_clear(terrain);
}
- (double)__EXT_NATIVE__terrain_undo_limit:(double)terrain arg1:(double)megabytes
{
    return __EXT_NATIVE__terrain_undo_limit(terrain, megabytes);
}
- (double)__EXT_NATIVE__terrain_import:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_import(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_import_png:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_import_png(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_png_get_info:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__terrain_png_get_info(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__terrain_export_png:(double)terrain arg1:(double)low arg2:(double)high
{
    return __EXT_NATIVE__terrain_export_png(terrain, low, high);
}
- (double)__EXT_NATIVE__terrain_read_heights:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_read_heights(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_write_heights:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_write_heights(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_read_weights:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_read_weights(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_write_weights:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_write_weights(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_read_holes:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_read_holes(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_write_holes:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_write_holes(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_rule_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_rule_add(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_rules_clear:(double)terrain
{
    return __EXT_NATIVE__terrain_rules_clear(terrain);
}
- (double)__EXT_NATIVE__terrain_rules_apply:(double)terrain arg1:(double)x1 arg2:(double)y1 arg3:(double)x2 arg4:(double)y2
{
    return __EXT_NATIVE__terrain_rules_apply(terrain, x1, y1, x2, y2);
}
- (double)__EXT_NATIVE__terrain_scatter:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_scatter(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_bake:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_bake(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_mesh_build:(double)terrain arg1:(double)x1 arg2:(double)y1 arg3:(double)x2 arg4:(double)y2 arg5:(double)step arg6:(double)parts
{
    return __EXT_NATIVE__terrain_mesh_build(terrain, x1, y1, x2, y2, step, parts);
}
- (double)__EXT_NATIVE__terrain_lod_set_range:(double)terrain arg1:(double)cells
{
    return __EXT_NATIVE__terrain_lod_set_range(terrain, cells);
}
- (double)__EXT_NATIVE__terrain_lod_select:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_lod_select(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_lod_take:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_lod_take(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_lod_take_dropped:(double)terrain
{
    return __EXT_NATIVE__terrain_lod_take_dropped(terrain);
}
- (double)__EXT_NATIVE__terrain_lod_max_bytes:(double)terrain
{
    return __EXT_NATIVE__terrain_lod_max_bytes(terrain);
}
- (double)__EXT_NATIVE__terrain_lod_reset:(double)terrain
{
    return __EXT_NATIVE__terrain_lod_reset(terrain);
}
- (double)__EXT_NATIVE__terrain_texture_create:(double)terrain arg1:(double)kind arg2:(double)size arg3:(double)level
{
    return __EXT_NATIVE__terrain_texture_create(terrain, kind, size, level);
}
- (double)__EXT_NATIVE__terrain_texture_destroy:(double)terrain arg1:(double)texture
{
    return __EXT_NATIVE__terrain_texture_destroy(terrain, texture);
}
- (double)__EXT_NATIVE__terrain_texture_move:(double)terrain arg1:(double)texture arg2:(double)x arg3:(double)y
{
    return __EXT_NATIVE__terrain_texture_move(terrain, texture, x, y);
}
- (double)__EXT_NATIVE__terrain_texture_get_info:(double)terrain arg1:(double)texture arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__terrain_texture_get_info(terrain, texture, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__terrain_texture_take:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_texture_take(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_texture_take_all:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__terrain_texture_take_all(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__terrain_texture_reset:(double)terrain arg1:(double)texture
{
    return __EXT_NATIVE__terrain_texture_reset(terrain, texture);
}
- (double)__EXT_NATIVE__GMTerrain_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMTerrain_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

