#!/usr/bin/env bash
set -e #exit on fail

RESET='\033[0m'
MAGENTA='\033[35m'
GREEN='\033[32m'

echo -e "${GREEN}\ngrep err${RESET}"
echo -e "${GREEN}============================${RESET}"
grep --color=always -i -n err ./logs/build.log ./logs/sim.log || true

echo -e "${GREEN}\ngrep warn${RESET}"
echo -e "${GREEN}============================${RESET}"
grep --color=always -i -n warn ./logs/build.log ./logs/sim.log || true

echo -e "${GREEN}\ngrep fatal${RESET}"
echo -e "${GREEN}============================${RESET}"
grep --color=always -i -n fatal ./logs/build.log ./logs/sim.log || true

echo

