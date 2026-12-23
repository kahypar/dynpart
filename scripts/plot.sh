set -euo pipefail

R_DIR=../scripts/plotting_scripts
RESULTS_DIR=benchmark_results

cd $R_DIR || exit

Rscript parameter-tuning_combi.R
Rscript time_vs_n.R
Rscript subtimings.R
Rscript small_blocks.R
Rscript fm_buffer.R
Rscript vcycle_stepsize.R
Rscript parameter-tuning_combi_table.R
python3 table.py
Rscript streaming.R

cd ../../$RESULTS_DIR/plots/latex || exit

latexmk -pdf fig_1_parameter-tuning_combi_pareto.tex -outdir=../ -auxdir=. # > /dev/null 2>&1
latexmk -pdf fig_3_parameter-tuning_combi_km1.tex -outdir=../ -auxdir=. # > /dev/null 2>&1
latexmk -pdf fig_4_parameter-tuning_random_mixed_subtimings.tex -outdir=../ -auxdir=. # > /dev/null 2>&1
latexmk -pdf fig_5_parameter-tuning_small_blocks_combined.tex -outdir=../ -auxdir=. # > /dev/null 2>&1
latexmk -pdf fig_6_parameter-tuning_fm_buffer_combined.tex -outdir=../ -auxdir=. # > /dev/null 2>&1
latexmk -pdf fig_7_parameter-tuning_vcycle_stepsize_combined.tex -outdir=../ -auxdir=. # > /dev/null 2>&1
latexmk -pdf fig_8_parameter-tuning_random_mixed_time_vs_n.tex -outdir=../ -auxdir=. # > /dev/null 2>&1
latexmk -pdf fig_9_streaming.tex -outdir=../ -auxdir=. # > /dev/null 2>&1

echo "All Plots created. You can find them in the $RESULTS_DIR/plots directory."