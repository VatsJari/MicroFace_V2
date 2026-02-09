\name{AddMetaData}
\alias{AddMetaData}
\title{Add Metadata to MicroFaceV2 Object}
\description{
Flexible function to add metadata to an existing MicroFaceV2 object.
Supports multiple input formats: moving existing columns from data to metadata,
adding new metadata from data frames or files, and merging by common columns.
}
\usage{
AddMetaData(microface_obj, metadata, by = NULL, verbose = TRUE)
}
\arguments{
\item{microface_obj}{A MicroFaceV2 object created by \code{process_cellprofiler_data}}
\item{metadata}{Data to add as metadata. Can be one of:
  \itemize{
    \item{Character vector: Names of existing columns in \code{object$data} to move to metadata}
    \item{Data frame or list: New metadata to add (must have same row count or merge column)}
    \item{Character string: Path to a tab-delimited file containing metadata}
  }}
\item{by}{Optional character. Column name to merge by when adding new metadata.
          If NULL and metadata is a data frame with matching row count, assumes
          row order matches. If metadata is column names, this parameter is ignored.}
\item{verbose}{Logical. Print messages about the operation? Default: TRUE}
}
\value{
Updated MicroFaceV2 object with added metadata. The metadata is added to
\code{object$metadata} and any moved columns are removed from \code{object$data}.
}
\details{
This function provides three main ways to manage metadata:

\strong{1. Move existing columns from data to metadata:}
When \code{metadata} is a character vector of column names from \code{object$data},
those columns are moved from the feature data to the metadata. This is useful
for reclassifying certain measurements as sample annotations.

\strong{2. Add new metadata from a data frame or list:}
When \code{metadata} is a data frame or list, the new columns are added to
the metadata. If \code{by} is specified, the metadata is merged by that column.
If \code{by} is NULL and the row counts match, the data is combined by row order.

\strong{3. Add metadata from a file:}
When \code{metadata} is a file path, the file is read (tab-delimited format)
and the data is added as metadata, with optional merging by the \code{by} column.

\strong{Important notes:}
\itemize{
  \item{When moving columns, they are removed from \code{object$data} and
        added to \code{object$metadata}}
  \item{When adding new metadata, only \code{object$metadata} is modified}
  \item{The assay matrix is updated automatically when columns are moved}
  \item{If merging by a column, both the object metadata and new metadata
        must contain that column}
}
}
\examples{
\dontrun{
# First create a MicroFaceV2 object
microglia <- process_cellprofiler_data(
  soma_file = "soma.txt",
  cell_file = "cell.txt"
)

# Example 1: Move existing columns from data to metadata
# Useful for reclassifying certain measurements as sample annotations
microglia <- AddMetaData(microglia, c("Area_cell", "Perimeter_cell"))
cat("Area_cell and Perimeter_cell are now in metadata, not feature data\n")

# Example 2: Add new metadata from a data frame with matching row order
sample_conditions <- data.frame(
  Condition = rep(c("Control", "Treatment"), length.out = nrow(microglia$object$metadata)),
  Batch = "Batch1"
)
microglia <- AddMetaData(microglia, sample_conditions)
cat("Added Condition and Batch metadata by row order\n")

# Example 3: Add metadata from a data frame with merge column
sample_info <- data.frame(
  ImageNumber_cell = c(1, 2, 3, 4, 5),
  Donor = c("D1", "D1", "D2", "D2", "D3"),
  Age = c(65, 65, 72, 72, 58)
)
microglia <- AddMetaData(microglia, sample_info, by = "ImageNumber_cell")
cat("Added Donor and Age metadata merged by ImageNumber_cell\n")

# Example 4: Add metadata from a file
microglia <- AddMetaData(microglia, "clinical_data.txt", by = "PatientID")
cat("Added metadata from clinical_data.txt file\n")

# Check the updated metadata
cat("\nCurrent metadata columns:\n")
print(colnames(microglia$object$metadata))

cat("\nCurrent feature data columns (first 10):\n")
print(head(colnames(microglia$object$data), 10))
}
}
\seealso{
\code{\link{process_cellprofiler_data}} for creating the initial object,
\code{\link{get_pca_data}} for using metadata in analysis
}
\author{
MicroFaceV2 Package Developers
}
