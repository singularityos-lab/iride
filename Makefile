BUILD_DIR ?= build
PREFIX ?= /usr/local
FOUNDATION ?= foundationc-selfhost

core_dir := $(BUILD_DIR)/core
core := $(core_dir)/lib/libiride_core.a
project := sinty.iride.abi
reader := sinty.iride
sources := $(wildcard $(reader)/src/*.fn $(project)/src/*.fn) \
	$(reader)/foundation.package $(reader)/foundation.lock \
	$(project)/foundation.package $(project)/foundation.lock

.PHONY: all lib check install-lib

all: lib

lib: $(BUILD_DIR)/libiride.a $(BUILD_DIR)/libiride.so

check:
	$(FOUNDATION) lint $(reader)
	$(FOUNDATION) lint sinty.iride.data
	$(FOUNDATION) lint $(project)

$(core): $(sources) Makefile
	FOUNDATION_C_COMPILER="$(CC)" FOUNDATION_ARCHIVER="$(AR)" 		$(FOUNDATION) build-library $(project) -o $(core_dir) --kind static --pic --backend c

$(BUILD_DIR)/abi.o: $(project)/native/abi.c $(project)/native/libiride.h $(core)
	$(CC) $(CPPFLAGS) $(CFLAGS) -fPIC -I$(core_dir)/include -c $< -o $@

$(BUILD_DIR)/libiride.a: $(core) $(BUILD_DIR)/abi.o
	cp $(core) $@
	$(AR) rcs $@ $(BUILD_DIR)/abi.o

$(BUILD_DIR)/libiride.so: $(BUILD_DIR)/libiride.a $(project)/libiride.map
	$(CC) -shared $(LDFLAGS) -Wl,--version-script=$(project)/libiride.map -o $@ 		-Wl,--whole-archive $< -Wl,--no-whole-archive -lm -pthread

install-lib: lib
	install -D -m 0644 $(project)/native/libiride.h "$(DESTDIR)$(PREFIX)/include/libiride.h"
	install -D -m 0644 $(BUILD_DIR)/libiride.a "$(DESTDIR)$(PREFIX)/lib/libiride.a"
	install -D -m 0755 $(BUILD_DIR)/libiride.so "$(DESTDIR)$(PREFIX)/lib/libiride.so"
	install -D -m 0644 $(project)/libiride.vapi "$(DESTDIR)$(PREFIX)/share/vala/vapi/libiride.vapi"

FOUNDATION_STAGE0 ?= foundationc
WASM_CC ?= clang
WASM_LD ?= wasm-ld
wasm_project := $(BUILD_DIR)/wasm-project
wasm_core_dir := $(BUILD_DIR)/wasm-core
wasm_core := $(wasm_core_dir)/lib/libiride_core.a
wasm_exports := iride_check iride_pick iride_motion iride_prepare iride_frame 	iride_variant iride_look iride_still iride_tint

.PHONY: wasm

wasm: $(BUILD_DIR)/libiride.wasm

$(wasm_core): $(sources) $(project)/foundation.wasm.lock Makefile
	rm -rf $(wasm_project)
	mkdir -p $(wasm_project)
	cp -r $(reader) $(project) $(wasm_project)/
	cp $(project)/foundation.wasm.lock $(wasm_project)/$(project)/foundation.lock
	$(FOUNDATION_STAGE0) build-library $(wasm_project)/$(project) -o $(wasm_core_dir) --kind static 		--target freestanding --triple wasm32-unknown-unknown --cc $(WASM_CC) --backend c

$(BUILD_DIR)/wasm-abi.o: $(project)/native/abi.c $(project)/native/libiride.h $(wasm_core)
	$(WASM_CC) --target=wasm32-unknown-unknown -ffreestanding -O2 		-I$(wasm_core_dir)/include -c $< -o $@

$(BUILD_DIR)/wasm-runtime.o: $(project)/native/wasm.c $(wasm_core)
	$(WASM_CC) --target=wasm32-unknown-unknown -ffreestanding -O2 		-I$(wasm_core_dir)/include -c $< -o $@

$(BUILD_DIR)/libiride.wasm: $(BUILD_DIR)/wasm-abi.o $(BUILD_DIR)/wasm-runtime.o $(wasm_core)
	$(WASM_LD) --no-entry --export-memory -z stack-size=131072 		$(addprefix --export=,$(wasm_exports)) -o $@ $^

PKG_CONFIG ?= pkg-config
PIXBUF_DIR ?= lib/gdk-pixbuf-2.0/2.10.0/loaders
pixbuf_pkgs := gdk-pixbuf-2.0 gio-2.0
pixbuf := $(BUILD_DIR)/libpixbufloader-iride.so

.PHONY: pixbuf install-pixbuf

pixbuf: $(pixbuf)

$(BUILD_DIR)/loader.o: pixbuf/native/loader.c $(core)
	$(CC) $(CPPFLAGS) $(CFLAGS) -fPIC -I$(core_dir)/include \
		$$($(PKG_CONFIG) --cflags $(pixbuf_pkgs)) -c $< -o $@

$(pixbuf): $(BUILD_DIR)/loader.o $(BUILD_DIR)/libiride.a pixbuf/loader.map
	$(CC) -shared $(LDFLAGS) -Wl,--version-script=pixbuf/loader.map -o $@ $< \
		-Wl,--whole-archive $(BUILD_DIR)/libiride.a -Wl,--no-whole-archive \
		$$($(PKG_CONFIG) --libs $(pixbuf_pkgs)) -lm -pthread

install-pixbuf: pixbuf
	install -D -m 0755 $(pixbuf) "$(DESTDIR)$(PREFIX)/$(PIXBUF_DIR)/libpixbufloader-iride.so"
	install -D -m 0644 pixbuf/dev.sinty.iride.xml "$(DESTDIR)$(PREFIX)/share/mime/packages/dev.sinty.iride.xml"

FOUNDATION_BUILD ?= foundation
cli_project := iride
cli_sources := $(wildcard $(cli_project)/src/*.fn $(cli_project)/native/*.c) \
	$(cli_project)/foundation.package $(cli_project)/foundation.lock

.PHONY: cli check-cli install install-cli

all: cli

cli: $(BUILD_DIR)/iride

check-cli:
	$(FOUNDATION_BUILD) check "$(abspath $(cli_project))" --compiler "$(FOUNDATION_STAGE0)"
	$(FOUNDATION) lint "$(abspath $(cli_project))"

$(BUILD_DIR)/iride: $(cli_sources) $(wildcard $(reader)/src/*.fn) $(cli_project)/foundation-cc.sh
	$(FOUNDATION_BUILD) check "$(abspath $(cli_project))" --compiler "$(FOUNDATION_STAGE0)"
	IRIDE_CC="$(CC)" IRIDE_CPPFLAGS="$(CPPFLAGS)" IRIDE_CFLAGS="$(CFLAGS)" \
		IRIDE_LDFLAGS="$(LDFLAGS)" IRIDE_LDLIBS="$(LDLIBS)" IRIDE_PKG_CONFIG="$(PKG_CONFIG)" \
		FOUNDATION_C_COMPILER="$(abspath $(cli_project)/foundation-cc.sh)" \
		$(FOUNDATION) build "$(abspath $(cli_project))" -o "$@" --backend c

install: install-lib install-cli

install-cli: cli
	install -D -m 0755 $(BUILD_DIR)/iride "$(DESTDIR)$(PREFIX)/bin/iride"
