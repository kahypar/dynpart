set -euo pipefail

echo "Working directory: $(pwd)"

MAX_JOBS=1  # Default: sequential execution
MINIMAL_BENCHMARKS=false  # Default: run all benchmarks

# Parse command-line arguments
while [[ $# -gt 0 ]]; do
    case "$1" in
        -j|--jobs)
            MAX_JOBS="$2"
            shift 2
            ;;
        -m|--minimal)
            echo "Running minimal benchmarks..."
            MINIMAL_BENCHMARKS=true
            shift
            ;;
        -h|--help)
            echo "Usage: $0 [-j|--jobs N] [-m|--minimal] [-h|--help]"
            echo "Options:"
            echo "  -m, --minimal  Run a minimal set of benchmarks: reducing seeds, strategies and parameter-ranges (default: false)"
            echo "  -j, --jobs N   Maximum parallel jobs (default: 1)"
            echo "  -h, --help     Show this help message"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

run_parallel() {
    "$@" &

    while (( $(jobs -rp | wc -l) >= MAX_JOBS )); do
        wait -n
    done
}


DATA_DIR="${PWD}/../data"

if [ ! -d "$DATA_DIR" ]; then
    echo "Data directory ${DATA_DIR} does not exist. Please run ./download_changelists.sh first."
    exit 1
fi

mkdir -p ../build || exit
cd ../build || exit

cmake .. --preset=minimal
make dynpart -j4

cd ../scripts || exit

RESULTS_DIR="benchmark_results/data/raw_data"

mkdir -p "../$RESULTS_DIR" || exit 

SEEDS=(0 42 31415 271828 1618033)
if [[ "$MINIMAL_BENCHMARKS" == true ]]; then
    SEEDS=(0)
fi
KS=(4 10 32)

# ===============
# Main Benchmark
# ===============

GRAPH_DIRS_AND_CHANGELISTS_ENDINGS=(
  "random_mixed_changelists reduced_25.random_mixed_changes_20"
  "random_walk_changelists reduced_25_bfs.random_walk_changes_20"
  "rta_changelists reduced_25.rta_changes_20"
)

