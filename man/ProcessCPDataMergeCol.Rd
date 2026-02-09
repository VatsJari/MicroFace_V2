\name{ProcessCPDataMergeCol}
\alias{ProcessCPDataMergeCol}
\alias{ProcessCellprofilerData}
\alias{GetCPColumns}
\title{Flexible CellProfiler Data Processing with Custom Merge Columns}
\description{
Processes CellProfiler output files with full control over merge columns,
allowing for different column names across projects. Automatically detects
file format (CSV or tab-delimited) and includes helper functions for data
exploration. Also provides backward compatibility with the original
\code{ProcessCellprofilerData} function.
}
\usage{
ProcessCPDataMergeCol(
  soma_file,
  cell_file,
  merge_cols_soma,
  merge_cols_cell,
  metadata = NULL,
  remove_patterns = c("PathName", "CenterMass", "Edge"),
  keep_coordinates = TRUE,
  coordinate_cols = c("Center_X_soma.1", "Center_Y_soma.1"),
  compute_features = TRUE,
  verbose = TRUE,
  suffix_soma = "_soma",
  suffix_cell = "_cell",
  delim = "auto"
)

ProcessCellprofilerData(...)

GetCPColumns(soma_file, cell_file, n = 50)
}
\arguments{
\item{soma_file}{Character. Path to the soma measurements file from CellProfiler.
Can be CSV (.csv) or tab-delimited (.txt, .tsv).}

\item{cell_file}{Character. Path to the cell measurements file from CellProfiler.
Can be CSV (.csv) or tab-delimited (.txt, .tsv).}

\item{merge_cols_soma}{Character vector. Column names from soma data to use for merging.
Must be the same length as \code{merge_cols_cell}.}

\item{merge_cols_cell}{Character vector. Column names from cell data to use for merging.
Must be the same length as \code{merge_cols_soma}.}

\item{metadata}{Optional. Additional metadata to add. Can be one of:
\itemize{
  \item{Character vector of column names from existing data to move to metadata}
  \item{Data frame or list with metadata (must have same number of rows or merge column)}
  \item{Path to a file with metadata}
}}

\item{remove_patterns}{Character vector. Patterns to remove from column names.
Default: c("PathName", "CenterMass", "Edge")}

\item{keep_coordinates}{Logical. Keep X/Y coordinates in metadata? Default: TRUE}

\item{coordinate_cols}{Character vector. Column names treated as spatial coordinates.
Default: c("Center_X_soma.1", "Center_Y_soma.1")}

\item{compute_features}{Logical. Compute derived morphological features? Default: TRUE.
Computes: Ramification Index (RI), area ratios, length-to-width ratios,
aspect ratios, total branches, and cytoplasmic area.}

\item{verbose}{Logical. Print progress messages? Default: TRUE}

\item{suffix_soma}{Character. Suffix to add to soma column names. Default: "_soma"}

\item{suffix_cell}{Character. Suffix to add to cell column names. Default: "_cell"}

\item{delim}{Character. Delimiter for input files. Default: "auto" (detects from
file extension). Can be "\t" for tab, "," for CSV, or "auto" for automatic detection.}

\item{...}{For \code{ProcessCellprofilerData}: Arguments passed to \code{ProcessCPDataMergeCol}
with default merge columns.}

\item{n}{For \code{GetCPColumns}: Number of column names to display from each file. Default: 50}
}
\value{
For \code{ProcessCPDataMergeCol} and \code{ProcessCellprofilerData}: A list object
of class "MicroFaceV2" containing:
\itemize{
  \item{\code{raw_soma}: Original soma data (data frame)}
  \item{\code{raw_cell}: Original cell data (data frame)}
  \item{\code{merged_data}: Merged soma-cell data (data frame)}
  \item{\code{filtered_data}: Data after removing unwanted columns (data frame)}
  \item{\code{object}: Main object with separated components:
    \itemize{
      \item{\code{metadata}: Data frame of metadata (IDs, coordinates, annotations)}
      \item{\code{data}: Data frame of feature measurements (morphological features only)}
      \item{\code{computed_features}: Data frame of derived metrics (RI, ratios, etc.)}
      \item{\code{assay}: Matrix of scaled numeric features for analysis}
      \item{\code{feature_info}: Data frame with information about each feature}
    }
  }
  \item{\code{parameters}: List of processing parameters used}
}

For \code{GetCPColumns}: A list containing:
\itemize{
  \item{\code{soma}: Column names from soma file (character vector)}
  \item{\code{cell}: Column names from cell file (character vector)}
  \item{\code{soma_count}: Number of columns in soma file (integer)}
  \item{\code{cell_count}: Number of columns in cell file (integer)}
  \item{\code{common}: Columns common to both files (character vector)}
}
}
\details{
\strong{Main Function: ProcessCPDataMergeCol}

This is the primary function for processing CellProfiler outputs with flexible
control over merge columns. It performs the following steps:

\enumerate{
  \item{Loads data with automatic delimiter detection (CSV or tab-delimited)}
  \item{Validates merge columns exist in both files (with case-insensitive matching)}
  \item{Renames columns by removing "AreaShape_" prefix and adding specified suffixes}
  \item{Merges soma and cell data using specified merge columns}
  \item{Cleans column names by removing "Intensity_", "Location_", "Neighbors_" prefixes}
  \item{Filters out unwanted columns based on patterns}
  \item{Renames specific skeleton/branch columns using flexible pattern matching}
  \item{Computes derived morphological features (when \code{compute_features = TRUE})}
  \item{Separates metadata and feature data into a Seurat-like structure}
  \item{Creates scaled assay matrix for downstream analysis}
  \item{Adds user metadata if provided}
}

\strong{Flexible Column Renaming:}
The function includes intelligent pattern matching to rename skeleton/branch
columns regardless of exact naming variations. It looks for columns containing:
\itemize{
  \item{"Branch_Ends": ObjectSkeleton_NumberBranchEnds_MorphologicalSkeleton_Iba_soma}
  \item{"Non_Trunk_Branch": ObjectSkeleton_NumberNonTrunkBranches_MorphologicalSkeleton_Iba_soma}
  \item{"Trunk_Branch": ObjectSkeleton_NumberTrunks_MorphologicalSkeleton_Iba_soma}
  \item{"Skeleton_Length": ObjectSkeleton_TotalObjectSkeletonLength_MorphologicalSkeleton_Iba_soma}
}

\strong{Derived Features Computed:}
When \code{compute_features = TRUE}, the function calculates:
\itemize{
  \item{Ramification Index (RI): \eqn{(Perimeter_{cell} / Area_{cell}) / (2 * \sqrt{\pi / Area_{cell}})}}{(Perimeter_cell / Area_cell) / (2 * sqrt(pi / Area_cell))}
  \item{Area ratio: \eqn{Area_{cell} / Area_{soma}}{Area_cell / Area_soma}
  \item{Length-to-width ratios for cell and soma}
  \item{Aspect ratios for cell and soma}
  \item{Total branches: Non_Trunk_Branch + Trunk_Branch}
  \item{Cytoplasmic area: \eqn{Area_{cell} - Area_{soma}}{Area_cell - Area_soma}
}

\strong{Backward Compatibility:}
\code{ProcessCellprofilerData} is an alias that calls \code{ProcessCPDataMergeCol}
with default merge columns: \code{c("ImageNumber", "ObjectNumber", "FileName_OG_Iba")}
and default suffixes: \code{"_soma"} and \code{"_cell"}. This maintains compatibility
with existing code.

\strong{Helper Function: GetCPColumns}
Use \code{GetCPColumns} to explore column names in your files before processing.
This helps determine appropriate merge columns and understand the data structure.
}
\examples{
\dontrun{
# First explore available columns
cols <- GetCPColumns("soma.txt", "cell.txt", n = 20)
print(cols$common)  # Shows columns common to both files

# Process with custom merge columns (different column names in each file)
microglia1 <- ProcessCPDataMergeCol(
  soma_file = "project1_soma.csv",
  cell_file = "project1_cell.csv",
  merge_cols_soma = c("ImageNumber", "ObjectNumber"),
  merge_cols_cell = c("ImageNumber", "Parent_Soma_Iba"),
  delim = ",",  # Explicitly specify CSV
  verbose = TRUE
)

# Process with different suffixes
microglia2 <- ProcessCPDataMergeCol(
  soma_file = "soma_data.tsv",
  cell_file = "cell_data.tsv",
  merge_cols_soma = c("ImageNumber", "ObjectNumber", "FileName"),
  merge_cols_cell = c("ImageNumber", "ObjectNumber", "FileName"),
  suffix_soma = "_soma_data",
  suffix_cell = "_cell_data",
  delim = "\t",  # Explicitly specify tab-delimited
  compute_features = FALSE
)

# Use backward compatibility alias (original function)
microglia3 <- ProcessCellprofilerData(
  soma_file = "soma.txt",
  cell_file = "cell.txt",
  verbose = TRUE
)

# Add metadata after processing
sample_info <- data.frame(
  ImageNumber_cell = microglia1$object$metadata$ImageNumber_cell,
  Condition = rep(c("Control", "Treatment"), length.out = nrow(microglia1$object$metadata)),
  Batch = "Batch1"
)

microglia1 <- AddMetaData(microglia1, sample_info, by = "ImageNumber_cell")

# Get PCA-ready data
pca_data <- GetPCAData(microglia1)

# Access different components
head(microglia1$object$metadata)      # Metadata only
head(microglia1$object$data)          # Feature data only
head(microglia1$object$computed_features)  # Computed features
dim(microglia1$object$assay)          # Scaled matrix dimensions

# Print summary
print(microglia1)
summary(microglia1)
}
}
\seealso{
\code{\link{AddMetaData}} for adding metadata to MicroFaceV2 objects,
\code{\link{GetPCAData}} for extracting PCA-ready data,
\code{\link{LoadPackages}} for package management,
\code{\link{print.MicroFaceV2}} and \code{\link{summary.MicroFaceV2}} for object summaries
}
\author{
MicroFaceV2 Package Developers
}
