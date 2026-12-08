#define GDK_PIXBUF_ENABLE_BACKEND
#include <gdk-pixbuf/gdk-pixbuf.h>
#include <gio/gio.h>
#include <string.h>

#include "iride_core.h"

typedef struct {
    GdkPixbufModuleSizeFunc sized;
    GdkPixbufModulePreparedFunc prepared;
    GdkPixbufModuleUpdatedFunc updated;
    gpointer user;
    guchar *data;
    size_t size;
    size_t capacity;
} Load;

static gboolean fail(GError **err, int code, const char *message)
{
    g_set_error_literal(err, GDK_PIXBUF_ERROR, code, message);
    return FALSE;
}

static gpointer begin(GdkPixbufModuleSizeFunc sized, GdkPixbufModulePreparedFunc prepared,
                      GdkPixbufModuleUpdatedFunc updated, gpointer user, GError **err)
{
    Load *load = g_try_new0(Load, 1);
    if (!load) {
        fail(err, GDK_PIXBUF_ERROR_INSUFFICIENT_MEMORY, "out of memory");
        return NULL;
    }
    load->sized = sized;
    load->prepared = prepared;
    load->updated = updated;
    load->user = user;
    return load;
}

static gboolean more(gpointer context, const guchar *data, guint count, GError **err)
{
    Load *load = context;
    size_t capacity;
    if (iride_core_loader_reserve(load->size, count, load->capacity, &capacity) != 0)
        return fail(err, GDK_PIXBUF_ERROR_CORRUPT_IMAGE, "Iride file too large");
    if (capacity != load->capacity) {
        guchar *buffer = g_try_realloc(load->data, capacity);
        if (!buffer)
            return fail(err, GDK_PIXBUF_ERROR_INSUFFICIENT_MEMORY, "out of memory");
        load->data = buffer;
        load->capacity = capacity;
    }
    if (count != 0) {
        memcpy(load->data + load->size, data, count);
        load->size += count;
    }
    return TRUE;
}

static gboolean show(Load *load, GError **err)
{
    iride_core_ImageRow image;
    if (iride_core_loader_inspect(load->data, load->size, &image) != 0)
        return fail(err, GDK_PIXBUF_ERROR_CORRUPT_IMAGE, "damaged Iride file");
    int width = image.Side, height = image.Side;
    if (load->sized)
        load->sized(&width, &height, load->user);
    int rc = iride_core_loader_choose(load->data, load->size, width, height, &image);
    if (rc == -61)
        return fail(err, GDK_PIXBUF_ERROR_FAILED, "no size to load");
    if (rc != 0)
        return fail(err, GDK_PIXBUF_ERROR_CORRUPT_IMAGE, "damaged Iride image");

    GInputStream *stream = g_memory_input_stream_new_from_data(
        load->data + image.Data.Offset, image.Data.Length, NULL);
    GdkPixbuf *pixbuf = gdk_pixbuf_new_from_stream(stream, NULL, err);
    g_object_unref(stream);
    if (!pixbuf)
        return FALSE;
    if (load->prepared)
        load->prepared(pixbuf, NULL, load->user);
    if (load->updated)
        load->updated(pixbuf, 0, 0, image.Side, image.Side, load->user);
    g_object_unref(pixbuf);
    return TRUE;
}

static gboolean stop(gpointer context, GError **err)
{
    Load *load = context;
    gboolean ok = show(load, err);
    g_free(load->data);
    g_free(load);
    return ok;
}

void fill_vtable(GdkPixbufModule *module)
{
    module->begin_load = begin;
    module->load_increment = more;
    module->stop_load = stop;
}

void fill_info(GdkPixbufFormat *info)
{
    static GdkPixbufModulePattern signature[] = {
        { "IRIDE", NULL, 100 },
        { NULL, NULL, 0 },
    };
    static gchar *mimes[] = { "application/vnd.sinty.iride", NULL };
    static gchar *extensions[] = { "iride", NULL };

    info->name = "iride";
    info->signature = signature;
    info->description = "Iride icon";
    info->mime_types = mimes;
    info->extensions = extensions;
    info->flags = GDK_PIXBUF_FORMAT_THREADSAFE;
    info->license = "GPL";
}
