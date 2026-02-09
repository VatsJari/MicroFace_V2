#' Process CellProfiler Outputs into MicroFaceV2 Object
#'
#' @description This function takes CellProfiler output files (soma and cell),
#' processes them, computes derived metrics, and returns a structured object
#' similar to Seurat's design with separated metadata and data matrices.
#'
#' @param soma_file Path to the soma measurements file from CellProfiler
#' @param cell_file Path to the cell measurements file from CellProfiler
#' @param metadata Optional: List, data.frame, or path to file with additional metadata.
#'                Can also be a character vector of column names from the data to use as metadata.
#' @param id_columns Vector of column names used for merging soma and cell data.
#'                  Default: c("ImageNumber", "ObjectNumber", "FileName_OG_Iba")
#' @param remove_patterns Vector of patterns to remove from column names. Default removes
#'                       "AreaShape_", "Intensity_", "Location_", "Neighbors_"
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
#'       \item{metadata}{Data frame of metadata (coordinates, IDs, user metadata)}
#'       \item{data}{Data frame of feature measurements}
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
#' # Basic usage
#' microglia <- ProcessCellprofilerData(
#'   soma_file = "path/to/soma.txt",
#'   cell_file = "path/to/cell.txt"
#' )
#'
#' # With custom metadata
#' custom_meta <- data.frame(
#'   SampleID = unique(microglia$object$metadata$ImageNumber),
#'   Condition = c("Control", "Treatment"),
#'   Batch = "Batch1"
#' )
#'
#' microglia2 <- ProcessCellprofilerData(
#'   soma_file = "soma.txt",
#'   cell_file = "cell.txt",
#'   metadata = custom_meta
#' )
#'
#' # Access components
#' head(microglia$object$metadata)
#' head(microglia$object$data)
#' head(microglia$object$computed_features)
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
  colnames(result$merged_data) <- gsub("Intensity_", "", colnames(result$merged_data))
  colnames(result$merged_data) <- gsub("Location_", "", colnames(result$merged_data))
  colnames(result$merged_data) <- gsub("Neighbors_", "", colnames(result$merged_data))

  # 5. FILTER COLUMNS ---------------------------------------------------------
  log_msg("Step 5/7: Filtering columns...")

  # Remove columns matching unwanted patterns
  pattern_regex <- paste(remove_patterns, collapse = "|")
  cols_to_keep <- !grepl(pattern_regex, colnames(result$merged_data))
  result$filtered_data <- result$merged_data[, cols_to_keep, drop = FALSE]

  # Additional specific columns to remove (from your example)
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

  # Extract metadata columns (IDs, coordinates, user metadata)
  metadata_cols <- c()

  # Add ID columns (with both suffixes)
  for (id_col in id_columns) {
    col_cell <- paste0(id_col, "_cell")
    col_soma <- paste0(id_col, "_soma")

    if (col_cell %in% colnames(result$filtered_data)) {
      metadata_cols <- c(metadata_cols, col_cell)
    } else if (col_soma %in% colnames(result$filtered_data)) {
      metadata_cols <- c(metadata_cols, col_soma)
    }
  }

  # Add coordinates if requested
  if (keep_coordinates) {
    existing_coords <- intersect(coordinate_cols, colnames(result$filtered_data))
    metadata_cols <- c(metadata_cols, existing_coords)
  }

  # Remove FileName columns from data
  file_cols <- grep("FileName", colnames(result$filtered_data), value = TRUE)
  metadata_cols <- c(metadata_cols, file_cols)

  # Create metadata dataframe
  result$object$metadata <- result$filtered_data[, metadata_cols, drop = FALSE]

  # Create data dataframe (everything except metadata)
  data_cols <- setdiff(colnames(result$filtered_data), metadata_cols)
  result$object$data <- result$filtered_data[, data_cols, drop = FALSE]

  # Add computed features to data if they exist
  if (!is.null(result$object$computed_features)) {
    result$object$data <- cbind(result$object$data, result$object$computed_features)
  }

  # Create assay matrix (numeric data only, scaled)
  numeric_cols <- sapply(result$object$data, is.numeric)
  if (sum(numeric_cols) > 0) {
    assay_data <- as.matrix(result$object$data[, numeric_cols, drop = FALSE])
    # Remove columns with zero variance
    col_var <- apply(assay_data, 2, var, na.rm = TRUE)
    assay_data <- assay_data[, col_var > 0, drop = FALSE]

    # Scale the data (centered and scaled)
    result$object$assay <- scale(assay_data)
  }

  # Create feature information
  result$object$feature_info <- data.frame(
    feature_name = colnames(result$object$data),
    feature_type = ifelse(colnames(result$object$data) %in% names(rename_mapping),
                          "renamed", "original"),
    is_computed = colnames(result$object$data) %in% colnames(result$object$computed_features),
    is_numeric = sapply(result$object$data, is.numeric),
    stringsAsFactors = FALSE
  )

  # 8. ADD USER METADATA ------------------------------------------------------
  if (!is.null(metadata)) {
    log_msg("Adding user metadata...")

    # Handle different metadata input types
    if (is.character(metadata) && length(metadata) == 1 && file.exists(metadata)) {
      # Metadata from file
      user_meta <- readr::read_delim(metadata, delim = "\t", trim_ws = TRUE)
    } else if (is.character(metadata) && all(metadata %in% colnames(result$object$metadata))) {
      # Metadata from existing columns
      user_meta <- result$object$metadata[, metadata, drop = FALSE]
    } else if (is.data.frame(metadata) || is.list(metadata)) {
      # Direct metadata dataframe/list
      user_meta <- as.data.frame(metadata)
    } else {
      warning("Metadata format not recognized. Skipping user metadata.")
      user_meta <- NULL
    }

    if (!is.null(user_meta)) {
      # Merge with existing metadata
      # Try to find a common column for merging
      common_cols <- intersect(colnames(result$object$metadata), colnames(user_meta))
      if (length(common_cols) > 0) {
        result$object$metadata <- merge(result$object$metadata, user_meta,
                                        by = common_cols, all.x = TRUE)
      } else {
        # If no common columns, assume row order matches
        if (nrow(user_meta) == nrow(result$object$metadata)) {
          result$object$metadata <- cbind(result$object$metadata, user_meta)
        } else {
          warning("Metadata dimensions don't match. Metadata not added.")
        }
      }
    }
  }

  # 9. REORDER METADATA COLUMNS -----------------------------------------------
  # Put character columns first, then coordinates, then numeric metadata
  char_cols <- names(result$object$metadata)[sapply(result$object$metadata, is.character)]
  coord_cols <- grep("Center|X|Y|Z", names(result$object$metadata), value = TRUE, ignore.case = TRUE)
  num_cols <- names(result$object$metadata)[sapply(result$object$metadata, is.numeric)]
  num_cols <- setdiff(num_cols, coord_cols)

  # Remove any columns that might be duplicated
  char_cols <- unique(char_cols)
  coord_cols <- unique(coord_cols)
  num_cols <- unique(num_cols)

  # Create new order
  new_order <- c(char_cols, coord_cols, num_cols)
  # Keep only columns that actually exist
  new_order <- new_order[new_order %in% colnames(result$object$metadata)]

  # Reorder metadata
  result$object$metadata <- result$object$metadata[, new_order, drop = FALSE]

  # FINAL SUMMARY -------------------------------------------------------------
  log_msg("Processing complete!")
  log_msg(sprintf("  Total cells: %d", nrow(result$object$metadata)))
  log_msg(sprintf("  Metadata columns: %d", ncol(result$object$metadata)))
  log_msg(sprintf("  Feature columns: %d", ncol(result$object$data)))
  if (!is.null(result$object$computed_features)) {
    log_msg(sprintf("  Computed features: %d", ncol(result$object$computed_features)))
  }

  # Set class for S3 methods
  class(result) <- c("MicroFaceV2", "list")

  return(result)
}

