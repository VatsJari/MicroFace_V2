\name{GetPCAData}
\alias{GetPCAData}
\title{Extract PCA-ready Data from MicroFaceV2 Object}
\description{
Extracts a data frame suitable for principal component analysis (PCA) from a
MicroFaceV2 object. Combines the scaled assay matrix with selected metadata
columns, placing metadata columns first for easy visualization and interpretation.
}
\usage{
GetPCAData(
  microface_obj,
  include_metadata = TRUE,
  include_coordinates = TRUE,
  include_computed = TRUE,
  scale_data = FALSE
)
}
\arguments{
\item{microface_obj}{A MicroFaceV2 object created by \code{\link{ProcessCellprofilerData}}}

\item{include_metadata}{Logical. Include metadata columns in the output?
  Default: TRUE. Metadata columns are placed first in the output data frame.}

\item{include_coordinates}{Logical. Include spatial coordinate columns when
  \code{include_metadata = TRUE}? Default: TRUE}

\item{include_computed}{Logical. Include computed features (RI, ratios, etc.)
  in the output? Default: TRUE}

\item{scale_data}{Logical. Scale numeric data? Default: FALSE. The assay matrix
  is already scaled, so this only affects computed features if included.}
}
\value{
A data frame ready for PCA analysis. The structure is:
\itemize{
  \item{If \code{include_metadata = TRUE}: Metadata columns first, then assay
        data, then computed features}
  \item{Character and factor metadata columns come before numeric metadata}
  \item{Assay data is already scaled (centered and unit variance)}
  \item{Computed features are scaled only if \code{scale_data = TRUE}}
}
}
\details{
This function prepares data from a MicroFaceV2 object for dimensionality
reduction techniques like PCA. It provides flexibility in what data to include.

\strong{Output Structure:}
The output data frame has the following column order:
\enumerate{
  \item{Character/factor metadata columns (if \code{include_metadata = TRUE})}
  \item{Numeric metadata columns (if \code{include_metadata = TRUE} and
        \code{include_coordinates = TRUE})}
  \item{Assay matrix columns (scaled numeric features)}
  \item{Computed features (if \code{include_computed = TRUE})}
}

\strong{Metadata Handling:}
When \code{include_metadata = TRUE}, all metadata columns are included by default.
Set \code{include_coordinates = FALSE} to exclude spatial coordinates (Center_X,
Center_Y, etc.) from the output.

\strong{Data Scaling:}
The assay matrix in the MicroFaceV2 object is already scaled (centered and
with unit variance). Computed features are not scaled by default. Set
\code{scale_data = TRUE} to scale computed features as well.

\strong{Usage with PCA:}
The output is designed to work seamlessly with R's \code{prcomp} function:
\preformatted{
pca_data <- GetPCAData(microglia)
pca_result <- prcomp(pca_data[, sapply(pca_data, is.numeric)], scale. = FALSE)

# Note: Use scale. = FALSE because the numeric data is already scaled.
}
}
\examples{
\dontrun{
# Create a MicroFaceV2 object
microglia <- ProcessCellprofilerData(
  soma_file = "soma.txt",
  cell_file = "cell.txt"
)

# Example 1: Get complete PCA data with all metadata first
pca_data_full <- GetPCAData(microglia)
cat("Full PCA data dimensions:", dim(pca_data_full), "\n")
cat("Column types:\n")
print(table(sapply(pca_data_full, class)))

# Example 2: Get only numeric features for PCA (no metadata)
pca_data_features <- GetPCAData(
  microglia,
  include_metadata = FALSE,
  include_computed = TRUE
)
cat("Features-only PCA data dimensions:", dim(pca_data_features), "\n")

# Example 3: Get data without spatial coordinates
pca_data_no_coords <- GetPCAData(
  microglia,
  include_metadata = TRUE,
  include_coordinates = FALSE
)
cat("No coordinates: Center columns should be absent\n")
print(grep("Center", colnames(pca_data_no_coords), value = TRUE))

# Example 4: Get data with scaled computed features
pca_data_scaled <- GetPCAData(
  microglia,
  include_metadata = TRUE,
  include_computed = TRUE,
  scale_data = TRUE
)

# Perform PCA on different data configurations
pca_full <- prcomp(pca_data_full[, sapply(pca_data_full, is.numeric)],
                   scale. = FALSE)
pca_features <- prcomp(pca_data_features, scale. = FALSE)

# Compare variance explained
cat("Variance explained by first 5 PCs (full data):\n")
print(summary(pca_full)$importance[, 1:5])

cat("Variance explained by first 5 PCs (features only):\n")
print(summary(pca_features)$importance[, 1:5])

# Use metadata for coloring PCA plots
if ("Condition" \%in\% colnames(pca_data_full)) {
  pca_df <- data.frame(
    PC1 = pca_full$x[, 1],
    PC2 = pca_full$x[, 2],
    Condition = pca_data_full$Condition
  )

  ggplot2::ggplot(pca_df, ggplot2::aes(x = PC1, y = PC2, color = Condition)) +
    ggplot2::geom_point() +
    ggplot2::theme_minimal() +
    ggplot2::ggtitle("PCA of Microglia Morphology")
}
}
}
\seealso{
\code{\link{ProcessCellprofilerData}} for creating the object,
\code{\link{AddMetaData}} for adding metadata to color PCA plots,
\code{\link{ApplyPCA}} for applying PCA to the object,
\code{\link[stats]{prcomp}} for the underlying PCA function
}
\author{
MicroFaceV2 Package Developers
}
\keyword{utilities}
\keyword{manipulation}
