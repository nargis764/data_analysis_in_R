#importing necessary packages

library(tidyverse)
library(patchwork)

# Data loading/wrangling/analysis code here
# (You can make more code chunks as needed)
library(broom)
library(dplyr)

#data loading
qatarcars <- read_csv("https://raw.githubusercontent.com/rfordatascience/tidytuesday/main/data/2025/2025-12-09/qatarcars.csv", show_col_types = FALSE)

#exploring data
head(qatarcars)

#cleaning data
qatarcars_cleaned <- qatarcars |>
  select(-enginetype, -origin, -make, -model) |> #removing categorical columns that are not needed for our analysis
  drop_na()                                      #removing rows with missing values

#applying PCA
pca_fit_qatarcars <- qatarcars_cleaned |>
  select(where(is.numeric)) |> #keep only numerical columns
  scale() |>                   #scale to 0 mean and unit variance
  prcomp()                     #apply PCA


head(pca_fit_qatarcars)



#variance and rotation plot

#creating variance plot
p1 <- pca_fit_qatarcars |>
  #extract eigenvalues
  tidy(matrix="eigenvalues") |>
  ggplot(aes(PC, percent)) +
  geom_col(fill="#51b2e5") +
  #geom_col(fill="#0072B2") +
  scale_x_continuous(
    #creates one axis tick per PC
    breaks = 1:10
  ) +
  scale_y_continuous(
    name="variance explained",
    #format y axis ticks as percent values
    label = scales::label_percent(accuracy=1)) +
  theme_minimal() +
  #modifying font color
  theme(axis.title.y = element_text(size=14, color="black"),  #modifying y-axis title
        axis.title.x = element_text(size=14, color="black"),  #modifying x-axis title
        axis.text.x = element_text(size=12, face="bold"),     #modifying x-axis ticks
        axis.text.y = element_text(size=12, face="bold"))     #modifying y-axis ticks


#defining arrow style for the rotation matrix plot
arrow_style <- arrow(angle=20, length = grid::unit(8, "pt"),
                     ends="first", type="closed")

#creating rotation plot
p2 <- pca_fit_qatarcars |>
  #extracting rotations
  tidy(matrix="rotation") |>
  pivot_wider(names_from="PC", values_from="value", names_prefix="PC") |>
  #order of variables are- 
  #length, width, height, seating, trunk, economy, horsepower, price, mass, performance
  mutate(hjust=c(0.05, 0.9, 0.5, 0.5, 0.6, 1.1, 1.1, 0.5, 1, -0.1),
         vjust=c(-0.4, -0.4,-0.5, -0.2, -0.6, 0.2, 0.4, 1, -0.4, 0.3)) |> #creating columns for later use in adjusting text locations
  ggplot(aes(PC1, PC2)) +
  geom_segment(xend=0, yend=0, arrow=arrow_style) +
  geom_text(aes(label=column, hjust=hjust, vjust=vjust), colour = "#08519C", fontface = "bold") +
  coord_fixed(xlim=c(-0.8, 0.8),
              ylim=c(-0.4, 0.6)) +
  theme_minimal() +
  theme(axis.title.y = element_text(size=14, color="black"), #modifying y-axis title
        axis.title.x = element_text(size=14, color="black"), #modifying x-axis title
        axis.text.x = element_text(size=12, face="bold"),    #modifying x-axis ticks
        axis.text.y = element_text(size=12, face="bold"),    #modifying y-axis ticks
  ) 

#compound plot combining variance and rotation plot
p <- (p1 + p2) + 
  # adjusting plot layout using patchwork functions
  plot_layout(widths = c(3, 4)) +
  #adding and modifying plot title, subtitle and caption
  plot_annotation(
    title = "PC1 and PC2 combindly captures more than 60% of the variance in data", 
    subtitle = "Rotation plot of PC1 and PC2 and variance explained by each PC", 
    caption = "data source: qatarcars dataset(TidyTuesday)",
    tag_levels = "a",
    theme = theme(
      plot.title = element_text(size = 20, face = "bold"),
      plot.subtitle = element_text(size = 16),
      plot.caption = element_text(size = 12),
    )
  )
ggsave(filename = "assets/variance_rotation_plot.png", plot = p, width = 10, height = 6)
p


# creating categorical color codes using 'okabe-ito' palette
category_colors <- c('#56B4E9', '#D55E00', '#F0E442', '#009E73')


p3 <- pca_fit_qatarcars |>
  #add original dataset to the PCs
  augment(qatarcars_cleaned) |>
  ggplot(aes(.fittedPC1, .fittedPC2)) +
  geom_point(aes(color= type), size=1.4) + 
  scale_color_manual(
    values = category_colors    # applying color coding defined earlier
  ) +
  theme_minimal() +
  theme(axis.text.x = element_text(size=10, face="bold"),  #modifying x-axis ticks
        axis.text.y = element_text(size=10, face="bold"),  #modifying y-axis ticks
        legend.position = "top",                           #putting legends on top
        legend.title = element_blank())  +                 #removing legend title
  scale_x_continuous(name="PC1") +
  scale_y_continuous(name="PC2") +
  guides(color = guide_legend(override.aes = list(size = 3))) #increasing legend size


p4 <- p3 + 
  #adding and modifying plot title, subtitle and caption
  plot_annotation(
    title = "Sedan cars show more overlap accross both the PCs", 
    subtitle = "Scatter plot of PC2 vs. PC1, colored by car type",
    caption = "data source: qatarcars dataset(TidyTuesday)",
    theme = theme(
      plot.title = element_text(size = 16, face = "bold"),
      plot.subtitle = element_text(size = 12),
    )
  )

p4

ggsave(
  filename = "assets/pca_scatter_plot.png",
  plot = p4,
  width = 8,
  height = 5
)
