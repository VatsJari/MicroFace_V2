\name{LoadDefaultPackages}
\alias{LoadDefaultPackages}
\title{Load Default Packages with Sensible Defaults}
\description{
Convenience function to load the default package set with optimized defaults.
This is equivalent to calling \code{LoadPackages()} with \code{verbose = TRUE}
and is designed for the most common use case: loading the comprehensive default
package set for MicroFaceV2 analysis workflows.
}
\usage{
LoadDefaultPackages(..., verbose = TRUE)
}
\arguments{
\item{...}{Additional arguments passed to \code{\link{LoadPackages}}. Can be
used to override defaults or add custom packages.}

\item{verbose}{Logical. Should progress messages be printed? Default: TRUE.
This overrides any \code{verbose} setting in \code{...} arguments.}
}
\value{
Invisible list containing the same structure as \code{\link{LoadPackages}}.
}
\details{
This function provides a simplified interface for loading the default
MicroFaceV2 package set. It's designed for users who want the standard
analysis environment without customizing package lists.

\strong{Default Behavior:}
\begin{itemize}
  \item{Loads 72 CRAN packages covering data manipulation, visualization,
        statistical analysis, and bioinformatics}
  \item{Loads 4 Bioconductor packages commonly used in omics analysis}
  \item{Uses \code{verbose = TRUE} to show progress and summary}
  \item{Uses normal mode (\code{load_only = FALSE}) to ensure all packages
        are installed}
\end{itemize}

\strong{Default Package Categories:}
The comprehensive default set includes packages for:
\itemize{
  \item{\strong{Data Manipulation}: dplyr, tidyr, readr, tidyverse}
  \item{\strong{Visualization}: ggplot2, patchwork, ggforce, viridis}
  \item{\strong{Statistics}: tidymodels, recipes, factoextra, cluster}
  \item{\strong{Bioinformatics}: Seurat, phateR, destiny, uwot}
  \item{\strong{Dimensionality Reduction}: umap, Rmagic, diffusionMap}
  \item{\strong{Clustering}: mclust, dbscan, clusterSim}
  \item{\strong{Utilities}: parallel, reshape2, scales, moments}
}

\strong{Customization:}
While designed for default usage, the function accepts all arguments of
\code{LoadPackages} for customization:
\begin{itemize}
  \item{Add custom packages via \code{cran_packages}, \code{bioc_packages},
        or \code{github_packages}}
  \item{Switch to load-only mode via \code{load_only = TRUE}}
  \item{Update packages via \code{update_packages = TRUE}}
  \item{Force reinstallation via \code{force_install = TRUE}}
\end{itemize}
}
\examples{
\dontrun{
# 1. Basic usage - load default packages
LoadDefaultPackages()

# 2. Load defaults with additional packages
LoadDefaultPackages(
  cran_packages = c("my_custom_package"),
  github_packages = c("username/coolpackage")
)

# 3. Load defaults in fast mode
LoadDefaultPackages(load_only = TRUE)

# 4. Load defaults and update existing packages
LoadDefaultPackages(update_packages = TRUE)

# 5. Load defaults silently
LoadDefaultPackages(verbose = FALSE)

# 6. Compare with base LoadPackages
# These are equivalent:
LoadDefaultPackages()
LoadPackages(verbose = TRUE)

# 7. Customize default behavior
LoadDefaultPackages(
  cran_packages = NULL,  # Keep defaults
  bioc_packages = c("Biobase", "limma"),  # Replace Bioconductor defaults
  load_only = TRUE  # Fast mode
)
}
}
\seealso{
\code{\link{LoadPackages}} for full control over package management,
\code{\link{QuickLoad}} for fast loading of already-installed packages,
\code{\link{ProcessCPDataMergeCol}} for the main data processing function
}
\author{
MicroFaceV2 Package Developers
}
