suppressPackageStartupMessages({
    library(tidyverse)
    library(ggplot2)
    library(showtext)
    library(tikzDevice)
    library(dplyr)
})

args <- commandArgs(trailingOnly = TRUE)

FILENAME_TO_STRATEGY <- c(
    "localFM_rebalance_vcycle_kway_fm_1_1_-1_1_" = "no_localFM",
    "localFM_rebalance_vcycle_kway_fm_1_1_100_1_" = "only_localFM",
    "localFM_rebalance_vcycle_kway_fm_1_5_100_1_" = "vcycle_5",
    "localFM_rebalance_vcycle_kway_fm_1_10_100_1_" = "vcycle_10",
    "greedy_vcycle_kway_fm_1_5_100_1_" = "greedy_vcycle_5",
    "greedy_vcycle_kway_fm_1_10_100_1_" = "greedy_vcycle_10",
    "repartition_kway_fm_1_1_100_1_" = "repartition",
    "greedy_kway_fm_1_1_100_1_" = "greedy"
)

# Geometric mean with NA handling
geometric_mean <- function(x) {
    exp(mean(log(x[x > 0]), na.rm = TRUE))
}

# Load CSVs from a directory into a df
# This version expects a directory structure like: dir/graph/graph.hgr.changelist/run_1_seed_1.csv
read_strategy_csvs <- function(dir_path) {
  df_all <- NULL
  graphs <- list.dirs(dir_path, recursive = FALSE, full.names = FALSE)
  if (length(graphs) == 0) stop(paste("No graph directories found in", dir_path))

  for (graph in graphs) {
      graph_path <- file.path(dir_path, graph)
      changelist_dirs <- list.dirs(graph_path, recursive = FALSE, full.names = TRUE)
      if (length(changelist_dirs) == 0) stop(paste("No changelist directories found in", graph_path))
      if (length(changelist_dirs) > 1) stop(paste("Multiple changelist directories found in", graph_path))
      changelist_dir <- changelist_dirs[1]

      files <- list.files(changelist_dir, pattern = "\\.csv$", full.names = TRUE)
      if (length(files) == 0) stop(paste("No CSV files found in", changelist_dir))

      file_names <- tools::file_path_sans_ext(basename(files))
      file_names <- str_replace(file_names, "\\.csv$", "")

      df_graph <- bind_rows(
          setNames(
              lapply(files, function(file_path) {
                  data <- read.csv(file_path, header = TRUE)
                  data$row_number <- seq_len(nrow(data))
                  data
              }),
              file_names
          ),
          .id = "strategy"
      ) %>%
      mutate(run = str_extract(strategy, "run_\\d+"),
              seed = str_extract(strategy, "seed_\\d+")) %>%
      mutate(run = str_replace(run, "run_", ""),
              seed = str_replace(seed, "seed_", "")) %>%
      mutate(k = str_extract(strategy, "\\d+k")) %>%
      mutate(k = as.numeric(str_replace(k, "k", ""))) %>%
      mutate(strategy = str_replace(strategy, "run_\\d+_seed_\\d+_", "")) %>%
      mutate(strategy = FILENAME_TO_STRATEGY[str_replace(strategy, "^\\d+k_v\\d+_", "")]) %>%
      mutate(graph = graph) %>%
      mutate(time = time / 1000) # Convert ms to seconds

      if (is.null(df_all)) {
          df_all <- df_graph
      } else {
          df_all <- bind_rows(df_all, df_graph)
      }
  }
  df_all
}

get_df <- function(csv_path) {
  print(paste("Reading CSVs from", csv_path))
  if (!dir.exists(csv_path)) {
    stop(paste("Directory does not exist:", csv_path))
  }
  df <- read_strategy_csvs(csv_path)
  return(df)
}