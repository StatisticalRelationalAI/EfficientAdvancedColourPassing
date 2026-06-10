library(ggplot2)
library(dplyr)
library(patchwork)
library(stringr)
library(tikzDevice)

use_tikz = TRUE

file_inter = "results-inter_stats-offline-prepared.csv"
file_intra = "results-intra_stats-offline-prepared.csv"

if (use_tikz) {
  lpos_inter = c(0.64, 0.75)
  lpos_intra = c(0.13, 0.714)
} else {
  lpos_inter = "bottom"
  lpos_intra = "bottom"
}

if (file.exists(file_inter)) {
  data_inter = read.csv(file = file_inter, sep=",", dec=".")

  data_inter_filtered = filter(data_inter, d > 12)
  data_inter_filtered = filter(data_inter_filtered, p <= 20)
  data_inter_filtered = filter(data_inter_filtered, mean_alpha >= 0)
  data_inter_filtered$p <- as.character(data_inter_filtered$p)

  for (a in c("ccp", "acp")) {
    data_inter_filtered_a = filter(data_inter_filtered, algo == a)

    if (a == "ccp") {
      suffix = "acp"
    } else {
      suffix = "acp-updated"
    }

    if (use_tikz) {
      tikz(paste("plot-offline-inter-", suffix, ".tex", sep=""), standAlone = FALSE, width = 2.9, height = 1.6)
    } else {
      pdf(file = paste("plot-offline-inter-", suffix, ".pdf", sep=""), height = 2.4)
    }

    p1 <- ggplot(data_inter_filtered_a, aes(x=d, y=mean_alpha, group=p, color=p, fill=p)) +
      geom_line(aes(group=p, linetype=p, color=p)) +
      geom_point(aes(group=p, shape=p, color=p, fill=p)) +
      xlab("$d$") +
      ylab("$\\beta$") +
      theme_classic() +
      theme(
        axis.line.x = element_line(arrow = grid::arrow(length = unit(0.1, "cm"))),
        axis.line.y = element_line(arrow = grid::arrow(length = unit(0.1, "cm"))),
        legend.position = lpos_inter,
        legend.title = element_blank(),
        legend.text = element_text(size=8),
        legend.background = element_rect(fill = NA),
        legend.spacing.y = unit(0, 'mm')
      ) +
      guides(
        color = guide_legend(nrow = 3, byrow = TRUE),
        linetype = guide_legend(nrow = 3, byrow = TRUE),
        shape = guide_legend(nrow = 3, byrow = TRUE)
      ) +
      scale_color_manual(
        values = c(
          rgb(247,192,26, maxColorValue=255),
          rgb(78,155,133, maxColorValue=255),
          rgb(37,122,164, maxColorValue=255),
          rgb(86,51,94,   maxColorValue=255),
          rgb(126,41,84,  maxColorValue=255)
        ),
        breaks = c("3", "5", "10", "15", "20"),
        labels = c("$\\gamma=0.03$", "$\\gamma=0.05$", "$\\gamma=0.1$", "$\\gamma=0.15$", "$\\gamma=0.2$")
      ) +
      scale_linetype_manual(
        values = c("solid", "dashed", "longdash", "dotted", "twodash"),
        breaks = c("3", "5", "10", "15", "20"),
        labels = c("$\\gamma=0.03$", "$\\gamma=0.05$", "$\\gamma=0.1$", "$\\gamma=0.15$", "$\\gamma=0.2$")
      ) + 
      scale_shape_manual(
        values = c(19, 17, 15, 23, 8),
        breaks = c("3", "5", "10", "15", "20"),
        labels = c("$\\gamma=0.03$", "$\\gamma=0.05$", "$\\gamma=0.1$", "$\\gamma=0.15$", "$\\gamma=0.2$")
      ) +
      scale_fill_manual(
        values = c(
          rgb(247,192,26, maxColorValue=255),
          rgb(78,155,133, maxColorValue=255),
          rgb(37,122,164, maxColorValue=255),
          rgb(86,51,94,   maxColorValue=255),
          rgb(126,41,84,  maxColorValue=255)
        ),
        breaks = c("3", "5", "10", "15", "20"),
        labels = c("$\\gamma=0.03$", "$\\gamma=0.05$", "$\\gamma=0.1$", "$\\gamma=0.15$", "$\\gamma=0.2$")
      ) +
      scale_y_continuous(
        limits = c(0, 70),
        breaks = c(seq(0, 60, 20))
      )

    print(p1)

    dev.off() 
  }
}

if (file.exists(file_intra)) {
  data_intra = read.csv(file = file_intra, sep=",", dec=".")

  data_intra_filtered = filter(data_intra, d > 2)
  data_intra_filtered = filter(data_intra_filtered, mean_alpha >= 0)
  data_intra_filtered$k <- as.character(data_intra_filtered$k)

  for (a in c("ccp", "acp")) {
    data_intra_filtered_a = filter(data_intra_filtered, algo == a)

    if (a == "ccp") {
      suffix = "acp"
    } else {
      suffix = "acp-updated"
    }

    if (use_tikz) {
      tikz(paste("plot-offline-intra-", suffix, ".tex", sep=""), standAlone = FALSE, width = 2.9, height = 1.6)
    } else {
      pdf(file = paste("plot-offline-intra-", suffix, ".pdf", sep=""), height = 2.4)
    }

    p2 <- ggplot(data_intra_filtered_a, aes(x=d, y=mean_alpha, group=k, color=k)) +
      geom_line(aes(group=k, linetype=k, color=k)) +
      geom_point(aes(group=k, shape=k, color=k)) +
      xlab("$d$") +
      ylab("$\\beta$") +
      theme_classic() +
      theme(
        axis.line.x = element_line(arrow = grid::arrow(length = unit(0.1, "cm"))),
        axis.line.y = element_line(arrow = grid::arrow(length = unit(0.1, "cm"))),
        legend.position = lpos_intra,
        legend.title = element_blank(),
        legend.text = element_text(size=8),
        legend.background = element_rect(fill = NA),
        legend.spacing.y = unit(0, 'mm')
      ) +
      guides(fill = "none") +
      scale_color_manual(
        values = c(
          rgb(247,192,26, maxColorValue=255),
          rgb(78,155,133, maxColorValue=255),
          rgb(37,122,164, maxColorValue=255)
        ),
        breaks = c("1", "3", "7"),
        labels = c("$k=1$", "$k=3$", "$k=7$")
      ) +
      scale_linetype_discrete(
        breaks = c("1", "3", "7"),
        labels = c("$k=1$", "$k=3$", "$k=7$")
      ) + 
      scale_shape_discrete(
        breaks = c("1", "3", "7"),
        labels = c("$k=1$", "$k=3$", "$k=7$")
      ) +
      scale_y_continuous(
        limits = c(0, 1283),
        breaks = c(seq(0, 1200, 200))
      )

    print(p2)

    dev.off() 
  }
}