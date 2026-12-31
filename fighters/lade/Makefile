LADEC := ladec-native
CC := clang
ifndef RUNTIME_C
RUNTIME_C := $(shell p=$$(command -v $(LADEC)); while [ -L "$$p" ]; do d=$$(cd "$$(dirname "$$p")" && pwd); t=$$(readlink "$$p"); if [ "$${t\#/}" != "$$t" ]; then p="$$t"; else p="$$d/$$t"; fi; done; cd "$$(dirname "$$p")/.." && pwd)/runtime-c
endif
RUNTIME_BUILD := $(CURDIR)/build/rt
LIBLADE := $(RUNTIME_BUILD)/liblade.a
COMMON_CFLAGS := -std=c11 -pthread -DKK_STATIC_LIB=1 -I$(RUNTIME_C)/include -I$(RUNTIME_C)/vendor/kklib/include
DEV_CFLAGS := -O0
RELEASE_CFLAGS := -O3 -DNDEBUG
LDLIBS := -lm

dev:
	@$(MAKE) -s build-stage MODE=dev ENTRY=src/main.lade ENTRY_SYM=lade_m_src_main__fn_main BIN=build/dev/arena OPT="$(DEV_CFLAGS)"

release:
	@$(MAKE) -s build-stage MODE=release ENTRY=src/main.lade ENTRY_SYM=lade_m_src_main__fn_main BIN=build/release/arena OPT="$(RELEASE_CFLAGS)"

test:
	@$(MAKE) -s build-stage MODE=test ENTRY=tests/run_tests.lade ENTRY_SYM=lade_m_tests_run_tests__fn_main BIN=build/test/check OPT="$(DEV_CFLAGS)"
	@./build/test/check

build-stage:
	@mkdir -p build/gen/$(MODE) build/src/$(MODE) build/obj/$(MODE) $(dir $(BIN))
	@rm -rf build/gen/$(MODE)/*
	@$(LADEC) --target c --out-dir build/gen/$(MODE) $(ENTRY) >/dev/null
	@printf '#include "lade_project.h"\nint main(int argc, char** argv) {\n  return lade_run_main(argc, argv, lade_project_init, %s, false, "Uncaught error");\n}\n' "$(ENTRY_SYM)" > build/gen/$(MODE)/entry.c
	@(cd build/gen/$(MODE) && find . -type f) | while IFS= read -r rel; do \
		src="build/gen/$(MODE)/$$rel"; \
		dst="build/src/$(MODE)/$$rel"; \
		if [ ! -f "$$dst" ] || ! cmp -s "$$src" "$$dst"; then \
			mkdir -p "$$(dirname "$$dst")"; \
			cp "$$src" "$$dst"; \
		fi; \
	done
	@(cd build/src/$(MODE) && find . -type f) | while IFS= read -r rel; do \
		if [ ! -f "build/gen/$(MODE)/$$rel" ]; then \
			rm -f "build/src/$(MODE)/$$rel"; \
		fi; \
	done
	@$(MAKE) -s -C $(RUNTIME_C) BUILD=$(RUNTIME_BUILD) $(LIBLADE)
	@$(MAKE) -s link-stage MODE=$(MODE) BIN=$(BIN) OPT="$(OPT)"

ifdef MODE
GEN_SRCS := $(shell find build/src/$(MODE) -name '*.c' 2>/dev/null | sort)
GEN_OBJS := $(patsubst build/src/$(MODE)/%.c,build/obj/$(MODE)/%.o,$(GEN_SRCS))
SHIM_OBJ := build/obj/$(MODE)/io_shim.o
ALL_OBJS := $(GEN_OBJS) $(SHIM_OBJ)
-include $(ALL_OBJS:.o=.d)

link-stage: $(BIN)

$(BIN): $(ALL_OBJS) $(LIBLADE)
	@$(CC) -std=c11 -pthread $(OPT) $(ALL_OBJS) $(LIBLADE) $(LDLIBS) -o $@

build/obj/$(MODE)/%.o: build/src/$(MODE)/%.c
	@mkdir -p $(@D)
	@$(CC) $(COMMON_CFLAGS) $(OPT) -iquote build/src/$(MODE) -MMD -MP -c $< -o $@

build/obj/$(MODE)/io_shim.o: src/io_shim.c
	@mkdir -p $(@D)
	@$(CC) $(COMMON_CFLAGS) $(OPT) -MMD -MP -c $< -o $@
endif

clean:
	@rm -rf build

.PHONY: dev release test build-stage link-stage clean
