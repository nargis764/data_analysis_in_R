# Explaining Car Types Using Data: PCA on Vehicle Specifications

Uses PCA to uncover key drivers of vehicle differences and evaluate how clearly car types separate in real-world data.

***How much do car specifications actually tell us about what type of car we're looking at?***

## 📊 Results Preview
![figure-1](assets/variance_rotation_plot.png)


![figure-2](assets/pca_scatter_plot.png)

## 🧠 Introduction
This project analyzes a 2025 car listings dataset to examine whether vehicle specifications (e.g., dimensions, performance, price) can meaningfully distinguish between car types such as sedans, SUVs, coupes, and hatchbacks. The goal is to understand how much information these numerical features carry in defining real-world vehicle categories.

## 🔍 Approach
To reduce complexity across multiple correlated features, I applied Principal Component Analysis (PCA) on scaled numerical variables. I first evaluated how much variance is captured by the principal components, then analyzed variable contributions using loadings. Finally, I visualized car types in the reduced 2D space (PC1 vs. PC2) to assess whether distinct clusters emerge.


## ⚙️ Analysis

- Cleaned dataset and removed non-relevant categorical features  
- Standardized numerical variables  
- Applied PCA using `prcomp()`  
- Visualized:
  - Variance explained by components  
  - Variable loadings (rotation matrix)  
  - Car type distribution in PC space  

📁 Full code available in `/analysis` folder.


## 📌 Key Insights

- PC1 & PC2 explain **>60% of variance**, enabling effective dimensionality reduction  
- **PC1:** Performance vs efficiency/power trade-off  
- **PC2:** Overall vehicle size and capacity  
- **SUVs:** Clearly associated with larger dimensions  
- **Hatchbacks:** Cluster around smaller vehicle profiles  
- **Coupes:** Align with higher performance and price  
- **Sedans:** Overlap heavily → least distinguishable category  

## 📎 References
- Dataset: TidyTuesday (https://github.com/rfordatascience/tidytuesday/tree/main/data/2025/2025-12-09)
- Visualization approach adapted from DSC385 Dimension Reduction materials (https://wilkelab.org/DSC385/worksheets/dimension-reduction-1.html)
