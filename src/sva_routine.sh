#!/usr/bin/env bash

# ---- Colors ----
RESET='\033[0m'
RED='\033[31m'
GREEN='\033[32m'
BLUE='\033[34m'
MAGENTA='\033[35m'
CYAN='\033[36m'

tests_todo=$(seq 1 12)

tests=() #declares indexed array (nrm array)

for i in $tests_todo; do
    tests+=("gold$i")
done

#declar empty assoaiative array (kinda like map?)
declare -A results
report=""
failed=false

#dumb syntax, just is "for test in tests:" 
for test in "${tests[@]}"; do

    #make handles cleanup, and assembly
    make "ASM=${test}" MODE=fast-sim UVM=0

    build_log="./logs/build.log"
    sim_log="./logs/sim.log"

    compile_warnings=$(grep -oP '(?<=Exiting due to )[0-9]+(?= warning\(s\))' "$build_log" | tail -1) || true
    compile_errors=$(grep -oP '(?<=Exiting due to )[0-9]+(?= error\(s\))' "$build_log" | tail -1) || true

    #|| true supresses non-zero exit status of grep
    sim_warnings=$(grep -c '%Warning:' "$sim_log") || true
    sim_errors=$(grep -c '%Error:' "$sim_log") || true
    sim_fatals=$(grep -c '%Fatal:' "$sim_log") || true

    compile_warnings=${compile_warnings:-0}
    compile_errors=${compile_errors:-0}

    errors=$((compile_errors + sim_errors))
    warnings=$((compile_warnings + sim_warnings))
    fatals=$sim_fatals

    results["$test"]="$errors $warnings $fatal"

    tmp="[E, W, F] = [$errors, $warnings, $fatals]"
    report+="$test: $tmp"$'\n'

    echo -e "${CYAN}$tmp${RESET}"

    if [[ "$test" != "${tests[-1]}" ]]; then
        echo -e "${MAGENTA}$test done: running next test...${RESET}"
    else
        echo -e "${MAGENTA}$test done: End of tests...${RESET}"
    fi

    if (( errors != 0 || warnings != 0 )); then
        failed=true
        echo -e "${RED}Error or Warning found, press enter to continue...${RESET}"
        read -r
    fi
done

echo -e "${MAGENTA}\nSummary Report...${RESET}"
echo -e "${CYAN}================================${RESET}"

if [[ "$failed" == true ]]; then
    echo -e "${RED}$report${RESET}"
else
    echo -e "${GREEN}$report${RESET}"
fi