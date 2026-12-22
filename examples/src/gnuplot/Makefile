# Directory resolution
SRC_DIR      := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
EXAMPLES_DIR := $(abspath $(SRC_DIR)/../..)
REPO_DIR     := $(abspath $(EXAMPLES_DIR)/..)

# Shared assets
GNUPLOT_DIR := $(REPO_DIR)/gnuplot
COLORBREWER := $(GNUPLOT_DIR)/external/colorbrewer

# Output directories
OUTPUT_DIR    := $(EXAMPLES_DIR)/user-outputs/gnuplot
REFERENCE_DIR := $(EXAMPLES_DIR)/reference-outputs/gnuplot

# Configuration
GNUPLOT ?= gnuplot

export GNUPLOT_LIB := $(GNUPLOT_DIR):$(COLORBREWER):$(GNUPLOT_LIB)

.DEFAULT_GOAL := all

.PHONY: all check clean debug update-reference

all: $(OUTPUT_DIR)/palette_comparison.png

check:
	@command -v $(GNUPLOT) >/dev/null
	@test -f "$(COLORBREWER)/diverging/RdBu.plt" || \
		{ echo "ColorBrewer submodule not initialised."; exit 1; }

$(OUTPUT_DIR) $(REFERENCE_DIR):
	mkdir -p "$@"

# Generic compilation rule
$(OUTPUT_DIR)/%.png: $(SRC_DIR)/%.gp | check $(OUTPUT_DIR)
	$(GNUPLOT) -c "$<" "$@"

# Example-specific dependencies
$(OUTPUT_DIR)/palette_comparison.png: $(COLORBREWER)/diverging/RdBu.plt

# Deliberately refresh reference outputs
update-reference: all | $(REFERENCE_DIR)
	cp "$(OUTPUT_DIR)/palette_comparison.png" "$(REFERENCE_DIR)/"

clean:
	rm -f "$(OUTPUT_DIR)/palette_comparison.png"

debug:
	@echo "SRC_DIR       = $(SRC_DIR)"
	@echo "EXAMPLES_DIR  = $(EXAMPLES_DIR)"
	@echo "REPO_DIR      = $(REPO_DIR)"
	@echo "GNUPLOT_DIR   = $(GNUPLOT_DIR)"
	@echo "COLORBREWER   = $(COLORBREWER)"
	@echo "OUTPUT_DIR    = $(OUTPUT_DIR)"
	@echo "REFERENCE_DIR = $(REFERENCE_DIR)"
	@echo "GNUPLOT_LIB   = $(GNUPLOT_LIB)"
