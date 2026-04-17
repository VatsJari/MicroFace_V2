\name{ClusterCells}
\alias{ClusterCells}
\title{Cluster Cells Using Gaussian Mixture Models (GMM) or K-means}
\description{
Perform clustering on cells using GMM (default) or K-means. GMM provides
probabilistic cluster assignments with uncertainty estimates, allowing
filtering of low-confidence cells. For GMM, the optimal number of PCs is
automatically determined by variance explained threshold (default 85\%),
and the optimal number of clusters is selected using BIC.

This function follows the workflow: PCA (variance threshold) -> GMM ->
Uncertainty filtering -> Store results in metadata.
}
\usage{
ClusterCells(microface_obj,
             method = "gmm",
             use = "pca",
             var_threshold = 0.85,
             n_pcs = NULL,
             g_range = 1:20,
             n_clusters = NULL,
             uncertainty_threshold = 0.3,
             filter_low_confidence = TRUE,
             gmm_modelType = "VVV",
             nstart = 25,
             iter_max = 100,
             seed = 42,
             verbose = TRUE)
}
\arguments{
\item{microface_obj}{A MicroFaceV2 object}

\item{method}{Clustering method. Options: "gmm" (default), "kmeans".
  Default: "gmm"}

\item{use}{What to use for clustering. Options:
  \itemize{
    \item{"pca": Use PCA components (recommended)}
    \item{"features": Use raw features}
    \item{"custom": Provide custom matrix via custom_data parameter}
  }
  Default: "pca"}

\item{var_threshold}{Variance explained threshold for selecting number of PCs
  (GMM only). Default: 0.85 (85\%)}

\item{n_pcs}{Manual number of PCA components (overrides var_threshold).
  If NULL, uses var_threshold. Default: NULL}

\item{g_range}{Range of clusters to test for GMM (G = min:max) when
  n_clusters is NULL. Default: 1:20}

\item{n_clusters}{Fixed number of clusters. If NULL, automatically selected
  using BIC within g_range. Default: NULL}

\item{uncertainty_threshold}{Filter cells with uncertainty > this value (GMM only).
  Set to NULL to skip filtering. Default: 0.3 (30\% uncertainty)}

\item{filter_low_confidence}{Logical. Remove low confidence cells? (GMM only).
  Default: TRUE}

\item{gmm_modelType}{Type of GMM covariance model for mclust.
  Options: "VVV" (unconstrained, default), "EEE" (equal variance),
  "VII" (spherical). Default: "VVV"}

\item{nstart}{Number of random starts for K-means. Default: 25}

\item{iter_max}{Maximum iterations for K-means. Default: 100}

\item{seed}{Random seed for reproducibility. Default: 42}

\item{verbose}{Logical. Print progress messages? Default: TRUE}
}
\value{
MicroFaceV2 object with clustering results added to:
  \itemize{
    \item{\code{$clusters$method} - Clustering method used}
    \item{\code{$clusters$gmm} or \code{$clusters$kmeans} - Detailed results}
    \item{\code{$clusters$optimal_n_pcs} - Number of PCs used (GMM only)}
    \item{\code{$object$metadata$gmm_cluster} - Cluster assignments (GMM)}
    \item{\code{$object$metadata$gmm_uncertainty} - Uncertainty values (GMM)}
    \item{\code{$object$metadata$kmeans_cluster} - Cluster assignments (K-means)}
  }
}
\details{
\strong{GMM Clustering Workflow:}
\enumerate{
  \item Extracts PCA components or feature data
  \item Determines optimal number of PCs using variance threshold (85\% default)
  \item Runs GMM on selected PCs with automatic cluster selection via BIC
  \item Filters cells based on uncertainty threshold (removes ambiguous cells)
  \item Stores cluster labels and uncertainty in metadata
}

\strong{Uncertainty Interpretation:}
\itemize{
  \item Uncertainty = 0: Perfect classification (cell clearly belongs to one cluster)
  \item Uncertainty = 0.3: Moderate uncertainty (30\% chance of belonging to other clusters)
  \item Uncertainty = 0.5: Maximum uncertainty (equal probability between clusters)
}

The default threshold of 0.3 removes cells with >30\% classification uncertainty,
typically removing 10-20\% of cells that lie on cluster boundaries.
}
\examples{
\dontrun{
# Basic GMM clustering with automatic parameters
microglia <- ClusterCells(microglia)

# GMM with manual number of PCs
microglia <- ClusterCells(microglia, n_pcs = 30)

# GMM with fixed number of clusters
microglia <- ClusterCells(microglia, n_clusters = 8)

# GMM with custom uncertainty threshold
microglia <- ClusterCells(microglia, uncertainty_threshold = 0.2)

# GMM without filtering low confidence cells
microglia <- ClusterCells(microglia, filter_low_confidence = FALSE)

# K-means clustering
microglia <- ClusterCells(microglia, method = "kmeans", n_clusters = 5)

# Use raw features instead of PCA
microglia <- ClusterCells(microglia, use = "features", n_clusters = 6)

# Access results
head(microglia$object$metadata$gmm_cluster)      # Cluster assignments
head(microglia$object$metadata$gmm_uncertainty)  # Uncertainty values
table(microglia$object$metadata$gmm_cluster)     # Cluster sizes

# Visualize results (see PlotReductions and PlotSpatial)
PlotReductions(microglia, reduction = "umap", color_by = "gmm_cluster")
PlotSpatial(microglia, color_by = "gmm_cluster")
PlotReductions(microglia, reduction = "umap", color_by = "gmm_uncertainty",
               palette = "viridis")
}
}
\seealso{
\code{\link{PlotReductions}} for visualizing cluster assignments,
\code{\link{PlotSpatial}} for spatial visualization of clusters,
\code{\link{ApplyPCA}} for PCA preprocessing,
\code{\link{GetAvailableColumns}} to explore available columns
}
\author{
MicroFaceV2 Package Developers
}
\keyword{clustering}
\keyword{GMM}
\keyword{kmeans}
\keyword{machine learning}