for graph_and_changelist in "${GRAPH_DIRS_AND_CHANGELISTS_ENDINGS[@]}"; do
  read -r GRAPH_DIR CHANGELIST_ENDING <<< "$graph_and_changelist"
  echo "Running benchmarks for graph directory: $GRAPH_DIR with changelist ending: $CHANGELIST_ENDING"
  mkdir -p "../$RESULTS_DIR/$GRAPH_DIR"
  for k in "${KS[@]}"; do
    for seed in "${SEEDS[@]}"; do
        if [[ "$MINIMAL_BENCHMARKS" == true ]]; then
            echo "Running benchmark for graph directory: $GRAPH_DIR and with changelist ending: $CHANGELIST_ENDING with k=$k and seed=$seed (minimal benchmarks)"
            for graph in $(ls $DATA_DIR/$GRAPH_DIR); do
              echo "Running Vcycle 5% Strategy for graph $graph and changelist $CHANGELIST_ENDING with k=$k and seed=$seed"
              run_parallel ./../build/application/dynpart -h $DATA_DIR/$GRAPH_DIR/$graph/$graph.hgr --d-changes-file $DATA_DIR/$GRAPH_DIR/$graph/${graph%.hgr}.$CHANGELIST_ENDING --preset-type=mutable -o km1 -k $k -e 0.03 -v 0 --p-enable-community-detection=0 --d-setup-moves-count 1 --d-strategy "localFM_rebalance_vcycle" --d-sb-threshold 5 --d-fm-buffer 100 --seed $seed --d-result-folder "../$RESULTS_DIR/$GRAPH_DIR/" --d-vcycle-step-size-pct 0.05 --d-server 1
              echo "Running Vcycle 10% Strategy for graph $graph and changelist $CHANGELIST_ENDING with k=$k and seed=$seed"
              run_parallel ./../build/application/dynpart -h $DATA_DIR/$GRAPH_DIR/$graph/$graph.hgr --d-changes-file $DATA_DIR/$GRAPH_DIR/$graph/${graph%.hgr}.$CHANGELIST_ENDING --preset-type=mutable -o km1 -k $k -e 0.03 -v 0 --p-enable-community-detection=0 --d-setup-moves-count 1 --d-strategy "localFM_rebalance_vcycle" --d-sb-threshold 5 --d-fm-buffer 100 --seed $seed --d-result-folder "../$RESULTS_DIR/$GRAPH_DIR/" --d-vcycle-step-size-pct 0.1 --d-server 1
              echo "Running Local FM Strategy for graph $graph and changelist $CHANGELIST_ENDING with k=$k and seed=$seed"
              run_parallel ./../build/application/dynpart -h $DATA_DIR/$GRAPH_DIR/$graph/$graph.hgr --d-changes-file $DATA_DIR/$GRAPH_DIR/$graph/${graph%.hgr}.$CHANGELIST_ENDING --preset-type=mutable -o km1 -k $k -e 0.03 -v 0 --p-enable-community-detection=0 --d-setup-moves-count 1 --d-strategy "localFM_rebalance_vcycle" --d-sb-threshold 5 --d-fm-buffer 100 --seed $seed --d-result-folder "../$RESULTS_DIR/$GRAPH_DIR/" --d-stop-vcycle 0 --d-server 1
            done
        else
            echo "Running benchmark for graph directory: $GRAPH_DIR with k=$k and seed=$seed"
            for graph in $(ls $DATA_DIR/$GRAPH_DIR); do
              echo "Running Greedy Strategy for graph $graph with k=$k and seed=$seed"
              run_parallel ./../build/application/dynpart -h $DATA_DIR/$GRAPH_DIR/$graph/$graph.hgr --d-changes-file $DATA_DIR/$GRAPH_DIR/$graph/${graph%.hgr}.$CHANGELIST_ENDING --preset-type=mutable -o km1 -k $k -e 0.03 -v 0 --p-enable-community-detection=0 --d-setup-moves-count 1 --d-strategy "greedy" --seed $seed --d-result-folder "../$RESULTS_DIR/$GRAPH_DIR/" --d-server 1
              echo "Incremental Refiner Strategy for graph $graph with k=$k and seed=$seed"
              run_parallel ./../build/application/dynpart -h $DATA_DIR/$GRAPH_DIR/$graph/$graph.hgr --d-changes-file $DATA_DIR/$GRAPH_DIR/$graph/${graph%.hgr}.$CHANGELIST_ENDING --preset-type=mutable -o km1 -k $k -e 0.03 -v 0 --p-enable-community-detection=0 --d-setup-moves-count 1 --d-strategy "localFM_rebalance_vcycle" --d-sb-threshold 5 --d-fm-buffer -1 --seed $seed --d-result-folder "../$RESULTS_DIR/$GRAPH_DIR/" --d-stop-vcycle 0 --d-server 1
              echo "Running Vcycle 5% Strategy for graph $graph with k=$k and seed=$seed"
              run_parallel ./../build/application/dynpart -h $DATA_DIR/$GRAPH_DIR/$graph/$graph.hgr --d-changes-file $DATA_DIR/$GRAPH_DIR/$graph/${graph%.hgr}.$CHANGELIST_ENDING --preset-type=mutable -o km1 -k $k -e 0.03 -v 0 --p-enable-community-detection=0 --d-setup-moves-count 1 --d-strategy "localFM_rebalance_vcycle" --d-sb-threshold 5 --d-fm-buffer 100 --seed $seed --d-result-folder "../$RESULTS_DIR/$GRAPH_DIR/" --d-vcycle-step-size-pct 0.05 --d-server 1
              echo "Running Vcycle 10% Strategy for graph $graph with k=$k and seed=$seed"
              run_parallel ./../build/application/dynpart -h $DATA_DIR/$GRAPH_DIR/$graph/$graph.hgr --d-changes-file $DATA_DIR/$GRAPH_DIR/$graph/${graph%.hgr}.$CHANGELIST_ENDING --preset-type=mutable -o km1 -k $k -e 0.03 -v 0 --p-enable-community-detection=0 --d-setup-moves-count 1 --d-strategy "localFM_rebalance_vcycle" --d-sb-threshold 5 --d-fm-buffer 100 --seed $seed --d-result-folder "../$RESULTS_DIR/$GRAPH_DIR/" --d-vcycle-step-size-pct 0.1 --d-server 1
              echo "Running Local FM Strategy for graph $graph with k=$k and seed=$seed"
              run_parallel ./../build/application/dynpart -h $DATA_DIR/$GRAPH_DIR/$graph/$graph.hgr --d-changes-file $DATA_DIR/$GRAPH_DIR/$graph/${graph%.hgr}.$CHANGELIST_ENDING --preset-type=mutable -o km1 -k $k -e 0.03 -v 0 --p-enable-community-detection=0 --d-setup-moves-count 1 --d-strategy "localFM_rebalance_vcycle" --d-sb-threshold 5 --d-fm-buffer 100 --seed $seed --d-result-folder "../$RESULTS_DIR/$GRAPH_DIR/" --d-stop-vcycle 0 --d-server 1
              echo "Running Greedy Vcycle 5% Strategy for graph $graph with k=$k and seed=$seed"
              run_parallel ./../build/application/dynpart -h $DATA_DIR/$GRAPH_DIR/$graph/$graph.hgr --d-changes-file $DATA_DIR/$GRAPH_DIR/$graph/${graph%.hgr}.$CHANGELIST_ENDING --preset-type=mutable -o km1 -k $k -e 0.03 -v 0 --p-enable-community-detection=0 --d-setup-moves-count 1 --d-strategy "greedy_vcycle" --seed $seed --d-result-folder "../$RESULTS_DIR/$GRAPH_DIR/" --d-vcycle-step-size-pct 0.05 --d-server 1
              echo "Running Greedy Vcycle 10% Strategy for graph $graph with k=$k and seed=$seed"
              run_parallel ./../build/application/dynpart -h $DATA_DIR/$GRAPH_DIR/$graph/$graph.hgr --d-changes-file $DATA_DIR/$GRAPH_DIR/$graph/${graph%.hgr}.$CHANGELIST_ENDING --preset-type=mutable -o km1 -k $k -e 0.03 -v 0 --p-enable-community-detection=0 --d-setup-moves-count 1 --d-strategy "greedy_vcycle" --seed $seed --d-result-folder "../$RESULTS_DIR/$GRAPH_DIR/" --d-vcycle-step-size-pct 0.1 --d-server 1
              echo "Running Static Repartition for graph $graph with k=$k and seed=$seed"
              run_parallel ./../build/application/dynpart -h $DATA_DIR/$GRAPH_DIR/$graph/$graph.hgr --d-changes-file $DATA_DIR/$GRAPH_DIR/$graph/${graph%.hgr}.$CHANGELIST_ENDING --preset-type=mutable -o km1 -k $k -e 0.03 -v 0 --p-enable-community-detection=0 --d-setup-moves-count 1 --d-strategy "repartition" --seed $seed --d-result-folder "../$RESULTS_DIR/$GRAPH_DIR/"
            done
        fi
    done
  done
