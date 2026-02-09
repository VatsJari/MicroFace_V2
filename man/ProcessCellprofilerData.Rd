\name{ProcessCellprofilerData}
\alias{ProcessCellprofilerData}
\title{Process CellProfiler Outputs into MicroFaceV2 Object}
\description{
Main function to process CellProfiler output files (soma and cell measurements)
into a structured MicroFaceV2 object. This function loads, merges, cleans, and
structures the data with separated metadata and feature measurements, similar to
Seurat's object design.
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
}
\arguments{
\item{soma_file}{Character. Path to the soma measurements file from CellProfiler (tab-delimited).}
\item{cell_file}{Character. Path to the cell measurements file from CellProfiler (tab-delimited).}
\item{metadata}{Optional. Can be:
  \itemize{
    \item{Character vector of column names from data to move to metadata}
    \item{Data frame or list with additional metadata}
    \item{Path to a metadata file}
  }
  See details for more information.}
\item{id_columns}{Character vector. Column names used for merging soma and cell data.
                  Default: c("ImageNumber", "ObjectNumber", "FileName_OG_Iba")}
\item{remove_patterns}{Character vector. Patterns to remove from column names.
                       Default: c("PathName", "CenterMass", "Edge")}
\item{keep_coordinates}{Logical. Keep X/Y coordinates in metadata? Default: TRUE}
\item{coordinate_cols}{Character vector. Column names treated as spatial coordinates.
                       Default: c("Center_X_soma.1", "Center_Y_soma.1")}
\item{compute_features}{Logical. Compute derived morphological features (RI, ratios, etc.)?
                       Default: TRUE}
\item{verbose}{Logical. Print progress messages? Default: TRUE}
}
\value{
A list object of class "MicroFaceV2" containing:
\itemize{
  \item{\code{raw_soma}: Original soma data}
  \item{\code{raw_cell}: Original cell data}
  \item{\code{merged_data}: Merged soma-cell data}
  \item{\code{filtered_data}: Data after removing unwanted columns}
  \item{\code{object}: Main object with separated components:
    \itemize{
      \item{\code{metadata}: Data frame of metadata (IDs, coordinates, and any columns
            containing "Number" or "FileName")}
      \item{\code{data}: Data frame of feature measurements (morphological features only)}
      \item{\code{computed_features}: Data frame of derived metrics (RI, aspect ratios, etc.)}
      \item{\code{assay}: Matrix of scaled numeric features for analysis}
      \item{\code{feature_info}: Data frame with information about each feature}
    }
  }
  \item{\code{parameters}: List of processing parameters used}
}
\details{
This is the main entry point for the MicroFaceV2 package. The function performs:

\enumerate{
  \item{Loads and validates input files}
  \item{Renames columns with appropriate suffixes (_soma, _cell)}
  \item{Merges soma and cell data using specified ID columns}
  \item{Cleans column names and removes unwanted patterns}
  \item{Computes derived morphological features (when compute_features = TRUE):
    \itemize{
      \item{Ramification Index (RI)}
      \item{Area ratio (cell to soma)}
      \item{Length-to-width ratios for cell and soma}
      \item{Aspect ratios for cell and soma}
      \item{Total branches}
      \item{Cytoplasmic area}
    }
  }
  \item{Separates metadata and feature data:
    \itemize{
      \item{Metadata includes: ID columns, coordinates, and any columns
            containing "Number" (case-insensitive) or "FileName"}
      \item{Data includes: Morphological measurements only}
    }
  }
  \item{Creates scaled assay matrix for downstream analysis}
  \item{Allows addition of user metadata during processing}
}

The resulting object follows a structure similar to Seurat, making it easy to
integrate with common analysis pipelines and visualize with metadata.
}
\examples{
\dontrun{
# Basic usage with default parameters
microglia <- ProcessCellprofilerData(
  soma_file = "data/#1331_Soma_Iba.txt",
  cell_file = "data/#1331_Cell_Iba.txt"
)

# Process without computing derived features
microglia_simple <- ProcessCellprofilerData(
  soma_file = "soma.txt",
  cell_file = "cell.txt",
  compute_features = FALSE,
  verbose = TRUE
)

# Process with custom ID columns
microglia_custom <- ProcessCellprofilerData(
  soma_file = "soma.txt",
  cell_file = "cell.txt",
  id_columns = c("ImageNumber", "ObjectNumber"),
  keep_coordinates = FALSE
)

# View the object structure
print(microglia)
str(microglia, max.level = 2)

# Access different components
head(microglia$object$metadata)      # Metadata only
head(microglia$object$data)          # Feature data only
dim(microglia$object$assay)          # Scaled matrix dimensions
}
}
\seealso{
\code{\link{AddMetaData}} for adding metadata after object creation,
\code{\link{GetPCAData}} for extracting PCA-ready data,
\code{\link{summary.MicroFaceV2}} for object summary
}
\author{
MicroFaceV2 Package Developers
}
