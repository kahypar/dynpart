set -euo pipefail

./download_changelists.sh
./run_benchmarks.sh "$@" # All arguments passed to this script are forwarded to run_benchmarks.sh
./extract.sh
./plot.sh