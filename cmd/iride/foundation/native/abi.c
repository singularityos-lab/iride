#include <errno.h>
#include <stdint.h>
#include <string.h>

float iride_tool_float32(double value)
{
    return (float)value;
}

uint32_t iride_tool_float_bits(float value)
{
    uint32_t bits;
    memcpy(&bits, &value, sizeof bits);
    return bits;
}

int iride_tool_errno(void)
{
    return errno;
}

size_t iride_tool_stride(const void *start, const void *next)
{
    return (uintptr_t)next - (uintptr_t)start;
}

size_t iride_tool_strlen(const uint8_t *text)
{
    return strlen((const char *)text);
}

extern void *g_try_malloc_n(size_t count, size_t width);

#define IRIDE_ROWS(name) \
    void *iride_tool_alloc_##name(size_t count, size_t width) \
    { \
        return g_try_malloc_n(count, width); \
    }

IRIDE_ROWS(canvas)
IRIDE_ROWS(look)
IRIDE_ROWS(frame)
IRIDE_ROWS(position)
IRIDE_ROWS(track)

#define IRIDE_VIEW(name) \
    void *iride_tool_view_##name(void *rows) \
    { \
        return rows; \
    }

IRIDE_VIEW(canvas)
IRIDE_VIEW(look)
IRIDE_VIEW(frame)
IRIDE_VIEW(position)
IRIDE_VIEW(track)
