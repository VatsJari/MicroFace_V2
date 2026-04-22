\name{QuickLoad}
\alias{QuickLoad}
\title{Quick Load of Required Packages for MicroFaceV2}
\description{
Fast loading of all packages required for MicroFaceV2 analysis.
This function loads only the essential packages needed for the main workflow.
For optional features (spectral clustering, advanced statistics), packages
will be loaded automatically when needed.
}
\usage{
QuickLoad(include_optional = FALSE)
}
\arguments{
\item{include_optional}{Logical. Also load optional packages for advanced features?
  Default: FALSE (loads only essential packages for speed)}
}
\value{
Invisibly returns TRUE if all packages loaded successfully
}
\details{
\strong{Essential Packages (always loaded):}
\itemize{
  \item{ggplot2: All visualizations}
  \item{mclust: GMM clustering}
  \item{uwot: UMAP dimensionality reduction}
  \item{Rtsne: t-SNE dimensionality reduction}
  \item{readr: Data loading from CellProfiler files}
}

\strong{Visualization Helpers (loaded if available):}
\itemize{
  \item{ggrepel: Label repel for cluster centroids}
  \item{patchwork: Multi-panel plot combination}
  \item{RColorBrewer: Color palettes}
  \item{viridisLite: Viridis color scales}
}

\strong{Optional Packages (loaded only when include_optional = TRUE):}
\itemize{
  \item{dplyr: Data manipulation for enrichment analysis}
  \item{tidyr: Data reshaping for enrichment analysis}
  \item{rstatix: Statistical tests and effect sizes}
  \item{kernlab: Kernel methods for spectral clustering}
  \item{RANN: Fast nearest neighbors for spectral clustering}
  \item{irlba: Fast eigen decomposition for spectral clustering}
  \item{Matrix: Sparse matrices for spectral clustering}
  \item{cluster: Clustering metrics for quality control}
}

The function provides a summary of which packages were successfully loaded
and warns about missing essential packages.
}
\examples{
\dontrun{
# Load essential packages only (recommended for most users)
QuickLoad()

# Load all packages including optional ones for advanced features
QuickLoad(include_optional = TRUE)

# After loading, you can use all MicroFaceV2 functions
library(MicroFaceV2)
QuickLoad()
microglia <- ProcessCellprofilerData("soma.txt", "cell.txt")
}
}
\seealso{
\code{\link{LoadPackages}} for loading with automatic installation option
}
\author{
MicroFaceV2 Package Developers
}
\keyword{utilities}
\keyword{package}