#' Add Metadata to MicroFaceV2 Object
#'
#' @description Add or update metadata in a MicroFaceV2 object
#'
#' @param microface_obj A MicroFaceV2 object created by ProcessCellprofilerData
#' @param metadata Data frame, list, or path to file with metadata
#' @param by Column name to merge by. If NULL, assumes row order matches
#' @param verbose Logical. Print messages? Default: TRUE
#'
#' @return Updated MicroFaceV2 object
#' @export
add_metadata <- function(microface_obj, metadata, by = NULL, verbose = TRUE) {
  if (!inherits(microface_obj, "MicroFaceV2")) {
    stop("Input must be a MicroFaceV2 object")
  }

  # Handle different metadata input types
  if (is.character(metadata) && length(metadata) == 1 && file.exists(metadata)) {
    metadata_df <- readr::read_delim(metadata, delim = "\t", trim_ws = TRUE)
  } else if (is.data.frame(metadata)) {
    metadata_df <- metadata
  } else if (is.list(metadata)) {
    metadata_df <- as.data.frame(metadata, stringsAsFactors = FALSE)
  } else {
    stop("metadata must be a data.frame, list, or path to a file")
  }

  # Merge metadata
  if (is.null(by)) {
    # Assume row order matches
    if (nrow(metadata_df) == nrow(microface_obj$object$metadata)) {
      microface_obj$object$metadata <- cbind(microface_obj$object$metadata, metadata_df)
    } else {
      stop(sprintf("Row count mismatch: metadata has %d rows, object has %d rows",
                   nrow(metadata_df), nrow(microface_obj$object$metadata)))
    }
  } else {
    # Merge by specified column
    if (!by %in% colnames(microface_obj$object$metadata)) {
      stop(sprintf("Column '%s' not found in object metadata", by))
    }
    if (!by %in% colnames(metadata_df)) {
      stop(sprintf("Column '%s' not found in new metadata", by))
    }

    microface_obj$object$metadata <- merge(microface_obj$object$metadata,
                                           metadata_df,
                                           by = by,
                                           all.x = TRUE)
  }

  if (verbose) {
    message(sprintf("Added %d metadata columns", ncol(metadata_df)))
  }

  return(microface_obj)
}

