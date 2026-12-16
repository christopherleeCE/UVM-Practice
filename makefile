
.SUFFIXES:
MAKEFLAGS += -r								#prevents cc from running on our .s file
MAKEFILE := $(lastword $(MAKEFILE_LIST))	#keeps track of mf edit, rebuild if so
.DEFAULT_GOAL := all

#use bash, not sh, pipefail stops tee from giving success error codes
SHELL       := /bin/bash
.SHELLFLAGS := -o pipefail -c

#?= means defining a default value
VERILATOR ?= verilator
TOP       ?= top_cpu
SEED      ?= 1
TRACE     ?= 1
COVERAGE  ?= 0
ASM       ?= gold1
ASSEMBLER ?= ./assembler
ASM_OUT   := $(ASM)_i.txt $(ASM)_d.txt $(ASM)_l.txt
GOLD_FILE := $(ASM).vh

#if mem files are out of date, rerun assembler
%_i.txt %_d.txt %_l.txt: %.s
	rm -f *_i.txt *_d.txt *_l.txt
	$(ASSEMBLER) $<

#":=" evaluates immediately (once); "=" evaluates every time it's used.
SRC_FILES := $(wildcard ./*.sv)
BUILD_DIR := ./build_sva
LOG_DIR	  := ./logs
SIM_EXE   := $(BUILD_DIR)/sim
		 
#both lint and build
COMMON_FLAGS := --timing --assert -sv --top-module $(TOP) \
                '+define+GOLD_FILE="$(GOLD_FILE)"' -Wno-WIDTHEXPAND

#just build
VFLAGS := $(COMMON_FLAGS) --binary -Mdir $(BUILD_DIR) -o sim

ifeq ($(TRACE),1)
  VFLAGS += --trace-vcd
endif

ifeq ($(COVERAGE),1)
  VFLAGS += --coverage
endif

#used to find out if we need to rebuild with new gold.vh
FLAGS_FILE := $(BUILD_DIR)/.flags
export STAMP_TEXT := $(VFLAGS) $(SRC_FILES)

.PHONY: all run lint clean FORCE
FORCE:

all: run

#ensures that we rebuild if the ASM= changes (or any flags) from one run to another
$(FLAGS_FILE): FORCE | $(BUILD_DIR)
	@printf '%s\n' "$$STAMP_TEXT" | cmp -s - $@ || printf '%s\n' "$$STAMP_TEXT" > $@

$(LOG_DIR) $(BUILD_DIR):
	mkdir -p $@

#log and build dir just need to be there, date modified not checked
$(SIM_EXE): $(SRC_FILES) $(GOLD_FILE) $(MAKEFILE) $(FLAGS_FILE) | $(LOG_DIR) $(BUILD_DIR)
	$(VERILATOR) $(VFLAGS) $(SRC_FILES) 2>&1 | tee $(LOG_DIR)/build.log

#check sim.exe rule, and mem init rules, if out of date rerun sim.exe
run: $(SIM_EXE) $(ASM)_i.txt $(ASM)_d.txt $(ASM)_l.txt | $(LOG_DIR)
	./$(SIM_EXE) +FILE=$(ASM) +verilator+seed+$(SEED) 2>&1 | tee $(LOG_DIR)/sim.log

#only runs when called explicitly, runs lint
lint: | $(LOG_DIR)
	$(VERILATOR) --lint-only $(COMMON_FLAGS) $(SRC_FILES) 2>&1 | tee $(LOG_DIR)/lint.log

#only runs when called explicitly, cleans files including work folder
clean:
	rm -rf $(BUILD_DIR) $(ASM_OUT) *.fst *.vcd coverage.dat






