\name{CheckPCAQuality}
\alias{CheckPCAQuality}
\title{Check Data Quality Before PCA}
\description{
Diagnostic function to check for data quality issues that might affect PCA
performance. Identifies NA values, infinite values, and zero-variance features.
}
\usage{
CheckPCAQuality(microface_obj, features = NULL, plot = TRUE)
}
\arguments{
\item{microface_obj}{A MicroFaceV2 object}

\item{features}{Features to check. NULL checks all features.}

\item{plot}{Logical. Create diagnostic plots? Default: TRUE}
}
\value{
List with quality metrics including:
\itemize{
  \item{n_cells: Number of cells}
  \item{n_features: Number of features}
  \item{na_count: Number of NA values}
  \item{infinite_count: Number of infinite values}
  \item{zero_variance_features: Names of features with zero variance}
  \item{feature_means: Mean of each feature}
  \item{feature_sds: Standard deviation of each feature}
  \item{feature_ranges: Range of each feature}
}
}
\details{
This function provides a comprehensive assessment of data quality before
running PCA. It helps identify potential issues that could cause PCA to fail
or produce unreliable results.

\strong{Checks Performed:}
\itemize{
  \item{Counts NA values and calculates percentage of data affected}
  \item{Identifies infinite values (Inf, -Inf)}
  \item{Finds features with zero or near-zero variance}
  \item{Calculates basic statistics for each feature}
}

\strong{Diagnostic Plots (when \code{plot = TRUE}):}
\itemize{
  \item{NA Distribution: Bar plot showing NA counts per feature}
  \item{Feature Variance: Bar plot showing variance of each feature}
  \item{Correlation Heatmap: If ≤30 features, shows feature correlations}
}

\strong{When to Use:}
\itemize{
  \item{Before running \code{ApplyPCA()} to diagnose potential issues}
  \item{When PCA fails with errors about NA or infinite values}
  \item{To identify problematic features that should be removed}
  \item{To understand the distribution and variance of your features}
}

\strong{Interpreting Results:}
\itemize{
  \item{\strong{High NA counts}: Consider using \code{na.action = "impute"}
        or removing features with many NAs}
  \item{\strong{Infinite values}: Use \code{remove_infinite = TRUE} in \code{ApplyPCA()}}
  \item{\strong{Zero-variance features}: These should be removed as they
        contribute no information to PCA}
  \item{\strong{Low variance features}: May be less informative for PCA}
}
}
\examples{
\dontrun{
# Check data quality
qc <- CheckPCAQuality(microglia)

# Check specific features
qc <- CheckPCAQuality(microglia, features = c("Area_cell", "RI"))

# Check without plots
qc <- CheckPCAQuality(microglia, plot = FALSE)

# Use results to make decisions
if (qc$na_count > 0) {
  message("Data contains NA values. Consider using na.action = 'impute'")
}
if (length(qc$zero_variance_features) > 0) {
  message("Removing zero-variance features: ",
          paste(qc$zero_variance_features, collapse = ", "))
}
}
}
\seealso{
\code{\link{ApplyPCA}}, \code{\link{CleanAssayMatrix}},
\code{\link{GetReductions}}
}
\author{
MicroFaceV2 Package Developers
}
