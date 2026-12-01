source("utility.R")

suppressPackageStartupMessages({
    library(tidyverse)
})

data_dir <- "../../benchmark_results/data/raw_data"
export_data_dir <- "../../benchmark_results/data/main_benchmark"

dir.create(export_data_dir, showWarnings = FALSE)

df_rta <- get_df(file.path(data_dir, "rta_changelists"))
df_rta <- df_rta %>%
    mutate(changelist = "rta_changelists")

df_mixed <- get_df(file.path(data_dir, "random_mixed_changelists"))
df_mixed <- df_mixed %>%
    mutate(changelist = "random_mixed_changelists")

df_random_walk <- get_df(file.path(data_dir, "random_walk_changelists"))
df_random_walk <- df_random_walk %>%
    mutate(changelist = "random_walk_changelists")

df <- bind_rows(df_rta, df_mixed, df_random_walk)

df <- df %>%
    mutate(changes_processed_pct = row_number) %>%
    filter(changes_processed_pct <= 100) %>%
    filter(k != 128) %>%
    select(c("strategy", "changes_processed_pct", "km1", "imbalance", "time", "seed", "k", "graph", "changelist", "change", "row_number", "add_pin_duration_sum", "remove_pin_duration_sum", "localFM_duration_sum", "update_after_localFM_duration_sum")) %>%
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
    for (strategy in unique(df_changelist$strategy)) {
        df_strategy <- df_changelist %>%
            filter(.data$strategy == .env$strategy)
        write_csv(df_strategy, file.path(changelist_dir, paste0(strategy, ".csv")))
    }
}

print(paste("Finished extracting data for main benchmark. Exported to", export_data_dir))