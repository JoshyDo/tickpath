# SPDX-License-Identifier: BSD-2-Clause

comma := ,
O := build

# Sanitizer builds go to their own directory, e.g. build/address+undefined.
# The first report stops the test, so that no failure goes unnoticed.
ifneq ($(SAN),)
O := build/$(subst $(comma),+,$(SAN))
SANFLAGS := -fsanitize=$(SAN) -fno-sanitize-recover=all \
	    -fno-omit-frame-pointer
endif

CFLAGS ?= -O2 -g
WARNINGS := -std=c11 -Wall -Wextra -Wshadow -Wstrict-prototypes \
	    -Wmissing-prototypes -Wundef -Wcast-align -Wvla -Wformat=2
ifeq ($(WERROR),1)
WARNINGS += -Werror
endif
CPPFLAGS += -Itests
CLANG_TIDY ?= clang-tidy

TESTS := $(patsubst tests/unit/%.c,$(O)/tests/%,$(wildcard tests/unit/*.c))

# Record the compiler and flags, so that changing them rebuilds everything.
BUILD_CMD := $(CC) $(WARNINGS) $(CPPFLAGS) $(CFLAGS) $(SANFLAGS) $(LDFLAGS)
$(shell mkdir -p $(O) && echo '$(BUILD_CMD)' | cmp -s - $(O)/.cmd || \
	echo '$(BUILD_CMD)' > $(O)/.cmd)

# Print short "  CC      target" lines unless V=1.
ifneq ($(V),1)
Q := @
msg = @printf '  %-7s %s\n' $(1) $(2);
endif

MAKEFLAGS += --no-builtin-rules
.SUFFIXES:
.DELETE_ON_ERROR:

.PHONY: all check tidy clean help

all: $(TESTS)

check: $(TESTS)
	$(Q)for t in $(TESTS); do \
		printf '  %-7s %s\n' TEST $$t; \
		$$t > $$t.tap || { cat $$t.tap; exit 1; }; \
	done

$(O)/tests/%: tests/unit/%.c $(O)/.cmd
	@mkdir -p $(@D)
	$(call msg,CC,$@)
	$(Q)$(CC) $(WARNINGS) $(CPPFLAGS) $(CFLAGS) $(SANFLAGS) -MMD -MP \
		$(LDFLAGS) -o $@ $<

tidy:
	$(CLANG_TIDY) --quiet $(wildcard tests/unit/*.c) -- \
		-std=c11 $(CPPFLAGS)

clean:
	rm -rf build

help:
	@echo 'Targets:'
	@echo '  all           build everything (default)'
	@echo '  check         build and run all tests'
	@echo '  tidy          run clang-tidy on all sources'
	@echo '  clean         remove build/'
	@echo
	@echo 'Variables:'
	@echo '  CC=           compiler, e.g. gcc or clang'
	@echo '  WERROR=1      treat warnings as errors'
	@echo '  SAN=          sanitizers, e.g. address,undefined or thread'
	@echo '  CLANG_TIDY=   clang-tidy binary, e.g. clang-tidy-18'
	@echo '  V=1           print full commands'

-include $(TESTS:=.d)
