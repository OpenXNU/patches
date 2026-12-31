VERSION ?= 27.3.1
CACHE = build/macos-$(VERSION)/dyld_shared_cache_arm64e

.PHONY: all kernel xpatch macos library clean

all: kernel

kernel:
	tools/build-kernel.sh

xpatch:
	tools/install-xpatch.sh

macos:
	tools/download-macos.sh $(VERSION)

$(CACHE):
	@echo "error: $@ is missing, unpack it from the macOS $(VERSION) installer" >&2; exit 1

library: $(CACHE)
	@test -n "$(NAME)" || { echo "usage: make library NAME=/usr/lib/libz.1.dylib" >&2; exit 1; }
	mkdir -p "build/libraries$(dir $(NAME))"
	xpatch --cache $(CACHE) build --cpu any --call-undeclared "$(NAME)" macos-patches "build/libraries$(NAME)"

clean:
	rm -rf build
