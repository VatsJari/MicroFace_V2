\name{CleanAssayMatrix}
\alias{CleanAssayMatrix}
\title{Clean Assay Matrix}
\description{
Clean the assay matrix by removing or imputing problematic values. Useful as a
preprocessing step before PCA or other analyses.
}
\usage{
CleanAssayMatrix(microface_obj,
                 remove_na = TRUE,
                 impute_na = FALSE,
                 remove_infinite = TRUE,
                 remove_zero_var = TRUE,
                 verbose = TRUE)
}
\arguments{
\item{microface_obj}{A MicroFaceV2 object}

\item{remove_na}{Logical. Remove cells with NA values? Default: TRUE}

\item{impute_na}{Logical. Impute NA values with median? Default: FALSE}

\item{remove_infinite}{Logical. Remove infinite values? Default: TRUE}

\item{remove_zero_var}{Logical. Remove zero-variance features? Default: TRUE}

\item{verbose}{Logical. Print progress messages? Default: TRUE}
}
\value{
Updated MicroFaceV2 object with cleaned assay matrix
}
\details{
This function provides flexible options for cleaning the assay matrix before
dimensionality reduction or other analyses. It can handle multiple data quality
issues in a single step.

\strong{Cleaning Options:}
\itemize{
  \item{\code{remove_na = TRUE}: Removes entire rows (cells) with any NA values}
  \item{\code{impute_na = TRUE}: Imputes NA values with the column median}
  \item{\code{remove_infinite = TRUE}: Converts infinite values to NA, then
        handles them according to NA settings}
  \item{\code{remove_zero_var = TRUE}: Removes features with zero variance}
}

\strong{Cleaning Strategy:}
The function applies cleaning steps in this order:
\enumerate{
  \item{Convert infinite values to NA (if \code{remove_infinite = TRUE})}
  \item{Remove cells with NA values (if \code{remove_na = TRUE})}
  \item{Impute remaining NA values (if \code{impute_na = TRUE})}
  \item{Remove zero-variance features (if \code{remove_zero_var = TRUE})}
}

\strong{Data Alignment:}
When cells are removed, the function also subsets:
\itemize{
  \item{Metadata rows}
  \item{Computed features}
  \item{Feature data}
}
This ensures all components of the MicroFaceV2 object remain synchronized.

\strong{When to Use:}
\itemize{
  \item{Before running PCA to ensure clean data}
  \item{When \code{ApplyPCA()} fails due to data quality issues}
  \item{To prepare data for other analyses that require complete cases}
  \item{As part of a standard preprocessing pipeline}
}

\strong{Performance Notes:}
\itemize{
  \item{Cleaning information is stored in \code{microface_obj$object$assay_cleaning}}
  \item{Original dimensions are preserved for reference}
  \item{The function reports how many cells/features were removed}
}
}
\examples{
\dontrun{
# Clean data (remove NAs and infinite values)
microglia <- CleanAssayMatrix(microglia)

# Clean with imputation instead of removal
microglia <- CleanAssayMatrix(microglia,
                              remove_na = FALSE,
                              impute_na = TRUE)

# Clean but keep zero-variance features
microglia <- CleanAssayMatrix(microglia,
                              remove_zero_var = FALSE)

# Check cleaning results
cleaning_info <- microglia$object$assay_cleaning
print(paste("Removed", cleaning_info$cells_removed, "cells"))
print(paste("Removed", cleaning_info$features_removed, "features"))
}
}
\seealso{
\code{\link{CheckPCAQuality}}, \code{\link{ApplyPCA}},
\code{\link{GetReductions}}
}
\author{
MicroFaceV2 Package Developers
}
