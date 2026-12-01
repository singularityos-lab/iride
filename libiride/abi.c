#include "libiride.h"
#include "iride_core.h"

int iride_look(const uint8_t *data, size_t len, uint32_t scheme, int accented,
               const uint8_t **black, size_t *black_len,
               const uint8_t **white, size_t *white_len)
{
    iride_core_LookSelection selection;
    int rc = iride_core_look(data, len, scheme, accented != 0, &selection);
    if (rc != 0)
        return rc;
    *black = data + selection.BlackAt;
    *black_len = selection.BlackLen;
    *white = selection.WhiteLen ? data + selection.WhiteAt : NULL;
    *white_len = selection.WhiteLen;
    return 0;
}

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
