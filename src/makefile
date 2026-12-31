
.SUFFIXES:
MAKEFLAGS += -r								#prevents cc from running on our .s file
MAKEFILE := $(lastword $(MAKEFILE_LIST))	#keeps track of mf edit, rebuild if so
.DEFAULT_GOAL := all

#use bash, not sh, pipefail stops tee from giving success error codes
SHELL		:= /bin/bash
.SHELLFLAGS	:= -o pipefail -c

VERILATOR	:= verilator
UVM_HOME	:= $(HOME)/src/uvm-verilator
UVM			?= 0
UVM_TEST	?= rf_test
SEED 		?= $(shell date +%s)
MODE		?= fast-compile
COVERAGE	?= 0
VERBOSITY	?= UVM_MEDIUM
ASM			?= gold1
ASSEMBLER	?= $(ASM_DIR)/assembler

ASM_DIR			:= ./programs
LOG_DIR			:= ./logs
RTL_DIR			:= ./rtl
SVA_BUILD_DIR	:= ./build_sva
UVM_BUILD_DIR	:= ./build_uvm

ifeq ($(UVM),0)
	TOP ?= sva_tb
	BUILD_DIR := $(SVA_BUILD_DIR)
	TB_FILES := $(wildcard ./sva_tb/*.sv)
else
	TOP ?= uvm_tb
	BUILD_DIR := $(UVM_BUILD_DIR)
	TB_FILES := $(UVM_HOME)/src/uvm_pkg.sv \
				$(wildcard ./uvm_tb/*.sv)
endif

HDR_FILES	:= $(wildcard ./rtl/*.svh ./uvm_tb/*.svh ./sva_tb/*.svh)
BUILD_DIR 	:= $(BUILD_DIR)_$(MODE)
RTL_FILES	:= $(wildcard $(RTL_DIR)/*.sv)
SRC_FILES	:= $(RTL_FILES) $(TB_FILES)
GOLD_FILE	:= $(ASM_DIR)/$(ASM).vh
COV_FILE ?= $(LOG_DIR)/coverage.dat

ASM_OUT		:= $(ASM_DIR)/*_i.txt $(ASM_DIR)/*_d.txt $(ASM_DIR)/*_l.txt
SIM_EXE		:= $(BUILD_DIR)/sim

#if mem files are out of date, rerun assembler
$(ASM_DIR)/%_i.txt $(ASM_DIR)/%_d.txt $(ASM_DIR)/%_l.txt &: $(ASM_DIR)/%.s
	rm -f $(ASM_DIR)/*_i.txt $(ASM_DIR)/*_d.txt $(ASM_DIR)/*_l.txt
	$(ASSEMBLER) $<

#both lint and build
COMMON_FLAGS := -I./rtl --timing --assert -sv --top-module $(TOP) \
                '+define+GOLD_FILE="$(GOLD_FILE)"' -Wno-WIDTHEXPAND -Wno-WIDTHTRUNC

ifeq ($(UVM), 1)
	COMMON_FLAGS += +incdir+$(UVM_HOME)/src
	COMMON_FLAGS += -Wno-fatal
	UVM_DPI_FLAGS := $(UVM_HOME)/src/dpi/uvm_dpi.cc -CFLAGS -DUVM_DPI_NO_PLI
endif

#just build
VFLAGS := $(COMMON_FLAGS) $(UVM_DPI_FLAGS) --vpi --binary -j 0 -Mdir $(BUILD_DIR) -o sim
VFLAGS += -MAKEFLAGS OBJCACHE=ccache --timescale 1ns/1ps

ifeq ($(MODE),fast-sim)
  VFLAGS += -O3 --x-assign fast --x-initial fast -MAKEFLAGS OPT_FAST=-O3
else
  VFLAGS += -MAKEFLAGS OPT_FAST=-O0 --trace-vcd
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
$(SIM_EXE): $(SRC_FILES) $(HDR_FILES) $(GOLD_FILE) $(MAKEFILE) $(FLAGS_FILE) | $(LOG_DIR) $(BUILD_DIR)
	$(VERILATOR) $(VFLAGS) $(SRC_FILES) 2>&1 | tee $(LOG_DIR)/build.log

#check sim.exe rule, and mem init rules, if out of date rerun sim.exe
run: $(SIM_EXE) $(ASM_DIR)/$(ASM)_i.txt $(ASM_DIR)/$(ASM)_d.txt $(ASM_DIR)/$(ASM)_l.txt | $(LOG_DIR)
	./$(SIM_EXE) +FILE=$(ASM) +verilator+seed+$(SEED) +verilator+coverage+file+$(COV_FILE) +UVM_TESTNAME=$(UVM_TEST) +UVM_VERBOSITY=$(VERBOSITY) 2>&1 | tee $(LOG_DIR)/sim.log

#only runs when called explicitly, runs lint
lint: | $(LOG_DIR)
	$(VERILATOR) --lint-only $(COMMON_FLAGS) $(SRC_FILES) 2>&1 | tee $(LOG_DIR)/lint.log

#only runs when called explicitly, cleans files including work folder
clean:
	rm -rf $(SVA_BUILD_DIR)* $(UVM_BUILD_DIR)* $(ASM_OUT) *.fst *.vcd coverage.dat

# fast-com long/sim.log:- Verilator: $finish at 2ms; walltime 249.181 s; speed 8.134 us/s
# fast-sim long/sim.log:- Verilator: $finish at 2ms; walltime 231.761 s; speed 8.744 us/s

# fast-com long/bui.log:- Verilator: Walltime 17.378 s (elab=0.834, cvt=5.339, bld=10.526); cpu 9.226 s on 16 threads; allocated 638.723 MB
# fast-sim long/bui.log:- Verilator: Walltime 13.436 s (elab=1.386, cvt=7.888, bld=3.057); cpu 16.474 s on 16 threads; allocated 632.852 MB

# fast-com short/sim.log:- Verilator: $finish at 46us; walltime 2.202 s; speed 21.093 us/s
# fast-sim short/sim.log:- Verilator: $finish at 47us; walltime 2.081 s; speed 22.405 us/s

# fast-com short/bui.log:- Verilator: Walltime 12.434 s (elab=0.910, cvt=5.687, bld=5.066); cpu 10.193 s on 16 threads; allocated 638.746 MB
# fast-sim short/bui.log:- Verilator: Walltime 10.535 s (elab=0.869, cvt=5.868, bld=3.045); cpu 10.927 s on 16 threads; allocated 639.121 MB