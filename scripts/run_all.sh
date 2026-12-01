set -euo pipefail

./download_changelists.sh
./run_benchmarks.sh
./extract.sh
./plot.sh