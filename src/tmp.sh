set -e

make UVM=1 MODE=fast-sim UVM_TESTNAME=alu_test VERBOSITY=UVM_LOW COVERAGE=1
verilator_coverage --filter-type covergroup --annotate-points --annotate-all --annotate-min 1 --annotate logs/cg logs/coverage.dat
grep -rn 'type=covergroup' logs/cg > ./logs/tmp.log
sed -i '/:+/d' ./logs/tmp.log

./qg.sh