done

# ======================
# Small Blocks Benchmark
# ======================

GRAPH_DIR="random_mixed_changelists"
CHANGELIST_ENDING="reduced_25.random_mixed_changes_20"
SMALL_BLOCKS_RESULTS_DIR="${RESULTS_DIR}/random_mixed_changelists_small_blocks"

mkdir -p "../$SMALL_BLOCKS_RESULTS_DIR" || exit

# Small block sizes
TAUS_SUFFIXES=(0 1 2 5 10 20 100 2147483647)
if [[ "$MINIMAL_BENCHMARKS" == true ]]; then
    TAUS_SUFFIXES=(2 5 100 2147483647)
fi

for k in "${KS[@]}"; do
  for seed in "${SEEDS[@]}"; do
    for graph in $(ls $DATA_DIR/$GRAPH_DIR); do
        for tau in "${TAUS_SUFFIXES[@]}"; do
          echo "Running benchmark for graph $graph with k=$k and seed=$seed and small block size=$tau"
          run_parallel ./../build/application/dynpart -h $DATA_DIR/$GRAPH_DIR/$graph/$graph.hgr --d-changes-file $DATA_DIR/$GRAPH_DIR/$graph/${graph%.hgr}.$CHANGELIST_ENDING --preset-type=mutable -o km1 -k $k -e 0.03 -v 0 --p-enable-community-detection=0 --d-setup-moves-count 1 --d-strategy "localFM_rebalance_vcycle" --d-sb-threshold $tau --d-fm-buffer 100 --d-vcycle-step-size-pct 0.1 --seed $seed --d-result-folder "../$SMALL_BLOCKS_RESULTS_DIR/" --d-stop-vcycle 0 --d-output-file-suffix "sb_$tau"
      done
    done
  done
