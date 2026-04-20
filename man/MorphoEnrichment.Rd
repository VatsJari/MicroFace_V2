\name{MorphoEnrichment}
\alias{MorphoEnrichment}
\title{Morphological Feature Enrichment Analysis}
\description{
Perform enrichment analysis to identify which morphological features
are characteristic of specific clusters or groups. Calculates cluster-specific
mean enrichment, effect sizes (Cohen's d), and statistical significance
(Kruskal-Wallis test). Results are visualized as a heatmap.
}
\usage{
MorphoEnrichment(microface_obj,
                 group_by = "gmm_cluster",
                 features = NULL,
                 exclude_features = c("ImageNumber", "ObjectNumber", "Metadata_", "Center_X", "Center_Y"),
                 scale_features = TRUE,
                 test_method = "kruskal.test",
                 p_adjust_method = "fdr",
                 effect_size = TRUE,
                 heatmap_scale = "row",
                 heatmap_colors = c("blue", "white", "red"),
                 heatmap_title = NULL,
                 show_heatmap = TRUE,
                 verbose = TRUE)
}
\arguments{
\item{microface_obj}{A MicroFaceV2 object}

\item{group_by}{Column name to group by for enrichment analysis.
  Can be cluster assignments (e.g., "gmm_cluster", "kmeans_cluster") or
  any categorical metadata column (e.g., "Condition", "Treatment").
  Default: "gmm_cluster"}

\item{features}{Character vector of specific features to analyze.
  If NULL, uses all numeric features from the assay matrix.
  Default: NULL}

\item{exclude_features}{Character vector of feature names to exclude.
  Default: c("ImageNumber", "ObjectNumber", "Metadata_", "Center_X", "Center_Y")}

\item{scale_features}{Logical. Scale features to mean = 0, sd = 1?
  Default: TRUE}

\item{test_method}{Statistical test to use for group comparisons.
  Options: "kruskal.test" (default), "anova", "wilcox.test".
  Default: "kruskal.test"}

\item{p_adjust_method}{Method for p-value adjustment for multiple comparisons.
  Options: "fdr", "bonferroni", "holm", "none". Default: "fdr"}

\item{effect_size}{Logical. Compute effect sizes (Cohen's d for one-vs-all)?
  Default: TRUE}

\item{heatmap_scale}{How to scale the heatmap. Options: "row", "column", "none".
  Default: "row"}

\item{heatmap_colors}{Color palette for heatmap. Default: c("blue", "white", "red")}

\item{heatmap_title}{Heatmap title. If NULL, automatically generated.
  Default: NULL}

\item{show_heatmap}{Logical. Display the heatmap? Default: TRUE}

\item{verbose}{Logical. Print progress messages? Default: TRUE}
}
\value{
List containing:
  \itemize{
    \item{enrichment_matrix: Mean feature values per group (matrix)}
    \item{effect_sizes: Cohen's d for each feature-group combination (data frame)}
    \item{statistics: Statistical test results with p-values (data frame)}
    \item{significant_features: Character vector of features with significant differences}
    \item{heatmap_plot: ggplot2 heatmap object}
    \item{summary: Summary statistics list}
    \item{parameters: List of parameters used}
  }
}
\details{
The enrichment analysis workflow:
\enumerate{
  \item Extracts morphological features from the MicroFaceV2 object
  \item Optionally scales features to z-scores for comparability
  \item Calculates mean enrichment per feature for each group
  \item Performs statistical tests (Kruskal-Wallis, ANOVA, or Wilcoxon)
  \item Adjusts p-values for multiple comparisons (FDR, Bonferroni, etc.)
  \item Computes effect sizes (Cohen's d) for one-vs-all comparisons
  \item Creates a heatmap visualization with optional hierarchical clustering
}

\strong{Interpreting Results:}
\itemize{
  \item \strong{Enrichment matrix}: Positive values indicate features that are
        higher than average in that group; negative values indicate lower than average.
  \item \strong{Effect sizes (Cohen's d)}: Values > 0.2 indicate small effect,
        > 0.5 medium effect, > 0.8 large effect.
  \item \strong{Significant features}: Features with adjusted p-value < 0.05
        show significant differences across groups.
}
}
\examples{
\dontrun{
# Basic enrichment analysis for GMM clusters
enrichment <- MorphoEnrichment(microglia, group_by = "gmm_cluster")

# View results
head(enrichment$enrichment_matrix)
print(enrichment$heatmap_plot)

# Get top enriched features
top_features <- GetTopEnrichedFeatures(enrichment, n = 5)
print(top_features)

# Enrichment for experimental conditions
enrichment <- MorphoEnrichment(microglia, group_by = "Condition")

# Analyze specific features only
enrichment <- MorphoEnrichment(microglia,
                              group_by = "gmm_cluster",
                              features = c("Area_cell", "RI", "area_ratio"))

# Custom heatmap colors
enrichment <- MorphoEnrichment(microglia,
                              group_by = "gmm_cluster",
                              heatmap_colors = c("purple", "black", "yellow"))

# ANOVA instead of Kruskal-Wallis
enrichment <- MorphoEnrichment(microglia,
                              group_by = "gmm_cluster",
                              test_method = "anova")

# Skip effect size calculation
enrichment <- MorphoEnrichment(microglia,
                              group_by = "gmm_cluster",
                              effect_size = FALSE)
}
}
\seealso{
\code{\link{PlotEnrichment}} for plotting enrichment results,
\code{\link{GetTopEnrichedFeatures}} for extracting top features,
\code{\link{ClusterCells}} for generating cluster assignments
}
\author{
MicroFaceV2 Package Developers
}
\keyword{enrichment}
\keyword{statistical}
\keyword{visualization}
\keyword{morphology}
