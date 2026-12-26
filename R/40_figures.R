# Step 40. Figures of the README.
# Input : output/tables/{A3d,A8}*.csv (tracked, so this step needs no download)
# Output: output/figures/{people,typing,activities}.png

suppressPackageStartupMessages({library(data.table); library(ggplot2)})
source(file.path("R", "paths.R"))
blue <- "#257de0"; orange <- "#f47230"; pale <- "#b9cfe8"; grey <- "#9a9a9a"; ink <- "#191919"
theme_set(theme_minimal(base_size = 11) + theme(
  panel.grid = element_blank(), axis.line.x = element_line(colour = "#c2c2c2"), text = element_text(colour = ink),
  axis.text = element_text(colour = "#666666"), axis.title = element_text(colour = "#666666"),
  plot.title = element_text(face = "bold", size = 12), plot.title.position = "plot", strip.text = element_text(hjust = 0, colour = ink),
  legend.position = "top", legend.justification = "left", legend.title = element_blank()))
tab <- function(name) fread(file.path(DIR_TAB, paste0(name, ".csv")))
keep <- function(plot, name, width, height)
  ggsave(file.path(DIR_FIG, paste0(name, ".png")), plot, width = width, height = height, dpi = 200, bg = "white")
check <- tab("A8_device_swap_check")

o <- check[order(ratio_as_labeled)][, place := .I]
keep(ggplot(o, aes(place, ratio_as_labeled, colour = swapped)) + geom_hline(yintercept = 1, colour = "#c2c2c2") + geom_point(size = 2.8) +
  scale_y_log10(breaks = c(.2, .5, 1, 2, 5, 10)) + scale_x_continuous(breaks = NULL) + scale_colour_manual(values = c(blue, orange), guide = "none") +
  annotate("text", x = 5.5, y = .25, hjust = 0, size = 3.7, colour = ink, label = "IDs 1637 to 1640") +
  labs(x = "51 people, sorted", y = "Watch / phone movement", title = "Watch to phone ratio per person, files as labeled"), "people", 8, 3.4)

long <- rbind(check[, .(activity = "Typing", phone = typing_mad_phone, watch = typing_mad_watch, swapped)],
              check[, .(activity = "Walking", phone = walking_mad_phone, watch = walking_mad_watch, swapped)])
keep(ggplot(long[!is.na(phone) & !is.na(watch)], aes(phone, watch, colour = swapped)) + geom_abline(colour = "#c2c2c2", linetype = 2) + geom_point(size = 2.2, alpha = .85) +
  facet_wrap(~activity) + scale_x_log10() + scale_y_log10() + scale_colour_manual(values = c(blue, orange), labels = c("47 people", "IDs 1637 to 1640")) +
  labs(x = "Movement in the file labeled phone (m/s²)", y = "Movement in the file labeled watch (m/s²)", title = "Movement by file while typing and walking"), "typing", 8, 3.8)

a <- tab("A3d_ratio_by_activity_all_records")
keep(ggplot(a, aes(ratio, reorder(activity, ratio), fill = activity_group == "non-hand")) + geom_col(width = .65) + geom_vline(xintercept = 1, colour = "#666666", linewidth = .4) +
  geom_text(aes(label = sprintf("%.1f", ratio)), hjust = -.25, size = 3.3, colour = ink) +
  scale_fill_manual(values = c(blue, pale), labels = c("Hand activities", "Whole-body activities")) + scale_x_continuous(limits = c(0, 34), expand = c(0, 0)) +
  labs(x = "Watch / phone movement", y = NULL, title = "Watch to phone ratio by activity"), "activities", 8, 4.6)
