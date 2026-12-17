#!/usr/bin/env bash
set -e #exit on fail

grep --color=always -i -n err ./logs/* || true
grep --color=always -i -n warn ./logs/* || true
grep --color=always -i -n fatal ./logs/* || true
