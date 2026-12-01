source("utility.R")

suppressPackageStartupMessages({
    library(tidyverse)
})

FILENAME_TO_STRATEGY <- c(
    "localFM_rebalance_vcycle_kway_fm_1_10_100_1_sb_0" = "sb_0",
    "localFM_rebalance_vcycle_kway_fm_1_10_100_1_sb_1" = "sb_1",
    "localFM_rebalance_vcycle_kway_fm_1_10_100_1_sb_2" = "sb_2",
    "localFM_rebalance_vcycle_kway_fm_1_10_100_1_sb_5" = "sb_5",
    "localFM_rebalance_vcycle_kway_fm_1_10_100_1_sb_10" = "sb_10",
    "localFM_rebalance_vcycle_kway_fm_1_10_100_1_sb_20" = "sb_20",
    "localFM_rebalance_vcycle_kway_fm_1_10_100_1_sb_100" = "sb_100",
    "localFM_rebalance_vcycle_kway_fm_1_10_100_1_sb_2147483647" = "sb_inf"
)

data_dir <- "../../benchmark_results/data/raw_data"
export_data_dir <- "../../benchmark_results/data/small_blocks"

dir.create(export_data_dir, showWarnings = FALSE)

df <- get_df(file.path(data_dir, "random_mixed_changelists_small_blocks")) 
df <- df %>%
    mutate(changelist = "random_mixed_changelists")

df <- df %>%
    mutate(changes_processed_pct = row_number) %>%
    filter(changes_processed_pct <= 100) %>%
    filter(k != 128) %>%
    select(c("strategy", "changes_processed_pct", "km1", "imbalance", "time", "seed", "k", "graph", "changelist", "change", "row_number")) %>%
    # since we compute the interpolation for repartition below we need to aggregate over seeds here
    group_by(changelist, strategy, graph, row_number, k) %>%
    mutate(time = if_else(strategy == "repartition", mean(time), time)) %>%
    ungroup() %>%
    group_by(changelist, strategy, graph, k, seed) %>%
    mutate(max_row = max(row_number)) %>%
    mutate(change_count = change[row_number == max_row]) %>%
    # Repartition strategy is only simulated for 100 equidistant changes, so we need to perform a interpolation to get the correct time
    mutate(time = if_else(strategy == "repartition", time / row_number * change_count, time)) %>%
    mutate(time = if_else(strategy == "repartition", time * (changes_processed_pct / 100), time)) %>%
    select(-max_row, -change_count, -change, -row_number) %>%
    ungroup()

# create a new directory for each changelist and save a separate csv file for each strategy in the corresponding directory
for (changelist in unique(df$changelist)) {
    changelist_dir <- file.path(export_data_dir, changelist)
    dir.create(changelist_dir, showWarnings = FALSE)
    df_changelist <- df %>%
        filter(.data$changelist == .env$changelist)
    print(paste("Remaining changelists in filtered df: ", unique(df_changelist$changelist))) 
    for (strategy in unique(df_changelist$strategy)) {
        df_strategy <- df_changelist %>%
            filter(.data$strategy == .env$strategy)
        write_csv(df_strategy, file.path(changelist_dir, paste0(strategy, ".csv")))
    }
}

print(paste("Finished extracting data for small blocks benchmark. Exported to", export_data_dir))