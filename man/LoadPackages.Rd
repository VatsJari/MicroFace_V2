\name{LoadPackages}
\alias{LoadPackages}
\alias{LoadDefaultPackages}
\title{Load and Install Required Packages}
\description{
A comprehensive package manager that installs and loads CRAN, Bioconductor,
and GitHub packages with detailed error handling and logging.
}
\usage{
LoadPackages(cran_packages = NULL, bioc_packages = NULL,
             github_packages = NULL, load_packages = TRUE,
             update_packages = FALSE, verbose = TRUE,
             install_only = FALSE, force_install = FALSE)

LoadDefaultPackages(..., verbose = TRUE)
}
\arguments{
\item{cran_packages}{Character vector of CRAN package names}
\item{bioc_packages}{Character vector of Bioconductor package names}
\item{github_packages}{Character vector of GitHub packages in "username/repo" format}
\item{load_packages}{Logical. Should packages be loaded after installation?}
\item{update_packages}{Logical. Should packages be updated?}
\item{verbose}{Logical. Should messages be printed?}
\item{install_only}{Logical. Install packages without loading them?}
\item{force_install}{Logical. Force reinstallation of packages?}
\item{...}{Additional arguments passed to LoadPackages}
}
\value{
Invisible list containing installation status and loaded packages
}
\details{
The function checks for required packages, installs them if missing, and loads them
into the R session. It supports CRAN, Bioconductor, and GitHub packages with
comprehensive error handling.
}
\examples{
\dontrun{
# Basic usage
result <- LoadPackages()

# Custom packages
result <- LoadPackages(
  cran_packages = c("dplyr", "ggplot2"),
  bioc_packages = c("Biobase"),
  github_packages = c("hrbrmstr/streamgraph")
)

# Install only
LoadPackages(load_packages = FALSE)
}
}
\seealso{
\code{\link[utils]{install.packages}}, \code{\link[BiocManager]{install}}
}
\author{
MicroFaceV2 Package Developers
}
