SOURCES := $(wildcard */*.hp42s)
READMES := $(wildcard */README.md)
RAW_FILES := $(SOURCES:%.hp42s=%.hp42s.raw)

.PHONY: all raw help clean

all: raw help

raw: $(RAW_FILES)

%.hp42s.raw: %.hp42s
	txt2raw $<

help: help/dm42help.htm help/dm42fnhelp.htm

help/dm42fnhelp.htm: $(SOURCES) $(READMES) scripts/gen-help.sh
	@mkdir -p help
	@./scripts/gen-help.sh $(SOURCES) > $@
	@echo "Generated $@"

help/dm42help.htm: scripts/dm42help.orig.htm $(SOURCES) $(READMES) scripts/gen-help.sh
	@mkdir -p help
	@./scripts/gen-help.sh --merge scripts/dm42help.orig.htm $(SOURCES) > $@
	@echo "Generated $@"

clean:
	rm -f $(RAW_FILES) help/dm42fnhelp.htm help/dm42help.htm
