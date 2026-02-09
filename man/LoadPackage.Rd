\name{LoadPackages}
\alias{LoadPackages}
\alias{LoadDefaultPackages}
\title{LoadPackages}
\description{
A robust package manager for R that handles CRAN, Bioconductor, and GitHub packages with comprehensive error handling and logging. Provides functions to install, update, and load packages with detailed feedback.
}
\usage{
LoadPackages(
  cran_packages = NULL,
  bioc_packages = NULL,
  github_packages = NULL,
  load_packages = TRUE,
  update_packages = FALSE,
  verbose = TRUE,
  install_only = FALSE,
  force_install = FALSE
)

LoadDefaultPackages(..., verbose = TRUE)
}
\arguments{
\item{cran_packages}{Character vector of CRAN package names. Default is NULL (uses comprehensive default set).}
\item{bioc_packages}{Character vector of Bioconductor package names. Default is NULL (uses default set).}
\item{github_packages}{Character vector of GitHub packages in "username/repo" format. Default is NULL.}
\item{load_packages}{Logical. Should packages be loaded after installation? Default is TRUE.}
\item{update_packages}{Logical. Should packages be updated if older versions exist? Default is FALSE.}
\item{verbose}{Logical. Should messages be printed? Default is TRUE.}
\item{install_only}{Logical. Install packages without loading them. Default is FALSE.}
\item{force_install}{Logical. Force reinstallation of packages even if they exist. Default is FALSE.}
\item{...}{Additional arguments passed to \code{LoadPackages}.}
}
\value{
An invisible list containing:
\itemize{
  \item{cran_installed}{Character vector of newly installed CRAN packages}
  \item{cran_failed}{Character vector of failed CRAN installations}
  \item{bioc_installed}{Character vector of newly installed Bioconductor packages}
  \item{bioc_failed}{Character vector of failed Bioconductor installations}
  \item{github_installed}{Character vector of newly installed GitHub packages}
  \item{github_failed}{Character vector of failed GitHub installations}
  \item{loaded}{Character vector of successfully loaded packages}
  \item{load_failed}{Character vector of packages that failed to load}
  \item{all_packages}{Character vector of all packages processed}
  \item{status}{Overall status: "success", "partial", or "failed"}
  \item{start_time}{Start time of the operation}
  \item{end_time}{End time of the operation}
  \item{duration}{Duration in seconds}
  \item{session_info}{Session information at time of execution}
}
}
\details{
The function includes comprehensive error handling that continues processing even if individual packages fail. It validates installations before attempting to load packages and provides detailed feedback on successes and failures.

Default packages include comprehensive sets for CRAN and Bioconductor packages commonly used in data analysis, visualization, and bioinformatics workflows.
}
\examples{
\dontrun{
# Basic usage with default packages
result <- LoadPackages()

# Custom packages with detailed output
result <- LoadPackages(
  cran_packages = c("dplyr", "ggplot2", "tidyr"),
  bioc_packages = c("Biobase"),
  github_packages = c("hrbrmstr/streamgraph"),
  verbose = TRUE
)

# Install only (don't load)
LoadPackages(load_packages = FALSE)

# Update existing packages
LoadPackages(update_packages = TRUE)

# Check installation results
if (length(result$cran_failed) > 0) {
  warning("Some CRAN packages failed to install")
}

# Use the convenience function
LoadDefaultPackages(verbose = TRUE)
}
}
\seealso{
\code{\link[utils]{install.packages}}, \code{\link[BiocManager]{install}},
\code{\link[remotes]{install_github}}
}
\author{
Your Name <your.email@example.com>
}