#' Extract PCA-ready Data from MicroFaceV2 Object
#'
#' @description Extract a data frame suitable for PCA analysis
#'
#' @param microface_obj A MicroFaceV2 object
#' @param include_metadata Logical. Include metadata columns? Default: TRUE
#' @param include_coordinates Logical. Include coordinate columns? Default: TRUE
#' @param include_computed Logical. Include computed features? Default: TRUE
#' @param scale_data Logical. Scale numeric data? Default: FALSE (assumes already scaled in assay)
#'
#' @return Data frame ready for PCA analysis
#' @export
GetPCAData <- function(microface_obj,
                         include_metadata = TRUE,
                         include_coordinates = TRUE,
                         include_computed = TRUE,
                         scale_data = FALSE) {

  if (!inherits(microface_obj, "MicroFaceV2")) {
    stop("Input must be a MicroFaceV2 object")
  }

  # Start with assay data (already scaled)
  pca_data <- as.data.frame(microface_obj$object$assay)

  # Add computed features if requested
  if (include_computed && !is.null(microface_obj$object$computed_features)) {
    computed_cols <- colnames(microface_obj$object$computed_features)
    computed_data <- microface_obj$object$computed_features
    if (scale_data) {
      computed_data <- scale(computed_data)
    }
    pca_data <- cbind(pca_data, computed_data)
  }

  # Add metadata if requested
  if (include_metadata) {
    # Get character and factor columns from metadata
    meta_to_add <- microface_obj$object$metadata
    if (!include_coordinates) {
      # Remove coordinate columns
      coord_pattern <- "Center|X|Y|Z"
      coord_cols <- grep(coord_pattern, colnames(meta_to_add), ignore.case = TRUE)
      if (length(coord_cols) > 0) {
        meta_to_add <- meta_to_add[, -coord_cols, drop = FALSE]
      }
    }

    # Only add if there are columns left
    if (ncol(meta_to_add) > 0) {
      # Put character columns first
      char_cols <- names(meta_to_add)[sapply(meta_to_add, function(x) is.character(x) || is.factor(x))]
      num_cols <- setdiff(colnames(meta_to_add), char_cols)

      ordered_meta <- meta_to_add[, c(char_cols, num_cols), drop = FALSE]
      pca_data <- cbind(ordered_meta, pca_data)
    }
  }

  return(pca_data)
}

#' Print Method for MicroFaceV2 Objects
#'
#' @param x MicroFaceV2 object
#' @param ... Additional arguments
#'
#' @export
print.MicroFaceV2 <- function(x, ...) {
  cat("MicroFaceV2 Object\n")
  cat("==================\n")
  cat(sprintf("Cells: %d\n", nrow(x$object$metadata)))
  cat(sprintf("Metadata variables: %d\n", ncol(x$object$metadata)))
  cat(sprintf("Features: %d\n", ncol(x$object$data)))
  if (!is.null(x$object$computed_features)) {
    cat(sprintf("Computed features: %d\n", ncol(x$object$computed_features)))
  }
  cat(sprintf("Spatial coordinates: %s\n", paste(x$parameters$coordinate_cols, collapse = ", ")))
  cat("\nMetadata columns:\n")
  print(head(colnames(x$object$metadata), 10))
  if (length(colnames(x$object$metadata)) > 10) {
    cat(sprintf("... and %d more\n", length(colnames(x$object$metadata)) - 10))
  }
  cat("\nFeature columns (first 10):\n")
  print(head(colnames(x$object$data), 10))
  if (length(colnames(x$object$data)) > 10) {
    cat(sprintf("... and %d more\n", length(colnames(x$object$data)) - 10))
  }
}

