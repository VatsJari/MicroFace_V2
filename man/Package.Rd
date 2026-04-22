\name{MicroFaceV2-package}
\alias{MicroFaceV2-package}
\alias{MicroFaceV2}
\docType{package}
\title{MicroFaceV2: Single-Cell Morphology Analysis for Microglia}
\description{
Comprehensive toolkit for analyzing single-cell morphology data from CellProfiler
outputs. Includes dimensionality reduction (PCA, UMAP, t-SNE), clustering
(GMM, K-means, Spectral), visualization, and morphological feature enrichment
analysis.

The package follows a Seurat-inspired workflow with a focus on microglial
morphology analysis, including specialized features like ramification index (RI),
branching analysis, and uncertainty-based filtering for GMM clustering.
}
\details{
\strong{Main Workflow:}
\enumerate{
  \item Load data with \code{\link{ProcessCellprofilerData}}
  \item Add metadata with \code{\link{AddMetaData}}
  \item Run dimensionality reduction: \code{\link{ApplyPCA}}, \code{\link{ApplyUMAP}}, \code{\link{ApplyTSNE}}
  \item Cluster cells with \code{\link{ClusterCells}} (GMM default)
  \item Visualize with \code{\link{PlotReductions}} and \code{\link{PlotSpatial}}
  \item Perform enrichment analysis with \code{\link{MorphoEnrichment}}
}

\strong{Quick Start:}
\preformatted{
library(MicroFaceV2)
QuickLoad()

# Process data
microglia <- ProcessCellprofilerData("soma.txt", "cell.txt")

# Add metadata
metadata <- data.frame(ImageNumber_cell = 1:10, Condition = "Treatment")
microglia <- AddMetaData(microglia, metadata, by = "ImageNumber_cell")

# Run analysis
microglia <- ApplyPCA(microglia)
microglia <- ApplyUMAP(microglia)
microglia <- ClusterCells(microglia)

# Visualize
PlotReductions(microglia, reduction = "umap", color_by = "gmm_cluster")
}

\strong{Package Dependencies:}
\strong{Essential:} ggplot2, mclust, uwot, Rtsne, readr
\strong{Visualization:} ggrepel, patchwork, RColorBrewer, viridisLite
\strong{Optional:} dplyr, tidyr, rstatix, kernlab, RANN, irlba, Matrix, cluster

Use \code{\link{QuickLoad}} for fast loading of essential packages, or
\code{\link{LoadPackages}} for full installation and loading.
}
\author{
MicroFaceV2 Package Developers
Maintainer: Your Name <your.email@example.com>
}
\seealso{
Useful links:
\url{https://github.com/yourusername/MicroFaceV2}
}
\keyword{package}
\keyword{morphology}
\keyword{clustering}
\keyword{single-cell}
\keyword{visualization}
