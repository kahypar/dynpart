source("theme_tikz.R")

suppressPackageStartupMessages({
    library(tidyverse)
    library(ggplot2)
    library(RColorBrewer)
    library(dotenv)
    library(kableExtra)
})

DISPLAY_NAMES <- c(
    "greedy" = "Greedy",
    "hashing" = "Hashing",
    "hermes_100" = "Hermes 100\\%",
    "hermes_10" = "Hermes 10\\%",
    "leopard" = "Leopard",
    "no_localFM" = "Inc. Refiner",
    "only_localFM_1000" = "Localized FM 1K",
    "only_localFM_100" = "Localized FM",
    "only_localFM_10000000" = "Localized FM 10M",
    "vcycle_100" = "V-cycle 100\\%",
    "vcycle_20" = "V-cycle 20\\%",
    "streaming" = "Streaming",
    "MT-KaHyPar" = "Mt-KaHyPar",
    "MT-KaHyPar-single" = "Mt-KaHyPar",
    "FREIGHT" = "FREIGHT",
    "FREIGHT-IMB" = "FREIGHT-IMB",
    "greedy_streaming" = "greedy streaming"
)

STRATEGY_COLORS <- c(
  "greedy" = KITColors[["KITpurple"]],
  "hashing" = KITColors[["KITpurple70"]],
  "hermes_100" = KITColors[["KITbrown70"]],
  "hermes_10" = KITColors[["KITbrown"]],
  "leopard" = KITColors[["KITorange"]],
  "no_localFM" = KITColors[["KITdarkblue"]],
  "only_localFM_100" = KITColors[["KITgreen"]],
  "only_localFM_1000" = KITColors[["KITgreen"]],
  "only_localFM_10000000" = KITColors[["KITgreen70"]],
  "vcycle_100" = KITColors[["KITcyan"]],
  "vcycle_20" = KITColors[["KITcyan70"]],
  "streaming" = KITColors[["KITpurple"]],
  "MT-KaHyPar" = KITColors[["KITred"]],
  "MT-KaHyPar-single" = KITColors[["KITred"]],
  "FREIGHT" = KITColors[["KITiceblue"]],
  "FREIGHT-IMB" = KITColors[["KITblack70"]],
  "greedy_streaming" = KITColors[["KITpurple70"]]
)

STRATEGY_SHAPES <- c(
    "greedy" = 16,
    "hashing" = 17,
    "hermes_100" = 15,
    "hermes_10" = 15,
    "leopard" = 18,
    "no_localFM" = 19,
    "only_localFM_100" = 20,
    "only_localFM_1000" = 20,
    "only_localFM_10000000" = 21,
    "vcycle_20" = 21,
    "vcycle_100" = 21,
    "streaming" = 22,
    "MT-KaHyPar" = 23,
    "MT-KaHyPar-single" = 23,
    "FREIGHT" = 24,
    "FREIGHT-IMB" = 25,
    "greedy_streaming" = 22
)

STRATEGY_BAR_ORDER <- c(

    "MT-KaHyPar",
    "MT-KaHyPar-single",
    "vcycle_20",
    "vcycle_100",
    "only_localFM_100",
    "only_localFM_1000",
    "only_localFM_10000000",
    "no_localFM",
    "leopard",
    "hermes_10",
    "FREIGHT",
    "streaming",
    "FREIGHT-IMB",
    "hermes_100",
    "greedy",
    "greedy_streaming",
    "hashing"
)


STRATEGY_LEGEND_ORDER <- c(

    "MT-KaHyPar",
    "MT-KaHyPar-single",

    "FREIGHT",
    "FREIGHT-IMB",

    "vcycle_20",
    "vcycle_100",

    "leopard",

    "only_localFM_100",
    "only_localFM_1000",
    "only_localFM_10000000",

    "hermes_10",
    "hermes_100",

    "no_localFM",

    "hashing",
    "streaming",

    "greedy",
    "greedy_streaming"
)

GRAPH_DISPLAY_NAMES <- c(
    "3elt.hgr" = "3elt",
    "4elt.hgr" = "4elt",
    "AstroPh.hgr" = "AstroPh",
    "Enron.hgr" = "Enron",
    "Wiki-Vote.hgr" = "Wiki-Vote",
    "Orkut.hgr" = "Orkut",
    "LiveJournal.hgr" = "LiveJournal"
)

plot_time <- function(df) {

    p <- ggplot(df, aes(x = graph, y = time * 1000, fill = strategy)) +
        geom_col(position = position_dodge(width = 0.92), width = 0.8) +
        labs(
            title = "",
            x = "",
            y = "Time per Edge [ns]",
            fill = "Strategy"
        ) +
        theme_paper() +
        scale_y_log10() +
        scale_fill_algo() +
        theme(
            axis.text.x = element_text(angle = 45, hjust = 1)
        )

    p
}

plot_connectivity <- function(df) {

    p <- ggplot(df, aes(x = graph, y = km1, fill = strategy)) +
        geom_col(position = position_dodge(width = 0.92), width = 0.8) +
        labs(
            title = "",
            x = "",
            y = "Cut Ratio",
            fill = "Strategy"
        ) +
        theme_paper() +
        scale_fill_manual(values = STRATEGY_COLORS, labels = DISPLAY_NAMES, breaks = STRATEGY_LEGEND_ORDER) +
        theme(
            axis.text.x = element_text(angle = 45, hjust = 1)
        )
        
    p
}

plot_combined <- function(p1, p2) {
    library(patchwork)

    p1 <- p1 + theme(
        legend.position = "bottom",
        plot.margin = margin(0, 5, 5, 0),
    )

    p2 <- p2 + theme(legend.position = "none", plot.margin = margin(0, 5, 5, 0)) + guides(Color = "none")

    combined_plot <- p1 / p2 + plot_layout(ncol = 2, guides = "collect") & theme(legend.position = "bottom",
        legend.key.size = unit(0.5, "lines"),
        legend.margin = margin(-15, 0, 0, 0),
    )

    save(file_name = "fig_9_streaming", plot_dir = plot_dir, plot = combined_plot, width = 7, height = 2.7)
    combined_plot
}

# =============================================================================

data_dir <- "../../benchmark_results/data"
plot_dir <- "../../benchmark_results/plots/latex"
dir.create(plot_dir, showWarnings = FALSE)

df <- read_csv(file.path(data_dir, "streaming.csv"), show_col_types = FALSE) 

df <- df %>%
    # mutate(km1 = km1 / edges) %>% # convert km1 to cut ratio
    # mutate(time = time / edges) %>%
    mutate(graph = GRAPH_DISPLAY_NAMES[graph])


# ─── Combined Bar Plot ────────────────────────────────────────────────────

df$strategy <- factor(df$strategy, levels = STRATEGY_BAR_ORDER)

p1 <- plot_connectivity(df)
p2 <- plot_time(df)
p3 <- plot_combined(p1, p2)
