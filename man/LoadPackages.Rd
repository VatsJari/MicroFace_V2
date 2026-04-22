\name{LoadPackages}
\alias{LoadPackages}
\title{Load All Packages with Installation Option}
\description{
Load all required packages for MicroFaceV2, with option to automatically install
missing packages. This is slower than \code{\link{QuickLoad}} but ensures all
dependencies are available.
}
\usage{
LoadPackages(install_missing = FALSE, include_optional = FALSE)
}
\arguments{
\item{install_missing}{Logical. Automatically install missing packages?
  Default: FALSE}

\item{include_optional}{Logical. Also load optional packages?
  Default: FALSE}
}
\value{
Invisibly returns TRUE if all required packages loaded successfully
}
\details{
\strong{Package Categories:}

\strong{Essential Packages (always required):}
\itemize{
  \item{ggplot2 - All visualizations}
  \item{mclust - GMM clustering}
  \item{uwot - UMAP dimensionality reduction}
  \item{Rtsne - t-SNE dimensionality reduction}
  \item{readr - Data loading}
}

\strong{Visualization Helpers (recommended):}
\itemize{
  \item{ggrepel - Label repel}
  \item{patchwork - Multi-panel plots}
  \item{RColorBrewer - Color palettes}
  \item{viridisLite - Viridis scales}
}

\strong{Optional Packages (advanced features):}
\itemize{
  \item{dplyr, tidyr, rstatix - Enrichment analysis}
  \item{kernlab, RANN, irlba, Matrix - Spectral clustering}
  \item{cluster - Clustering quality metrics}
}

When \code{install_missing = TRUE}, missing packages will be automatically
installed from CRAN. This may take some time for first-time users.
}
\examples{
\dontrun{
# Load essential packages, prompt to install missing ones
LoadPackages()

# Auto-install missing packages
LoadPackages(install_missing = TRUE)

# Load all packages including optional ones
LoadPackages(include_optional = TRUE, install_missing = TRUE)

# After loading, all MicroFaceV2 features are available
library(MicroFaceV2)
LoadPackages()
microglia <- ProcessCellprofilerData("soma.txt", "cell.txt")
microglia <- ClusterCells(microglia, method = "spectral")  # Requires optional packages
}
}
\seealso{
\code{\link{QuickLoad}} for faster loading of essential packages only
}
\author{
MicroFaceV2 Package Developers
}
\keyword{utilities}
\keyword{package}
