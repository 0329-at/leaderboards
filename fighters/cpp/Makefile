# make dev and make release build into build/dev and build/release, and make test runs the unit tests. The everyday
# build has the checks of the standard library and the address and undefined behaviour sanitizers in, so the tests
# and the dev program share their object files. The release build has none of them.
# Needs the development packages of GMP, GoogleTest, JSON for Modern C++ and OpenSSL.
CXXFLAGS = -std=c++23 -Wall -Wextra
DEV = -g -Werror -D_GLIBCXX_ASSERTIONS -fsanitize=address,undefined -fno-sanitize-recover=all
RELEASE = -O2 -DNDEBUG
LDLIBS = -lcrypto -lgmpxx -lgmp
JOBS = $(patsubst %.cpp,%.o,$(wildcard jobs/*.cpp))
TESTS = $(patsubst %.cpp,%.o,$(wildcard tests/*.cpp))

dev release: %: build/%/arena
test: build/dev/check
	build/dev/check --gtest_brief=1

build/dev/%: CXXFLAGS += $(DEV)
build/release/%: CXXFLAGS += $(RELEASE)

build/dev/arena build/release/arena: build/%/arena: $(addprefix build/%/,main.o $(JOBS))
	$(CXX) $(CXXFLAGS) $^ $(LDLIBS) -o $@
build/dev/check: $(addprefix build/dev/,$(JOBS) $(TESTS))
	$(CXX) $(CXXFLAGS) $^ $(LDLIBS) -lgtest -lgtest_main -o $@

define compile
@mkdir -p $(@D)
$(CXX) $(CXXFLAGS) -c $< -o $@
endef
build/dev/%.o: %.cpp jobs/kit.h
	$(compile)
build/release/%.o: %.cpp jobs/kit.h
	$(compile)

.PHONY: dev release test
