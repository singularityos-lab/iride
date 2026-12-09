#include "libiride.h"
#include "iride_core.h"

int iride_still(const uint8_t *data, size_t len, uint32_t pixels, uint32_t scheme,
                uint32_t accent, uint8_t *out, size_t out_len, uint32_t *size)
{
    uint8_t history[32768], codes[1024];
    return iride_core_still(data, len, pixels, scheme, accent, out, out_len,
                            size, history, codes);
}

int iride_prepare(const uint8_t *data, size_t len, uint32_t pixels,
                  uint8_t *work, size_t work_len)
{
    uint8_t history[32768], codes[1024];
    return iride_core_prepare(data, len, pixels, work, work_len, history, codes);
}
