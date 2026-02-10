\name{ApplyPCA}
\alias{ApplyPCA}
\title{Apply Principal Component Analysis to MicroFaceV2 Object}
\description{
Performs PCA on the assay matrix of a MicroFaceV2 object. Computes principal components
and stores them in the object for downstream analysis. Automatically handles NA and
infinite values by either removing or imputing them.
}
\usage{
ApplyPCA(microface_obj,
         n_pcs = 50,
         features = NULL,
         center = TRUE,
         scale = TRUE,
         na.action = "omit",
         remove_infinite = TRUE,
         verbose = TRUE)
}
\arguments{
\item{microface_obj}{A MicroFaceV2 object created by \code{ProcessCellprofilerData}}

\item{n_pcs}{Number of principal components to compute. Default: 50}

\item{features}{Features to use for PCA. Can be:
  \itemize{
    \item{Character vector of specific feature names}
    \item{NULL to use all numeric features in assay matrix (default)}
    \item{"computed" to use only computed features}
    \item{"original" to use only original (non-computed) features}
  }
}

\item{center}{Logical. Center the data? Default: TRUE (recommended)}

\item{scale}{Logical. Scale the data? Default: TRUE (recommended)}

\item{na.action}{How to handle NA values. Options:
  \itemize{
    \item{"omit": Remove cells with any NA values (default)}
    \item{"impute": Impute NA values with column median}
    \item{"fail": Throw an error if NAs are present}
  }
}

\item{remove_infinite}{Logical. Remove infinite values? Default: TRUE}

\item{verbose}{Logical. Print progress messages? Default: TRUE}
}
\value{
Updated MicroFaceV2 object with PCA results stored in \code{$reductions$pca}
}
\details{
This function performs principal component analysis on the scaled assay matrix of a
MicroFaceV2 object. It includes robust error handling for data quality issues:

\strong{Data Cleaning:}
\itemize{
  \item{Automatic detection and handling of NA values based on \code{na.action}}
  \item{Removal of infinite values when \code{remove_infinite = TRUE}}
  \item{Removal of zero-variance features}
  \item{Automatic adjustment of \code{n_pcs} based on data dimensions}
}

\strong{Output Structure:}
PCA results are stored in \code{microface_obj$reductions$pca} as a list containing:
\itemize{
  \item{\code{embeddings}: Cell coordinates in PCA space (data.frame)}
  \item{\code{loadings}: Feature loadings for each PC (data.frame)}
  \item{\code{variance_explained}: Variance explained by each PC (vector)}
  \item{\code{cumulative_variance}: Cumulative variance explained (vector)}
  \item{\code{parameters}: Parameters used for PCA}
  \item{\code{quality_control}: QC information about data cleaning}
}

\strong{Performance Tips:}
\itemize{
  \item{Use \code{CheckPCAQuality()} first to diagnose data issues}
  \item{Use \code{na.action = "impute"} for small datasets with few NAs}
  \item{Use \code{na.action = "omit"} for large datasets where losing some cells is acceptable}
  \item{Set \code{verbose = FALSE} in scripts for cleaner output}
}
}
\examples{
\dontrun{
# Basic PCA
microglia <- ApplyPCA(microglia)

# PCA with specific number of components
microglia <- ApplyPCA(microglia, n_pcs = 30)

# PCA using only computed features
microglia <- ApplyPCA(microglia, features = "computed")

# PCA with NA imputation
microglia <- ApplyPCA(microglia, na.action = "impute")

# Access PCA results
pca_results <- microglia$reductions$pca
head(pca_results$embeddings)  # Cell embeddings
head(pca_results$loadings)    # Feature loadings
pca_results$variance_explained  # Variance per PC
}
}
\seealso{
\code{\link{CheckPCAQuality}}, \code{\link{CleanAssayMatrix}},
\code{\link{ApplyUMAP}}, \code{\link{ApplyTSNE}},
\code{\link{GetReductions}}, \code{\link{PlotReductions}}
}
\author{
MicroFaceV2 Package Developers
}
