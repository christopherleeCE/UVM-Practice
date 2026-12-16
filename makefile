
.SUFFIXES:
MAKEFLAGS += -r								#prevents cc from running on our .s file
MAKEFILE := $(lastword $(MAKEFILE_LIST))	#keeps track of mf edit, rebuild if so

#use bash, not sh, pipefail stops tee from giving success error codes
SHELL       := /bin/bash
.SHELLFLAGS := -o pipefail -c

#?= means defining a default value
VERILATOR ?= verilator
TOP       ?= top_cpu
SEED      ?= 1 #rng seed
TRACE     ?= 1 #en waves
COVERAGE  ?= 0 #cov disable (for now)
ASM       ?= gold1
ASSEMBLER ?= ./assembler
ASM_OUT   := $(ASM)_i.txt $(ASM)_d.txt $(ASM)_l.txt
GOLD_FILE := $(ASM).vh

#if mem files are out of date, rerun assembler
%_i.txt %_d.txt %_l.txt: %.s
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

#these are cmds, not files
.PHONY: all run lint clean

all: run

$(LOG_DIR) $(BUILD_DIR):
	mkdir -p $@

#log and build dir just need to be there, date modified not checked
$(SIM_EXE): $(SRC_FILES) $(GOLD_FILE) $(MAKEFILE) | $(LOG_DIR) $(BUILD_DIR)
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






