#!/bin/sh
# How much slower is the GPU tree kernel on one detailed morphology?
#
#     sh cluster_bringup/campaign/single_morphology_check.sh <release checkout> [reps]
#
# The tree kernel (hines_tree_eliminate) runs one thread per tree, so a model
# of a single cell uses one thread of the device. The first version of the
# paper quoted the GPU as about 20 times slower than the CPU there, from a
# measurement whose data file was never committed; the second-round review
# (reviewer 3, item 8) asks for the measurement or a record of it. This is it.
#
# It runs hh_multicompartment_createmap.g with N = 1 cell of NCOMP = 2000 and
# 8000 compartments for K = 2000 steps, on the CPU binary (chanmode 4) and on
# the CUDA binary in fp32 with the whole run batched, as the campaign's tree
# arms do (tree_rep in lib.sh), interleaved and bound to the GPU's NUMA node.
# It records the wall time, the step time the script reports and the two
# voltages it prints. A GPU run counts only if the binary reports the CUDA
# tree loop, and no run starts while another process holds memory on the card.
#
# ARMS (default "cpu cuda32"), NCOMPS (default "2000 8000") and K choose the
# runs; ARMS=cpu works on a machine without a GPU.
#
# Writes logs/campaign_prep/single_morphology_check_<node>_<time>/data.csv and
# the run logs next to it. About 3 minutes on inf03.
set -u
[ $# -ge 1 ] || { echo "usage: $0 <release checkout> [reps]" >&2; exit 2; }
REL=$(cd "$1" && pwd)
REPS=${2:-5}
GENESIS_ROOT=${GENESIS_ROOT:-$(cd "$(dirname "$0")/../.." && pwd)}
. "$GENESIS_ROOT/cluster_bringup/campaign/lib.sh"
ARMS=${ARMS:-cpu cuda32}
NCOMPS=${NCOMPS:-2000 8000}
K=${K:-2000}
MODEL=genesis/Scripts/benchmark/hh_multicompartment_createmap.g
OUT=${SINGLE_OUT:-$GENESIS_ROOT/cluster_bringup/logs/campaign_prep/single_morphology_check_${NODE}_$(date +%Y%m%d_%H%M%S)}

for a in $ARMS; do
    case "$a" in
        cpu)    [ -x "$REL/genesis/src/nxgenesis_nocl" ] || { echo "REFUSED: no CPU binary in $REL" >&2; exit 2; } ;;
        cuda32) [ -x "$REL/genesis/src/nxgenesis" ] || { echo "REFUSED: no CUDA binary in $REL" >&2; exit 2; }
                has_gpu || { echo "REFUSED: no GPU on $NODE (ARMS=cpu runs without one)" >&2; exit 2; }
                cuda_env ;;
        *) echo "REFUSED: unknown arm $a (cpu, cuda32)" >&2; exit 2 ;;
    esac
done

# The card must be idle: another job on it would be timed as ours.
gpu_idle() {
    has_gpu || return 0
    _used=$($NVSMI --query-gpu=memory.used --format=csv,noheader,nounits | head -1 | tr -d ' ')
    [ "${_used:-0}" -le "$CAMPAIGN_MEM_MIB" ]
}

NUMA_NODE=$(numa_node)
BIND=""
[ -n "$NUMA_NODE" ] && BIND="numactl --cpunodebind=$NUMA_NODE --membind=$NUMA_NODE"
mkdir -p "$OUT"
sha() { [ -f "$1" ] && sha256sum "$1" | cut -d' ' -f1; }
{
echo "# node $NODE; release $(cd "$REL" && git describe --tags --always 2>/dev/null || echo unknown);" \
     "nxgenesis_nocl sha256 $(sha "$REL/genesis/src/nxgenesis_nocl"); nxgenesis sha256 $(sha "$REL/genesis/src/nxgenesis")"
echo "# gpu $(has_gpu && $NVSMI --query-gpu=name --format=csv,noheader | head -1 || echo none);" \
     "$MODEL N=1, K=$K, chanmode 4, binding: ${BIND:-none}"
echo "arm,ncomp,rep,wall_s,t_per_step_s,vm_soma,vm_far"
} > "$OUT/data.csv"

cd "$REL" || exit 2
st=0
for r in $(seq 1 "$REPS"); do
    for nc in $NCOMPS; do
        for a in $ARMS; do
            log=$OUT/${a}_c${nc}_r$r.log
            if [ "$a" = cuda32 ] && ! gpu_idle; then
                echo "REFUSED: the GPU is in use (more than $CAMPAIGN_MEM_MIB MiB held); nothing was run" >&2
                exit 3
            fi
            t0=$(date +%s%N)
            case "$a" in
                cpu)    $BIND env GENESIS_BENCH_CHANMODE=4 GENESIS_BENCH_NCOMP="$nc" \
                            timeout 3600 ./genesis/src/nxgenesis_nocl -nosimrc -notty -batch "$MODEL" 1 "$K" \
                            > "$log" 2>&1 < /dev/null ;;
                cuda32) $BIND env GENESIS_BENCH_CHANMODE=4 GENESIS_BENCH_NCOMP="$nc" \
                            GENESIS_CUDA_MULTILOOP=$((K + 10)) GENESIS_GPU_PRECISION=fp32 \
                            timeout 3600 ./genesis/src/nxgenesis -nosimrc -notty -batch "$MODEL" 1 "$K" \
                            > "$log" 2>&1 < /dev/null ;;
            esac
            t1=$(date +%s%N)
            v() { sed -n "s/^$1[[:space:]]*//p" "$log" | head -1 | tr -d ' '; }
            # a run counts only if it finished on the model asked for, and a GPU
            # run only if the CUDA tree loop was the path taken
            ok=1
            grep -q "^=== done: N= *1 .*NCOMP= *$nc .*steps= *$K" "$log" || ok=0
            [ -n "$(v RESULT_T_PER_STEP=)" ] || ok=0
            if [ "$a" = cuda32 ]; then
                grep -Eq '^CUDA: ready \(.* fp32 kernels\)' "$log" || ok=0
                grep -Eq '^CUDA: graph dispatch: tree loop on, per-step off' "$log" || ok=0
            fi
            if [ "$ok" = 1 ]; then
                echo "$a,$nc,$r,$(awk "BEGIN{printf \"%.3f\", ($t1 - $t0) / 1e9}"),$(v RESULT_T_PER_STEP=),$(v RESULT_VM_SOMA=),$(v RESULT_VM_FAR=)" \
                    | tee -a "$OUT/data.csv"
            else
                echo "REJECTED: $a NCOMP=$nc rep $r did not run as asked, see $log" >&2
                st=1
            fi
        done
    done
done
echo "written: $OUT"
exit $st
