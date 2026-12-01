#include "foundation/freestanding.h"

static fdn_context context = FDN_CONTEXT_INIT;

fdn_context *fdn_hook_context(void)
{
    return &context;
}

_Noreturn void fdn_hook_panic(fdn_string message, const fdn_panic_location *location)
{
    (void) message;
    (void) location;
    __builtin_trap();
}

double floor(double value)
{
    return __builtin_floor(value);
}
