.PHONY: all kernel xpatch library clean

all: kernel

kernel:
	scripts/build-kernel.sh

xpatch:
	scripts/install-xpatch.sh

library:
	@test -n "$(INPUT)" || { echo "usage: make library INPUT=path/to/library.dylib" >&2; exit 1; }
	mkdir -p build/libraries
	xpatch build "$(INPUT)" xpatch-patches "build/libraries/$(notdir $(INPUT))"

clean:
	rm -rf build
