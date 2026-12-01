set -euo pipefail

DATA_DIR="${PWD}/../benchmark_results/data"
RAW_DATA_DIR="${DATA_DIR}/raw_data"

echo "=== Extracting benchmark results from ${RAW_DATA_DIR} to ${DATA_DIR}... ==="

cd extraction_scripts || exit

Rscript extract_main_benchmark.R
Rscript extract_fm_buffer.R
Rscript extract_small_blocks.R
Rscript extract_vcycle_stepsize.R