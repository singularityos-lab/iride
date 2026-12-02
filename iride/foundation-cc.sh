#!/bin/sh
set -eu
set -f

for arg in "$@"; do
    if [ "$arg" = "-c" ]; then
        exec ${IRIDE_CC:-cc} ${IRIDE_CPPFLAGS:-} ${IRIDE_CFLAGS:-} "$@"
    fi
done

libs=$("${IRIDE_PKG_CONFIG:-pkg-config}" --libs gtk4 cairo)
exec ${IRIDE_CC:-cc} ${IRIDE_CPPFLAGS:-} ${IRIDE_CFLAGS:-} "$@" \
    "$IRIDE_CORE" ${IRIDE_LDFLAGS:-} $libs ${IRIDE_LDLIBS:-}
