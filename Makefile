VERSION ?= 27.3.1
CACHE = build/macos-$(VERSION)/dyld_shared_cache_arm64e
NATIVE = $(addprefix --native-library ,$(shell cat native-libraries.txt))
XPATCH = xpatch --cache $(CACHE) $(NATIVE)
ONLY ?= /
JOBS ?= 1

.NOTPARALLEL:
.PHONY: all kernel kernel-source kernel-patches xpatch macos \
	library system functions patch check-patches accept-patches clean

all: kernel xpatch macos system

kernel:
	tools/build-kernel.sh

kernel-source:
	tools/kernel-source.sh

kernel-patches:
	tools/export-kernel-patches.sh

xpatch:
	tools/install-xpatch.sh

macos:
	tools/download-macos.sh $(VERSION)

$(CACHE):
	@echo "error: $@ is missing, unpack it from the macOS $(VERSION) installer" >&2; exit 1

library: $(CACHE)
	@test -n "$(NAME)" || { echo "usage: make library NAME=/usr/lib/libz.1.dylib" >&2; exit 1; }
	mkdir -p "build/libraries$(dir $(NAME))"
	$(XPATCH) build --cpu any --call-undeclared --trap-unsupported \
		"$(NAME)" macos-patches "build/libraries$(NAME)"

system: $(CACHE)
	tools/build-system.sh $(CACHE) "$(ONLY)" $(JOBS)

functions: $(CACHE)
	@test -n "$(NAME)" || { echo "usage: make functions NAME=/usr/lib/libz.1.dylib" >&2; exit 1; }
	@$(XPATCH) list "$(NAME)"

patch: $(CACHE)
	@test -n "$(NAME)" -a -n "$(FUNCTION)" || { \
		echo "usage: make patch NAME=/usr/lib/libz.1.dylib FUNCTION=crc32 [PATCH=name]" >&2; exit 1; }
	$(XPATCH) new-patch $(if $(PATCH),--name "$(PATCH)") "$(NAME)" "$(FUNCTION)" macos-patches

check-patches: $(CACHE)
	$(XPATCH) check-patches macos-patches

accept-patches: $(CACHE)
	$(XPATCH) check-patches --accept macos-patches

clean:
	rm -rf build
