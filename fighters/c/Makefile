# make check runs the static analyzer, make dev and make release build into build/dev and build/release, and make test
# runs the unit tests. Like in many C projects the everyday build has the address and undefined behaviour sanitizers in,
# so the tests and the dev program share their object files. The release build has neither them nor the assertions.
# Needs the development packages of cJSON, GMP, OpenSSL and uthash.
BREW = $(wildcard /opt/homebrew)
CFLAGS = -std=gnu11 -D_GNU_SOURCE -Wall -Wextra $(BREW:%=-isystem %/include)
DEV = -O0 -g -fsanitize=address,undefined -fno-sanitize-recover=all
RELEASE = -O2 -DNDEBUG
LDLIBS = $(BREW:%=-L%/lib) -lcjson -lcrypto -lgmp -lm
SOURCES = main.c $(wildcard jobs/*.c)
TESTS = $(wildcard tests/*.c)

dev release: %: build/%/arena

define build
build/$(1)/arena: $$(SOURCES:%.c=build/$(1)/%.o)
	$$(CC) $(2) $$^ $$(LDLIBS) -o $$@
build/$(1)/%.o: %.c jobs/kit.h
	@mkdir -p $$(@D)
	$$(CC) $$(CFLAGS) $(2) -c $$< -o $$@
endef
$(eval $(call build,dev,$(DEV)))
$(eval $(call build,release,$(RELEASE)))

test: build/dev/check
	build/dev/check
build/dev/check: $(patsubst %.c,build/dev/%.o,$(wildcard jobs/*.c) $(TESTS))
	$(CC) $(DEV) $^ $(LDLIBS) -o $@

# A stamp for every file that passed, so only what changed is analyzed again.
ANALYZE.gcc = gcc $(CFLAGS) -Werror -fanalyzer -fdiagnostics-text-art-charset=none -S $< -o /dev/null
ANALYZE.clang = clang-tidy --quiet $< -- $(CFLAGS)
check: $(patsubst %.c,build/check/%.ok,$(SOURCES) $(TESTS))
build/check/%.ok: %.c jobs/kit.h .clang-tidy
	@mkdir -p $(@D)
	$(or $(ANALYZE.$(CC)),$(error make check needs CC=gcc or CC=clang))
	@touch $@

.PHONY: dev release test check
