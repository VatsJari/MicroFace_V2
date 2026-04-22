#' Process CellProfiler Outputs into MicroFaceV2 Object
#'
#' @description This function takes CellProfiler output files (soma and cell),
#' processes them, computes derived metrics, and returns a structured object
#' similar to Seurat's design with separated metadata and data matrices.
#' Automatically identifies and separates Metadata_* columns as metadata.
#'
#' @param soma_file Path to the soma measurements file from CellProfiler
#' @param cell_file Path to the cell measurements file from CellProfiler
#' @param metadata Optional: Additional metadata to add. Can be:
#'                - Data frame or list with metadata (must have same number of rows)
#'                - Path to a file with metadata
#'                - Character vector of column names from existing data to use as metadata
#' @param id_columns Vector of column names used for merging soma and cell data.
#'                  Default: c("ImageNumber", "ObjectNumber", "FileName_OG_Iba")
#' @param remove_patterns Vector of patterns to remove from column names. Default removes
#'                       "PathName", "CenterMass", "Edge"
#' @param keep_coordinates Logical. Keep X/Y coordinates in metadata? Default: TRUE
#' @param coordinate_cols Vector of column names to treat as spatial coordinates.
#'                       Default: c("Center_X_soma.1", "Center_Y_soma.1")
#' @param compute_features Logical. Compute derived features (RI, ratios, etc.)? Default: TRUE
#' @param verbose Logical. Print progress messages? Default: TRUE
#'
#' @return A list object of class "MicroFaceV2" containing:
#' \itemize{
#'   \item{raw_soma}{Original soma data}
#'   \item{raw_cell}{Original cell data}
#'   \item{merged_data}{Merged soma-cell data}
#'   \item{filtered_data}{Data after removing unwanted columns}
#'   \item{object}{Main object with separated components:
#'     \itemize{
#'       \item{metadata}{Data frame of metadata (Metadata_* columns, IDs, coordinates)}
#'       \item{data}{Data frame of feature measurements (no metadata)}
#'       \item{computed_features}{Data frame of derived metrics}
#'       \item{assay}{Matrix format of data for PCA/analysis}
#'       \item{feature_info}{Information about each feature}
#'     }
#'   }
#'   \item{parameters}{Parameters used in processing}
#' }
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Basic usage - automatically pulls Metadata_ columns
#' microglia <- ProcessCellprofilerData(
#'   soma_file = "path/to/soma.txt",
#'   cell_file = "path/to/cell.txt"
#' )
#'
#' # Check metadata - includes all Metadata_* columns automatically
#' head(microglia$object$metadata)
#' }
ProcessCellprofilerData <- function(soma_file,
                                    cell_file,
                                    metadata = NULL,
                                    id_columns = c("ImageNumber", "ObjectNumber", "FileName_OG_Iba"),
                                    remove_patterns = c("PathName", "CenterMass", "Edge"),
                                    keep_coordinates = TRUE,
                                    coordinate_cols = c("Center_X_soma.1", "Center_Y_soma.1"),
                                    compute_features = TRUE,
                                    verbose = TRUE) {

  # Initialize result structure
  result <- list(
    raw_soma = NULL,
    raw_cell = NULL,
    merged_data = NULL,
    filtered_data = NULL,
    object = list(
      metadata = NULL,
      data = NULL,
      computed_features = NULL,
      assay = NULL,
      feature_info = NULL
    ),
    parameters = list(
      soma_file = soma_file,
      cell_file = cell_file,
      id_columns = id_columns,
      remove_patterns = remove_patterns,
      coordinate_cols = coordinate_cols
    )
  )

  # Function to log messages
  log_msg <- function(...) {
    if (verbose) message(paste0("[MicroFaceV2] ", ...))
  }

  # 1. LOAD DATA --------------------------------------------------------------
  log_msg("Step 1/7: Loading data files...")

  tryCatch({
    # Read soma data
    if (!file.exists(soma_file)) {
      stop(sprintf("Soma file not found: %s", soma_file))
    }
    result$raw_soma <- readr::read_delim(soma_file, delim = "\t",
                                         escape_double = FALSE, trim_ws = TRUE)

    # Read cell data
    if (!file.exists(cell_file)) {
      stop(sprintf("Cell file not found: %s", cell_file))
    }
    result$raw_cell <- readr::read_delim(cell_file, delim = "\t",
                                         escape_double = FALSE, trim_ws = TRUE)

    log_msg(sprintf("  Loaded %d rows from soma file", nrow(result$raw_soma)))
    log_msg(sprintf("  Loaded %d rows from cell file", nrow(result$raw_cell)))

  }, error = function(e) {
    stop(sprintf("Error loading data files: %s", e$message))
  })

  # 2. RENAME COLUMNS ---------------------------------------------------------
  log_msg("Step 2/7: Renaming columns...")

  # Clean column names - remove AreaShape_ and add suffix
  clean_and_suffix <- function(df, suffix) {
    colnames(df) <- gsub("AreaShape_", "", colnames(df))
    colnames(df) <- paste0(colnames(df), "_", suffix)
    return(df)
  }

  result$raw_soma <- clean_and_suffix(result$raw_soma, "soma")
  result$raw_cell <- clean_and_suffix(result$raw_cell, "cell")

  # 3. MERGE DATA -------------------------------------------------------------
  log_msg("Step 3/7: Merging soma and cell data...")

  # Prepare ID columns with suffixes
  id_cols_soma <- paste0(id_columns, "_soma")
  id_cols_cell <- paste0(id_columns, "_cell")

  # Check if ID columns exist
  missing_soma <- setdiff(id_cols_soma, colnames(result$raw_soma))
  missing_cell <- setdiff(id_cols_cell, colnames(result$raw_cell))

  if (length(missing_soma) > 0) {
    stop(sprintf("Missing ID columns in soma data: %s", paste(missing_soma, collapse = ", ")))
  }
  if (length(missing_cell) > 0) {
    stop(sprintf("Missing ID columns in cell data: %s", paste(missing_cell, collapse = ", ")))
  }

  # Merge data
  result$merged_data <- merge(
    result$raw_cell, result$raw_soma,
    by.x = id_cols_cell,
    by.y = id_cols_soma,
    all = TRUE
  )

  log_msg(sprintf("  Merged data: %d rows, %d columns",
                  nrow(result$merged_data), ncol(result$merged_data)))

  # 4. CLEAN COLUMN NAMES -----------------------------------------------------
  log_msg("Step 4/7: Cleaning column names...")

  # Remove prefixes from column names
  result$merged_data <- as.data.frame(result$merged_data)
  colnames(result$merged_data) <- gsub("Intensity_", "", colnames(result$merged_data))
  colnames(result$merged_data) <- gsub("Location_", "", colnames(result$merged_data))
  colnames(result$merged_data) <- gsub("Neighbors_", "", colnames(result$merged_data))

  # 5. FILTER COLUMNS ---------------------------------------------------------
  log_msg("Step 5/7: Filtering columns...")

  # Remove columns matching unwanted patterns
  pattern_regex <- paste(remove_patterns, collapse = "|")
  cols_to_keep <- !grepl(pattern_regex, colnames(result$merged_data))
  result$filtered_data <- result$merged_data[, cols_to_keep, drop = FALSE]

  # Additional specific columns to remove
  columns_to_remove <- c(
    "Center_X_soma", "Center_Z_soma", "Center_Y_soma",
    "Center_X_cell", "Center_Z_cell", "Center_Y_cell",
    "Children_Cell_Iba_Count_soma", "MADOG_Iba_cell",
    "MaxX_OG_Iba_cell", "MaxY_OG_Iba_cell", "MaxZ_OG_Iba_cell",
    "AngleBetweenExpanded_soma", "BoundingBoxMaximum_X_soma",
    "BoundingBoxMaximum_Y_soma", "BoundingBoxMinimum_X_soma",
    "BoundingBoxMinimum_Y_soma", "BoundingBoxMaximum_X_cell",
    "BoundingBoxMaximum_Y_cell", "BoundingBoxMinimum_X_cell",
    "BoundingBoxMinimum_Y_cell", "EulerNumber_cell", "EulerNumber_soma",
    "Extent_cell", "Extent_soma", "Orientation_cell", "Orientation_soma",
    "MaxZ_OG_Iba_soma", "MaxY_OG_Iba_soma", "MaxX_OG_Iba_soma",
    "Center_Y_cell.1", "Center_X_cell.1", "Number_Object_Number_soma"
  )

  # Only remove if they exist
  existing_to_remove <- intersect(columns_to_remove, colnames(result$filtered_data))
  if (length(existing_to_remove) > 0) {
    result$filtered_data <- result$filtered_data[, !colnames(result$filtered_data) %in% existing_to_remove, drop = FALSE]
  }

  # Rename specific columns for clarity
  rename_mapping <- list(
    "ObjectSkeleton_NumberBranchEnds_MorphologicalSkeleton_Iba_soma" = "Branch_Ends",
    "ObjectSkeleton_NumberNonTrunkBranches_MorphologicalSkeleton_Iba_soma" = "Non_Trunk_Branch",
    "ObjectSkeleton_NumberTrunks_MorphologicalSkeleton_Iba_soma" = "Trunk_Branch",
    "ObjectSkeleton_TotalObjectSkeletonLength_MorphologicalSkeleton_Iba_soma" = "Skeleton_Length"
  )

  for (old_name in names(rename_mapping)) {
    if (old_name %in% colnames(result$filtered_data)) {
      colnames(result$filtered_data)[colnames(result$filtered_data) == old_name] <- rename_mapping[[old_name]]
    }
  }

  # 6. COMPUTE DERIVED FEATURES -----------------------------------------------
  if (compute_features) {
    log_msg("Step 6/7: Computing derived features...")

    # Initialize computed features dataframe
    computed <- data.frame(row.names = 1:nrow(result$filtered_data))

    # 1. Ramification Index (RI)
    if ("Perimeter_cell" %in% colnames(result$filtered_data) &&
        "Area_cell" %in% colnames(result$filtered_data)) {
      computed$RI <- (result$filtered_data$Perimeter_cell / result$filtered_data$Area_cell) /
        (2 * sqrt(pi / result$filtered_data$Area_cell))
    } else {
      warning("Missing columns for RI calculation")
    }

    # 2. Area ratio (cell to soma)
    if ("Area_cell" %in% colnames(result$filtered_data) &&
        "Area_soma" %in% colnames(result$filtered_data)) {
      computed$area_ratio <- result$filtered_data$Area_cell / result$filtered_data$Area_soma
    }

    # 3. Length to Width Ratio
    if ("MaxFeretDiameter_cell" %in% colnames(result$filtered_data) &&
        "MinFeretDiameter_cell" %in% colnames(result$filtered_data)) {
      computed$Length_Width_Ratio_cell <- result$filtered_data$MaxFeretDiameter_cell /
        result$filtered_data$MinFeretDiameter_cell
    }

    if ("MaxFeretDiameter_soma" %in% colnames(result$filtered_data) &&
        "MinFeretDiameter_soma" %in% colnames(result$filtered_data)) {
      computed$Length_Width_Ratio_soma <- result$filtered_data$MaxFeretDiameter_soma /
        result$filtered_data$MinFeretDiameter_soma
    }

    # 4. Aspect Ratio
    if ("MajorAxisLength_cell" %in% colnames(result$filtered_data) &&
        "MinorAxisLength_cell" %in% colnames(result$filtered_data)) {
      computed$Aspect_Ratio_cell <- result$filtered_data$MajorAxisLength_cell /
        result$filtered_data$MinorAxisLength_cell
    }

    if ("MajorAxisLength_soma" %in% colnames(result$filtered_data) &&
        "MinorAxisLength_soma" %in% colnames(result$filtered_data)) {
      computed$Aspect_Ratio_soma <- result$filtered_data$MajorAxisLength_soma /
        result$filtered_data$MinorAxisLength_soma
    }

    # 5. Total Branches
    if ("Non_Trunk_Branch" %in% colnames(result$filtered_data) &&
        "Trunk_Branch" %in% colnames(result$filtered_data)) {
      computed$Total_Branch <- result$filtered_data$Non_Trunk_Branch +
        result$filtered_data$Trunk_Branch
    }

    # 6. Cytoplasmic Area
    if ("Area_cell" %in% colnames(result$filtered_data) &&
        "Area_soma" %in% colnames(result$filtered_data)) {
      computed$Cyto_Area <- result$filtered_data$Area_cell - result$filtered_data$Area_soma
    }

    result$object$computed_features <- computed
    log_msg(sprintf("  Computed %d derived features", ncol(computed)))
  }

  # 7. CREATE MICROFACEV2 OBJECT ----------------------------------------------
  log_msg("Step 7/7: Creating MicroFaceV2 object...")

  # ==========================================================================
  # IDENTIFY METADATA COLUMNS (UPDATED: Auto-detect Metadata_* columns)
  # ==========================================================================

  # Get all column names from filtered data
  all_colnames <- colnames(result$filtered_data)

  # 1. Auto-detect all columns containing "Metadata_" (CellProfiler standard)
  metadata_cols <- grep("Metadata_", all_colnames, ignore.case = TRUE, value = TRUE)

  if (length(metadata_cols) > 0) {
    log_msg(sprintf("  Auto-detected %d Metadata_* columns", length(metadata_cols)))
  }

  # 2. Add ID columns (with both suffixes)
  for (id_col in id_columns) {
    col_cell <- paste0(id_col, "_cell")
    col_soma <- paste0(id_col, "_soma")

    if (col_cell %in% all_colnames) {
      metadata_cols <- c(metadata_cols, col_cell)
    }
    if (col_soma %in% all_colnames) {
      metadata_cols <- c(metadata_cols, col_soma)
    }
  }

  # 3. Add coordinates if requested
  if (keep_coordinates) {
    existing_coords <- intersect(coordinate_cols, all_colnames)
    metadata_cols <- c(metadata_cols, existing_coords)
  }

  # 4. Add all columns containing "Number" (for cell counting metadata)
  number_cols <- grep("Number", all_colnames, ignore.case = TRUE, value = TRUE)
  metadata_cols <- c(metadata_cols, number_cols)

  # 5. Add FileName columns (tracking which image file)
  file_cols <- grep("FileName", all_colnames, ignore.case = TRUE, value = TRUE)
  metadata_cols <- c(metadata_cols, file_cols)

  # 6. Add any columns that are clearly identifiers (ObjectNumber, ImageNumber, etc.)
  id_patterns <- c("ObjectNumber", "ImageNumber", "Parent", "TrackObjects")
  for (pattern in id_patterns) {
    pattern_cols <- grep(pattern, all_colnames, ignore.case = TRUE, value = TRUE)
    metadata_cols <- c(metadata_cols, pattern_cols)
  }

  # Remove duplicates
  metadata_cols <- unique(metadata_cols)

  # Create metadata dataframe (all identified metadata columns)
  existing_metadata <- intersect(metadata_cols, all_colnames)
  result$object$metadata <- result$filtered_data[, existing_metadata, drop = FALSE]

  log_msg(sprintf("  Metadata columns: %d (includes Metadata_*, IDs, coordinates, numbers)",
                  ncol(result$object$metadata)))

  # Create data dataframe (everything except metadata)
  data_cols <- setdiff(all_colnames, existing_metadata)
  result$object$data <- result$filtered_data[, data_cols, drop = FALSE]

  log_msg(sprintf("  Feature columns: %d (morphological measurements)", ncol(result$object$data)))

  # Add computed features to data if they exist
  if (!is.null(result$object$computed_features)) {
    result$object$data <- cbind(result$object$data, result$object$computed_features)
    log_msg(sprintf("  Added %d computed features to data", ncol(result$object$computed_features)))
  }

  # Create assay matrix (numeric data only, scaled)
  numeric_cols <- sapply(result$object$data, is.numeric)
  if (sum(numeric_cols) > 0) {
    assay_data <- as.matrix(result$object$data[, numeric_cols, drop = FALSE])
    # Remove columns with zero variance
    col_var <- apply(assay_data, 2, var, na.rm = TRUE)
    keep_vars <- col_var > 0 & !is.na(col_var)
    assay_data <- assay_data[, keep_vars, drop = FALSE]

    if (ncol(assay_data) > 0) {
      # Scale the data (centered and scaled)
      result$object$assay <- scale(assay_data)
      log_msg(sprintf("  Assay matrix: %d cells × %d scaled features",
                      nrow(assay_data), ncol(assay_data)))
    } else {
      result$object$assay <- matrix(nrow = nrow(assay_data), ncol = 0)
      warning("No numeric columns with variance > 0 found for assay matrix")
    }
  } else {
    result$object$assay <- matrix(nrow = nrow(result$object$data), ncol = 0)
    warning("No numeric columns found for assay matrix")
  }

  # Create feature information
  result$object$feature_info <- data.frame(
    feature_name = colnames(result$object$data),
    feature_type = ifelse(colnames(result$object$data) %in% names(rename_mapping),
                          "renamed", "original"),
    is_computed = if(!is.null(result$object$computed_features))
      colnames(result$object$data) %in% colnames(result$object$computed_features) else FALSE,
    is_numeric = sapply(result$object$data, is.numeric),
    stringsAsFactors = FALSE
  )

  # 8. ADD USER METADATA IF PROVIDED ------------------------------------------
  if (!is.null(metadata)) {
    log_msg("Adding user metadata...")

    # Handle metadata provided as column names
    if (is.character(metadata) && all(metadata %in% colnames(result$object$data))) {
      # Move specified columns from data to metadata
      cols_to_move <- intersect(metadata, colnames(result$object$data))
      if (length(cols_to_move) > 0) {
        result$object$metadata <- cbind(result$object$metadata,
                                        result$object$data[, cols_to_move, drop = FALSE])
        result$object$data <- result$object$data[, !colnames(result$object$data) %in% cols_to_move, drop = FALSE]
        log_msg(sprintf("  Moved %d columns from data to metadata: %s",
                        length(cols_to_move), paste(cols_to_move, collapse = ", ")))
      }
    }
  }

  # 9. REORDER METADATA COLUMNS -----------------------------------------------
  # Put Metadata_* columns first, then character columns, then coordinates, then numeric metadata

  # Separate Metadata_* columns
  metadata_prefix_cols <- grep("Metadata_", colnames(result$object$metadata),
                               ignore.case = TRUE, value = TRUE)

  # Other character columns
  char_cols <- names(result$object$metadata)[sapply(result$object$metadata,
                                                    function(x) is.character(x) || is.factor(x))]
  char_cols <- setdiff(char_cols, metadata_prefix_cols)

  # Coordinate columns
  coord_cols <- grep("Center|X|Y|Z", names(result$object$metadata),
                     value = TRUE, ignore.case = TRUE)

  # Numeric metadata columns (excluding coordinates)
  num_cols <- names(result$object$metadata)[sapply(result$object$metadata, is.numeric)]
  num_cols <- setdiff(num_cols, c(coord_cols, metadata_prefix_cols, char_cols))

  # Create new order: Metadata_* first, then other character, then coordinates, then numeric
  new_order <- c(metadata_prefix_cols, char_cols, coord_cols, num_cols)
  # Keep only columns that actually exist
  new_order <- new_order[new_order %in% colnames(result$object$metadata)]

  # Reorder metadata
  result$object$metadata <- result$object$metadata[, new_order, drop = FALSE]

  # Display the first few Metadata_* columns for confirmation
  if (length(metadata_prefix_cols) > 0 && verbose) {
    log_msg(sprintf("  Metadata_* columns found: %s",
                    paste(head(metadata_prefix_cols, 5), collapse = ", ")))
    if (length(metadata_prefix_cols) > 5) {
      log_msg(sprintf("    ... and %d more", length(metadata_prefix_cols) - 5))
    }
  }

  # FINAL SUMMARY -------------------------------------------------------------
  log_msg("Processing complete!")
  log_msg(sprintf("  Total cells: %d", nrow(result$object$metadata)))
  log_msg(sprintf("  Metadata columns: %d (Metadata_*, IDs, coordinates, numbers)",
                  ncol(result$object$metadata)))
  log_msg(sprintf("  Feature columns: %d", ncol(result$object$data)))
  if (!is.null(result$object$computed_features)) {
    log_msg(sprintf("  Computed features: %d", ncol(result$object$computed_features)))
  }

  # Set class for S3 methods
  class(result) <- c("MicroFaceV2", "list")

  return(result)
}
