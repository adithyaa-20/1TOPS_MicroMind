#!/bin/bash
# usage: ./runq.sh <simv> <test> <seed> <logfile> [extra plusargs...]
S=$1; T=$2; SEED=$3; LOG=$4; shift 4
./$S +UVM_TESTNAME=$T +ntb_random_seed=$SEED "$@" 2>&1 \
  | grep -avE '^Info: |: ?COVERED|^[A-Z0-9_]+ +: +COVERED' > $LOG
