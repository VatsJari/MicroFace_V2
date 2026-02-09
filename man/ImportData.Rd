\name{ProcessCellprofilerData}
\alias{ProcessCellprofilerData}
\alias{add_metadata}
\alias{GetPCAData}
\alias{print.MicroFaceV2}
\title{ProcessCellprofilerData}
\description{
Processes CellProfiler output files (soma and cell measurements) into a structured object similar to Seurat, with separated metadata and feature data. Computes derived morphological features and prepares data for downstream analysis.
}
\usage{
ProcessCellprofilerData(
  soma_file,
  cell_file,
  metadata = NULL,
  id_columns = c("ImageNumber", "ObjectNumber", "FileName_OG_Iba"),
  remove_patterns = c("PathName", "CenterMass", "Edge"),
  keep_coordinates = TRUE,
  coordinate_cols = c("Center_X_soma.1", "Center_Y_soma.1"),
  compute_features = TRUE,
  verbose = TRUE
)

add_metadata(microface_obj, metadata, by = NULL, verbose = TRUE)

GetPCAData(
  microface_obj,
  include_metadata = TRUE,
  include_coordinates = TRUE,
  include_computed = TRUE,
  scale_data = FALSE
)

\method{print}{MicroFaceV2}(x, ...)
}
\arguments{
\item{soma_file}{Path to soma measurements file from CellProfiler (tab-delimited)}
\item{cell_file}{Path to cell measurements file from CellProfiler (tab-delimited)}
\item{metadata}{Optional metadata. Can be:
  \itemize{
    \item Path to metadata file
    \item Data frame or list with metadata
    \item Character vector of column names from existing data to use as metadata
  }}
\item{id_columns}{Column names used for merging soma and cell data. Default: c("ImageNumber", "ObjectNumber", "FileName_OG_Iba")}
\item{remove_patterns}{Patterns to remove from column names. Default: c("PathName", "CenterMass", "Edge")}
\item{keep_coordinates}{Logical. Keep spatial coordinates in metadata? Default: TRUE}
\item{coordinate_cols}{Column names treated as spatial coordinates. Default: c("Center_X_soma.1", "Center_Y_soma.1")}
\item{compute_features}{Logical. Compute derived morphological features? Default: TRUE}
\item{verbose}{Logical. Print progress messages? Default: TRUE}
\item{microface_obj}{A MicroFaceV2 object created by \code{ProcessCellprofilerData}}
\item{by}{Column name to merge metadata by. If NULL, assumes row order matches}
\item{include_metadata}{Logical. Include metadata columns in PCA data? Default: TRUE}
\item{include_coordinates}{Logical. Include coordinate columns? Default: TRUE}
\item{include_computed}{Logical. Include computed features? Default: TRUE}
\item{scale_data}{Logical. Scale numeric data? Default: FALSE (data in assay is already scaled)}
\item{x}{MicroFaceV2 object to print}
\item{...}{Additional arguments passed to print method}
}
\value{
For \code{ProcessCellprofilerData}: A MicroFaceV2 object containing:
\itemize{
  \item{\code{raw_soma}: Original soma data}
  \item{\code{raw_cell}: Original cell data}
  \item{\code{merged_data}: Merged soma-cell data}
  \item{\code{filtered_data}: Filtered data}
  \item{\code{object}: Main object with:
    \itemize{
      \item{\code{metadata}: Metadata (IDs, coordinates, user metadata)}
      \item{\code{data}: Feature measurements}
      \item{\code{computed_features}: Derived metrics}
      \item{\code{assay}: Scaled matrix for analysis}
      \item{\code{feature_info}: Feature metadata}
    }
  }
  \item{\code{parameters}: Processing parameters}
}

For \code{add_metadata}: Updated MicroFaceV2 object.

For \code{GetPCAData}: Data frame ready for PCA analysis.
}
\details{
The function performs the following steps:
\enumerate{
  \item Loads and validates input files
  \item Renames columns with appropriate suffixes (_soma, _cell)
  \item Merges soma and cell data using specified ID columns
  \item Cleans column names and removes unwanted patterns
  \item Computes derived morphological features:
    \itemize{
      \item Ramification Index (RI)
      \item Area ratio (cell to soma)
      \item Length-to-width ratios
      \item Aspect ratios
      \item Total branches
      \item Cytoplasmic area
    }
  \item Separates metadata and feature data
  \item Creates scaled assay matrix for analysis
  \item Allows addition of user metadata
}

The resulting object follows a structure similar to Seurat, making it easy to integrate with common analysis pipelines.
}
\examples{
\dontrun{
# Basic processing
microglia <- ProcessCellprofilerData(
  soma_file = "data/#1331_Soma_Iba.txt",
  cell_file = "data/#1331_Cell_Iba.txt"
)

# Print summary
print(microglia)

# Add metadata
sample_metadata <- data.frame(
  ImageNumber = unique(microglia$object$metadata$ImageNumber_cell),
  Condition = rep(c("Control", "Treatment"), length.out = nrow(microglia$object$metadata))
)

microglia_with_meta <- add_metadata(microglia, sample_metadata, by = "ImageNumber_cell")

# Get PCA-ready data
pca_data <- GetPCAData(microglia_with_meta)

# Use for PCA analysis
pca_result <- prcomp(pca_data, scale. = TRUE)

# Access different components
head(microglia$object$metadata)  # Metadata
head(microglia$object$data)      # Feature data
head(microglia$object$computed_features)  # Computed features
}
}
\seealso{
\code{\link{add_metadata}}, \code{\link{GetPCAData}}
}
\author{
MicroFaceV2 Package Developers
}
