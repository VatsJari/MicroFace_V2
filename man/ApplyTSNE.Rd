\name{ApplyTSNE}
\alias{ApplyTSNE}
\title{Apply t-SNE Dimensionality Reduction to MicroFaceV2 Object}
\description{
Performs t-Distributed Stochastic Neighbor Embedding (t-SNE) on a MicroFaceV2 object.
Can run t-SNE on PCA embeddings or directly on features.
}
\usage{
ApplyTSNE(microface_obj,
          reduction = "pca",
          perplexity = 30,
          n_components = 2,
          max_iter = 1000,
          theta = 0.5,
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

\item{perplexity}{Perplexity parameter (typically 5-50). Default: 30}

\item{n_components}{Number of t-SNE dimensions to compute. Default: 2}

\item{max_iter}{Maximum number of iterations. Default: 1000}

\item{theta}{Speed/accuracy trade-off (0 = exact, higher = faster). Default: 0.5}

\item{seed}{Random seed for reproducibility. Default: 42}

\item{verbose}{Logical. Print progress messages? Default: TRUE}
}
\value{
Updated MicroFaceV2 object with t-SNE results stored in \code{$reductions$tsne}
}
\details{
This function performs t-SNE dimensionality reduction, which is effective for
visualizing high-dimensional data by preserving local structure.

\strong{Input Options:}
\itemize{
  \item{\code{reduction = "pca"} (recommended): Uses PCA embeddings as input.
        This reduces noise and computation time.}
  \item{\code{reduction = "features"}: Uses the scaled assay matrix directly.}
}

\strong{Key Parameters:}
\itemize{
  \item{\code{perplexity}: Balances attention between local and global structure.
        Typical values are between 5 and 50. The function automatically adjusts
        if the value is too high for the number of cells.}
  \item{\code{max_iter}: Number of optimization iterations. Increase for
        more stable results (e.g., 2000-5000).}
  \item{\code{theta}: Barnes-Hut approximation parameter. Higher values are
        faster but less accurate. Use 0 for exact t-SNE (slow for >1000 cells).}
  \item{\code{n_components}: Set to 2 for standard 2D plots, or 3 for 3D visualization.}
}

\strong{Output Structure:}
t-SNE results are stored in \code{microface_obj$reductions$tsne} as a list containing:
\itemize{
  \item{\code{embeddings}: Cell coordinates in t-SNE space (data.frame)}
  \item{\code{parameters}: Parameters used for t-SNE}
  \item{\code{model}: The full t-SNE model object for advanced use}
}

\strong{Performance Notes:}
\itemize{
  \item{t-SNE is computationally intensive and may be slow for large datasets (>10,000 cells)}
  \item{Results are stochastic - different runs may produce different embeddings}
  \item{The function sets a random seed for reproducibility}
}

\strong{Dependencies:}
Requires the \code{Rtsne} package. The function will automatically check for it.
}
\examples{
\dontrun{
# t-SNE on PCA (recommended)
microglia <- ApplyPCA(microglia)
microglia <- ApplyTSNE(microglia)

# t-SNE directly on features
microglia <- ApplyTSNE(microglia, reduction = "features")

# Custom t-SNE parameters
microglia <- ApplyTSNE(microglia,
                       perplexity = 20,
                       max_iter = 2000,
                       n_components = 3)

# Access t-SNE results
tsne_results <- microglia$reductions$tsne
head(tsne_results$embeddings)
}
}
\seealso{
\code{\link{ApplyPCA}}, \code{\link{ApplyUMAP}},
\code{\link{GetReductions}}, \code{\link{PlotReductions}}
}
\author{
MicroFaceV2 Package Developers
}