done

# ===================
# FM Buffer Benchmark
# ===================

GRAPH_DIR="random_mixed_changelists"
CHANGELIST_ENDING="reduced_25.random_mixed_changes_20"
FM_BUFFER_RESULTS_DIR="${RESULTS_DIR}/random_mixed_changelists_fm_buffer"

mkdir -p "../$FM_BUFFER_RESULTS_DIR" || exit

# fm buffer sizes
TS=(0 5 10 100 1000 10000)
if [[ "$MINIMAL_BENCHMARKS" == true ]]; then
    TS=(0 100 1000)
fi

for k in "${KS[@]}"; do
  for seed in "${SEEDS[@]}"; do
    for graph in $(ls $DATA_DIR/$GRAPH_DIR); do
      for t in "${TS[@]}"; do
        echo "Running benchmark for graph $graph with k=$k and seed=$seed and fm buffer size=$t"
        run_parallel ./../build/application/dynpart -h $DATA_DIR/$GRAPH_DIR/$graph/$graph.hgr --d-changes-file $DATA_DIR/$GRAPH_DIR/$graph/${graph%.hgr}.$CHANGELIST_ENDING --preset-type=mutable -o km1 -k $k -e 0.03 -v 0 --p-enable-community-detection=0 --d-setup-moves-count 1 --d-strategy "localFM_rebalance_vcycle" --d-sb-threshold 5 --d-fm-buffer $t --d-vcycle-step-size-pct 0.1 --seed $seed --d-result-folder "../$FM_BUFFER_RESULTS_DIR/" --d-stop-vcycle 0
      done
    done
  done
done


# =========================
# Vcycle Stepsize Benchmark
# =========================

GRAPH_DIR="random_mixed_changelists"
CHANGELIST_ENDING="reduced_25.random_mixed_changes_20"
VSTEP_RESULTS_DIR="${RESULTS_DIR}/random_mixed_changelists_vcycle_stepsize"

mkdir -p "../$VSTEP_RESULTS_DIR" || exit

# Vcycle step sizes
VSTEPS=(0.01 0.05 0.1 0.2)
if [[ "$MINIMAL_BENCHMARKS" == true ]]; then
    VSTEPS=(0.1 0.2)
fi

for k in "${KS[@]}"; do
  for seed in "${SEEDS[@]}"; do
    for graph in $(ls $DATA_DIR/$GRAPH_DIR); do
      for vstep in "${VSTEPS[@]}"; do
        echo "Running benchmark for graph $graph with k=$k and seed=$seed and vcycle step size=$vstep"
        run_parallel ./../build/application/dynpart -h $DATA_DIR/$GRAPH_DIR/$graph/$graph.hgr --d-changes-file $DATA_DIR/$GRAPH_DIR/$graph/${graph%.hgr}.$CHANGELIST_ENDING --preset-type=mutable -o km1 -k $k -e 0.03 -v 0 --p-enable-community-detection=0 --d-setup-moves-count 1 --d-strategy "localFM_rebalance_vcycle" --d-sb-threshold 5 --d-fm-buffer 100 --d-vcycle-step-size-pct $vstep --seed $seed --d-result-folder "../$VSTEP_RESULTS_DIR/"
      done
      if [[ "$MINIMAL_BENCHMARKS" == false ]]; then
        echo "Running static repartition for graph $graph with k=$k and seed=$seed"
        run_parallel ./../build/application/dynpart -h $DATA_DIR/$GRAPH_DIR/$graph/$graph.hgr --d-changes-file $DATA_DIR/$GRAPH_DIR/$graph/${graph%.hgr}.$CHANGELIST_ENDING --preset-type=mutable -o km1 -k $k -e 0.03 -v 0 --p-enable-community-detection=0 --d-setup-moves-count 1 --d-strategy "repartition" --seed $seed --d-result-folder "../$VSTEP_RESULTS_DIR/"
      fi
    done
  done
done

# =========================
# Streaming Benchmark
# =========================

wget https://zenodo.org/records/23667029/files/streaming.csv?download=1 -O ${PWD}/../benchmark_results/data/streaming.csv