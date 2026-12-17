
.SUFFIXES:
MAKEFLAGS += -r								#prevents cc from running on our .s file
MAKEFILE := $(lastword $(MAKEFILE_LIST))	#keeps track of mf edit, rebuild if so
.DEFAULT_GOAL := all

#use bash, not sh, pipefail stops tee from giving success error codes
SHELL       := /bin/bash
.SHELLFLAGS := -o pipefail -c

#":=" evaluates immediately (once); "=" evaluates every time it's used.
UVM_HOME  := /home/user/src/uvm
UVM		  ?= 0
SVA_BUILD_DIR := ./build_sva
UVM_BUILD_DIR := ./build_uvm

ifeq ($(UVM),0)
	BUILD_DIR := $(SVA_BUILD_DIR)
else
	BUILD_DIR := $(UVM_BUILD_DIR)
endif

ASM_DIR	  := ./programs
LOG_DIR	  := ./logs
SIM_EXE   := $(BUILD_DIR)/sim
RTL_DIR	  := ./rtl
RTL_FILES := $(wildcard $(RTL_DIR)/*.sv)

ifeq ($(UVM),0)
    TB_FILES := $(wildcard ./sva_tb/*.sv)
else
    TB_FILES := $(UVM_HOME)/src/uvm_pkg.sv \
                ./uvm_tb/uvm_tb_pkg.sv \
                ./uvm_tb/uvm_tb.sv
endif

SRC_FILES := $(RTL_FILES) $(TB_FILES)

#?= means defining a default value
VERILATOR ?= verilator
TOP       ?= sva_tb
SEED      ?= 1
TRACE     ?= 1
COVERAGE  ?= 0
ASM       ?= gold1
ASSEMBLER ?= $(ASM_DIR)/assembler
ASM_OUT   := $(ASM_DIR)/*_i.txt $(ASM_DIR)/*_d.txt $(ASM_DIR)/*_l.txt
GOLD_FILE := $(ASM_DIR)/$(ASM).vh

#if mem files are out of date, rerun assembler
$(ASM_DIR)/%_i.txt $(ASM_DIR)/%_d.txt $(ASM_DIR)/%_l.txt &: $(ASM_DIR)/%.s
	rm -f $(ASM_DIR)/*_i.txt $(ASM_DIR)/*_d.txt $(ASM_DIR)/*_l.txt
	$(ASSEMBLER) $<

#both lint and build
COMMON_FLAGS := -I./rtl --timing --assert -sv --top-module $(TOP) \
                '+define+GOLD_FILE="$(GOLD_FILE)"' -Wno-WIDTHEXPAND

ifeq ($(UVM), 1)
	COMMON_FLAGS += +incdir+$(UVM_HOME)/src
	COMMON_FLAGS += -Wno-fatal
	UVM_DPI_FLAGS := $(UVM_HOME)/src/dpi/uvm_dpi.cc -CFLAGS -DUVM_DPI_NO_PLI
endif

#just build
VFLAGS := $(COMMON_FLAGS) $(UVM_DPI_FLAGS) --vpi --binary -j 0 -Mdir $(BUILD_DIR) -o sim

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
run: $(SIM_EXE) $(ASM_DIR)/$(ASM)_i.txt $(ASM_DIR)/$(ASM)_d.txt $(ASM_DIR)/$(ASM)_l.txt | $(LOG_DIR)
	./$(SIM_EXE) +FILE=$(ASM) +verilator+seed+$(SEED) 2>&1 | tee $(LOG_DIR)/sim.log

#only runs when called explicitly, runs lint
lint: | $(LOG_DIR)
	$(VERILATOR) --lint-only $(COMMON_FLAGS) $(SRC_FILES) 2>&1 | tee $(LOG_DIR)/lint.log

#only runs when called explicitly, cleans files including work folder
clean:
	rm -rf $(SVA_BUILD_DIR) $(UVM_BUILD_DIR) $(ASM_OUT) *.fst *.vcd coverage.dat


