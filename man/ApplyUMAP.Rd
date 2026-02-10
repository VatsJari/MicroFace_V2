\name{ApplyUMAP}
\alias{ApplyUMAP}
\title{Apply UMAP Dimensionality Reduction to MicroFaceV2 Object}
\description{
Performs UMAP (Uniform Manifold Approximation and Projection) on a MicroFaceV2 object.
Can run UMAP on PCA embeddings or directly on features.
}
\usage{
ApplyUMAP(microface_obj,
          reduction = "pca",
          n_neighbors = 30,
          n_components = 2,
          min_dist = 0.3,
          metric = "euclidean",
          spread = 1.0,
          seed = 42,
          verbose = TRUE)
}
\arguments{
\item{microface_obj}{A MicroFaceV2 object}

\item{reduction}{Which reduction to use as input. Options:
  \itemize{
    \item{"pca": Use PCA embeddings (default)}
    \item{"features": Use the scaled assay matrix directly}
  }
}

\item{n_neighbors}{Size of local neighborhood for UMAP. Default: 30}

\item{n_components}{Number of UMAP dimensions to compute. Default: 2}

\item{min_dist}{Minimum distance between points in low-dimensional space.
  Smaller values result in more clustered embeddings. Default: 0.3}

\item{metric}{Distance metric to use. Default: "euclidean"}

\item{spread}{Effective scale of embedded points. Default: 1.0}

\item{seed}{Random seed for reproducibility. Default: 42}

\item{verbose}{Logical. Print progress messages? Default: TRUE}
}
\value{
Updated MicroFaceV2 object with UMAP results stored in \code{$reductions$umap}
}
\details{
This function performs UMAP dimensionality reduction, which is particularly effective
for visualizing high-dimensional data in 2D or 3D space.

\strong{Input Options:}
\itemize{
  \item{\code{reduction = "pca"} (recommended): Uses PCA embeddings as input.
        This is faster and often produces better results than using raw features.}
  \item{\code{reduction = "features"}: Uses the scaled assay matrix directly.
        Use this when you want to bypass PCA.}
}

\strong{Key Parameters:}
\itemize{
  \item{\code{n_neighbors}: Controls local vs. global structure. Smaller values
        emphasize local structure; larger values preserve more global structure.}
  \item{\code{min_dist}: Controls how tightly points are packed. Lower values
        (0-0.1) create tight clusters; higher values (0.5-1.0) produce more
        spread-out embeddings.}
  \item{\code{n_components}: Set to 2 for standard 2D plots, or 3 for 3D visualization.}
}

\strong{Output Structure:}
UMAP results are stored in \code{microface_obj$reductions$umap} as a list containing:
\itemize{
  \item{\code{embeddings}: Cell coordinates in UMAP space (data.frame)}
  \item{\code{parameters}: Parameters used for UMAP}
  \item{\code{model}: The full UMAP model object for advanced use}
}

\strong{Reproducibility:}
The function sets a random seed (\code{seed = 42}) for reproducible results.
Change this value if you want different random embeddings.

\strong{Dependencies:}
Requires the \code{uwot} package. The function will automatically check for it.
}
\examples{
\dontrun{
# UMAP on PCA (recommended)
microglia <- ApplyPCA(microglia)
microglia <- ApplyUMAP(microglia)

# UMAP directly on features (no PCA)
microglia <- ApplyUMAP(microglia, reduction = "features")

# Custom UMAP parameters
microglia <- ApplyUMAP(microglia,
                       n_neighbors = 15,
                       min_dist = 0.1,
                       n_components = 3)

# Access UMAP results
umap_results <- microglia$reductions$umap
head(umap_results$embeddings)
}
}
\seealso{
\code{\link{ApplyPCA}}, \code{\link{ApplyTSNE}},
\code{\link{GetReductions}}, \code{\link{PlotReductions}}
}
\author{
MicroFaceV2 Package Developers
}
