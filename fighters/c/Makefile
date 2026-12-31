# make dev and make release build into build/dev and build/release.
# Needs the development packages of cJSON, GMP, OpenSSL and uthash.
BREW = $(wildcard /opt/homebrew)
CFLAGS = -std=gnu11 -Wall -Wextra $(BREW:%=-I%/include)
LDLIBS = $(BREW:%=-L%/lib) -lcjson -lcrypto -lgmp -lm
SOURCES = main.c $(wildcard jobs/*.c)

dev release: %: build/%/arena
build/dev/%: CFLAGS += -O0 -g
build/release/%: CFLAGS += -O2

define build
build/$(1)/arena: $$(SOURCES:%.c=build/$(1)/%.o)
	$$(CC) $$^ $$(LDLIBS) -o $$@
build/$(1)/%.o: %.c jobs/kit.h
	@mkdir -p $$(@D)
	$$(CC) $$(CFLAGS) -c $$< -o $$@
endef
$(eval $(call build,dev))
$(eval $(call build,release))

.PHONY: dev release
