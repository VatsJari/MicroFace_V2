\name{ProcessCellprofilerData}
\alias{ProcessCellprofilerData}
\title{Process CellProfiler Outputs into MicroFaceV2 Object}
\description{
This function takes CellProfiler output files (soma and cell),
processes them, computes derived metrics, and returns a structured object
similar to Seurat's design with separated metadata and data matrices.
Automatically identifies and separates Metadata_* columns as metadata.

Optionally converts measurements from pixels to physical units (microns)
using a scale bar conversion factor.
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
  scale_bar = NULL,
  verbose = TRUE
)
}
\arguments{
\item{soma_file}{Character. Path to the soma measurements file from CellProfiler.
  Can be tab-delimited (.txt, .tsv) or CSV (.csv).}

\item{cell_file}{Character. Path to the cell measurements file from CellProfiler.
  Can be tab-delimited (.txt, .tsv) or CSV (.csv).}

\item{metadata}{Optional. Additional metadata to add. Can be:
  \itemize{
    \item{Data frame or list with metadata (must have same number of rows)}
    \item{Path to a file with metadata}
    \item{Character vector of column names from existing data to use as metadata}
  }
  Default: NULL}

\item{id_columns}{Character vector. Column names used for merging soma and cell data.
  Default: c("ImageNumber", "ObjectNumber", "FileName_OG_Iba")}

\item{remove_patterns}{Character vector. Patterns to remove from column names.
  Default: c("PathName", "CenterMass", "Edge")}

\item{keep_coordinates}{Logical. Keep X/Y coordinates in metadata? Default: TRUE}

\item{coordinate_cols}{Character vector. Column names to treat as spatial coordinates.
  Default: c("Center_X_soma.1", "Center_Y_soma.1")}

\item{compute_features}{Logical. Compute derived features (RI, ratios, etc.)? Default: TRUE}

\item{scale_bar}{Numeric. Conversion factor from pixels to microns (µm/pixel).
  If provided, all length, area, and derived measurements will be scaled to microns.
  For example, if 1 pixel = 0.5 µm, use \code{scale_bar = 0.5}.
  Default: NULL (no scaling, values remain in pixels)}

\item{verbose}{Logical. Print progress messages? Default: TRUE}
}
\value{
A list object of class "MicroFaceV2" containing:
\itemize{
  \item{\code{raw_soma}: Original soma data (data frame)}
  \item{\code{raw_cell}: Original cell data (data frame)}
  \item{\code{merged_data}: Merged soma-cell data (data frame)}
  \item{\code{filtered_data}: Data after removing unwanted columns (data frame)}
  \item{\code{object}: Main object with separated components:
    \itemize{
      \item{\code{metadata}: Data frame of metadata (Metadata_* columns, IDs, coordinates, numbers)}
      \item{\code{data}: Data frame of feature measurements (morphological features only)}
      \item{\code{computed_features}: Data frame of derived metrics (RI, ratios, etc.)}
      \item{\code{assay}: Matrix of scaled numeric features for PCA/analysis}
      \item{\code{feature_info}: Data frame with information about each feature}
    }
  }
  \item{\code{parameters}: List of processing parameters used, including \code{scale_bar} if provided}
}
}
\details{
\strong{Processing Steps:}
\enumerate{
  \item Loads soma and cell data files (auto-detects delimiter)
  \item Renames columns by removing "AreaShape_" prefix and adding suffixes
  \item Merges soma and cell data using specified ID columns
  \item Cleans column names by removing "Intensity_", "Location_", "Neighbors_" prefixes
  \item Filters out unwanted columns based on patterns
  \item \strong{Applies scale bar conversion (if provided) to convert pixels to microns}
  \item Computes derived morphological features (RI, ratios, etc.) using scaled measurements
  \item Separates metadata and feature data into a Seurat-like structure
  \item Creates scaled assay matrix for downstream analysis
  \item Adds user metadata if provided
}

\strong{Scale Bar Conversion (scale_bar parameter):}
When \code{scale_bar} is provided, measurements are converted from pixels to microns:
\itemize{
  \item \strong{Length measurements} (Perimeter, Diameter, Length, Width, etc.):
        \eqn{Value_{µm} = Value_{pixels} \times scale_bar}
  \item \strong{Area measurements} (Area, Cyto_Area, etc.):
        \eqn{Value_{µm^2} = Value_{pixels^2} \times scale_bar^2}
  \item \strong{Coordinate columns}: \eqn{Value_{µm} = Value_{pixels} \times scale_bar}
  \item \strong{Ratios and dimensionless features} (RI, aspect ratios, branch counts):
        Remain unchanged as scaling factors cancel out
}

\strong{Derived Features Computed:}
When \code{compute_features = TRUE}, the function calculates:
\itemize{
  \item \strong{Ramification Index (RI)}: \eqn{RI = (Perimeter / Area) / (2 * \sqrt{\pi / Area})}
  \item \strong{Area ratio}: \eqn{Area_{cell} / Area_{soma}}
  \item \strong{Length-to-width ratios} for cell and soma
  \item \strong{Aspect ratios} for cell and soma
  \item \strong{Total branches}: Non_Trunk_Branch + Trunk_Branch
  \item \strong{Cytoplasmic area}: \eqn{Area_{cell} - Area_{soma}}
}

All derived features are computed using scaled measurements when \code{scale_bar} is provided.

\strong{Metadata Detection:}
The function automatically identifies and separates metadata columns:
\itemize{
  \item All columns containing "Metadata_*" (CellProfiler standard)
  \item ID columns (ImageNumber, ObjectNumber, FileName)
  \item Coordinate columns (spatial positions)
  \item Columns containing "Number" (cell counts)
  \item FileName columns (image tracking)
}
}
\examples{
\dontrun{
# Basic usage - no scaling (values remain in pixels)
microglia <- ProcessCellprofilerData(
  soma_file = "soma.txt",
  cell_file = "cell.txt"
)

# Scale from pixels to microns (1 pixel = 0.5 µm)
microglia <- ProcessCellprofilerData(
  soma_file = "soma.txt",
  cell_file = "cell.txt",
  scale_bar = 0.5
)

# Scale from pixels to microns (common for 40x microscopy)
microglia <- ProcessCellprofilerData(
  soma_file = "soma.txt",
  cell_file = "cell.txt",
  scale_bar = 0.25
)

# Add metadata after processing
sample_info <- data.frame(
  ImageNumber_cell = unique(microglia$object$metadata$ImageNumber_cell),
  Condition = rep(c("Control", "Treatment"),
                  length.out = length(unique(microglia$object$metadata$ImageNumber_cell)))
)
microglia <- AddMetaData(microglia, sample_info, by = "ImageNumber_cell")

# Check that measurements are in microns
summary(microglia$object$data$Area_cell)  # Should show areas in µm²

# Check scale bar was applied
microglia$parameters$scale_bar  # Returns the conversion factor used

# Proceed with analysis
microglia <- ApplyPCA(microglia)
microglia <- ApplyUMAP(microglia)
PlotReductions(microglia, reduction = "umap", color_by = "Condition")
}
}
\seealso{
\code{\link{AddMetaData}} for adding metadata,
\code{\link{GetPCAData}} for extracting PCA-ready data,
\code{\link{ApplyPCA}} for performing PCA,
\code{\link{CleanAssayMatrix}} for data cleaning
}
\author{
MicroFaceV2 Package Developers
}
\keyword{processing}
\keyword{IO}
\keyword{manipulation}
