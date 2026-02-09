#' Process CellProfiler Outputs with Custom Merge Columns
#'
#' @description This function provides flexible control over merging CellProfiler output files
#' by allowing custom specification of merge columns for both soma and cell data.
#' Automatically detects file format (CSV or tab-delimited).
#'
#' @param soma_file Path to the soma measurements file from CellProfiler
#' @param cell_file Path to the cell measurements file from CellProfiler
#' @param merge_cols_soma Character vector of column names from soma data to use for merging
#' @param merge_cols_cell Character vector of column names from cell data to use for merging
#'                        Must be the same length as merge_cols_soma
#' @param metadata Optional: Additional metadata to add. Can be:
#'                - Data frame or list with metadata (must have same number of rows)
#'                - Path to a file with metadata
#'                - Character vector of column names from existing data to use as metadata
#' @param remove_patterns Vector of patterns to remove from column names. Default removes
#'                       "PathName", "CenterMass", "Edge"
#' @param keep_coordinates Logical. Keep X/Y coordinates in metadata? Default: TRUE
#' @param coordinate_cols Vector of column names to treat as spatial coordinates.
#'                       Default: c("Center_X_soma.1", "Center_Y_soma.1")
#' @param compute_features Logical. Compute derived features (RI, ratios, etc.)? Default: TRUE
#' @param verbose Logical. Print progress messages? Default: TRUE
#' @param suffix_soma Suffix to add to soma column names. Default: "_soma"
#' @param suffix_cell Suffix to add to cell column names. Default: "_cell"
#' @param delim Optional delimiter. If NULL, automatically detects from file extension.
#'              "auto" for automatic detection, "\t" for tab, "," for CSV.
#'
#' @return A list object of class "MicroFaceV2" containing:
#' \itemize{
#'   \item{raw_soma}{Original soma data}
#'   \item{raw_cell}{Original cell data}
#'   \item{merged_data}{Merged soma-cell data}
#'   \item{filtered_data}{Data after removing unwanted columns}
#'   \item{object}{Main object with separated components}
#'   \item{parameters}{Parameters used in processing including merge columns}
#' }
#'
#' @export
ProcessCPDataMergeCol <- function(soma_file,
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
                                  delim = "auto") {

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
      merge_cols_soma = merge_cols_soma,
      merge_cols_cell = merge_cols_cell,
      remove_patterns = remove_patterns,
      coordinate_cols = coordinate_cols,
      suffix_soma = suffix_soma,
      suffix_cell = suffix_cell,
      delim = delim
    )
  )

  # Function to log messages
  log_msg <- function(...) {
    if (verbose) message(paste0("[MicroFaceV2] ", ...))
  }

  # Function to detect delimiter from file extension
  detect_delimiter <- function(filename) {
    ext <- tolower(tools::file_ext(filename))

    if (ext == "csv") {
      return(",")
    } else if (ext == "tsv" || ext == "txt") {
      return("\t")
    } else {
      # Try to detect from first few lines
      tryCatch({
        first_lines <- readLines(filename, n = 5)

        # Count tabs and commas in the second line (assuming first is header)
        if (length(first_lines) >= 2) {
          line2 <- first_lines[2]
          tab_count <- sum(charToRaw(line2) == charToRaw("\t"))
          comma_count <- sum(charToRaw(line2) == charToRaw(","))

          if (tab_count > comma_count && tab_count > 0) {
            return("\t")
          } else if (comma_count > 0) {
            return(",")
          }
        }
      }, error = function(e) NULL)

      # Default to tab
      return("\t")
    }
  }

  # Determine delimiters
  if (delim == "auto") {
    delim_soma <- detect_delimiter(soma_file)
    delim_cell <- detect_delimiter(cell_file)
  } else {
    delim_soma <- delim
    delim_cell <- delim
  }

  log_msg(sprintf("Detected delimiters: soma='%s', cell='%s'",
                  ifelse(delim_soma == "\t", "tab", "comma"),
                  ifelse(delim_cell == "\t", "tab", "comma")))

  # Validate merge columns
  if (length(merge_cols_soma) != length(merge_cols_cell)) {
    stop(sprintf("merge_cols_soma (%d columns) and merge_cols_cell (%d columns) must have the same length",
                 length(merge_cols_soma), length(merge_cols_cell)))
  }

  if (length(merge_cols_soma) == 0) {
    stop("At least one merge column must be specified")
  }

  # 1. LOAD DATA --------------------------------------------------------------
  log_msg("Step 1/7: Loading data files...")

  tryCatch({
    # Read soma data
    if (!file.exists(soma_file)) {
      stop(sprintf("Soma file not found: %s", soma_file))
    }

    result$raw_soma <- readr::read_delim(soma_file,
                                         delim = delim_soma,
                                         escape_double = FALSE,
                                         trim_ws = TRUE,
                                         show_col_types = FALSE)

    # Read cell data
    if (!file.exists(cell_file)) {
      stop(sprintf("Cell file not found: %s", cell_file))
    }

    result$raw_cell <- readr::read_delim(cell_file,
                                         delim = delim_cell,
                                         escape_double = FALSE,
                                         trim_ws = TRUE,
                                         show_col_types = FALSE)

    log_msg(sprintf("  Loaded %d rows from soma file", nrow(result$raw_soma)))
    log_msg(sprintf("  Loaded %d rows from cell file", nrow(result$raw_cell)))

  }, error = function(e) {
    stop(sprintf("Error loading data files: %s", e$message))
  })

  # 2. CHECK MERGE COLUMNS EXIST ----------------------------------------------
  log_msg("Step 2/7: Validating merge columns...")

  # Get actual column names
  soma_cols <- colnames(result$raw_soma)
  cell_cols <- colnames(result$raw_cell)

  # Check if merge columns exist in the data (exact match)
  missing_soma <- setdiff(merge_cols_soma, soma_cols)
  missing_cell <- setdiff(merge_cols_cell, cell_cols)

  # Try case-insensitive matching if columns are missing
  if (length(missing_soma) > 0) {
    found_soma <- character()
    for (col in missing_soma) {
      matches <- grep(paste0("^", col, "$"), soma_cols, ignore.case = TRUE, value = TRUE)
      if (length(matches) > 0) {
        found_soma <- c(found_soma, matches[1])
        log_msg(sprintf("  Note: Using case-insensitive match for '%s' -> '%s'", col, matches[1]))
      }
    }

    # Update merge columns with actual names
    if (length(found_soma) > 0) {
      for (i in seq_along(merge_cols_soma)) {
        if (merge_cols_soma[i] %in% missing_soma) {
          idx <- which(missing_soma == merge_cols_soma[i])
          if (idx <= length(found_soma)) {
            merge_cols_soma[i] <- found_soma[idx]
          }
        }
      }
      missing_soma <- setdiff(merge_cols_soma, soma_cols)
    }
  }

  if (length(missing_cell) > 0) {
    found_cell <- character()
    for (col in missing_cell) {
      matches <- grep(paste0("^", col, "$"), cell_cols, ignore.case = TRUE, value = TRUE)
      if (length(matches) > 0) {
        found_cell <- c(found_cell, matches[1])
        log_msg(sprintf("  Note: Using case-insensitive match for '%s' -> '%s'", col, matches[1]))
      }
    }

    # Update merge columns with actual names
    if (length(found_cell) > 0) {
      for (i in seq_along(merge_cols_cell)) {
        if (merge_cols_cell[i] %in% missing_cell) {
          idx <- which(missing_cell == merge_cols_cell[i])
          if (idx <= length(found_cell)) {
            merge_cols_cell[i] <- found_cell[idx]
          }
        }
      }
      missing_cell <- setdiff(merge_cols_cell, cell_cols)
    }
  }

  # Final check
  missing_soma <- setdiff(merge_cols_soma, soma_cols)
  missing_cell <- setdiff(merge_cols_cell, cell_cols)

  if (length(missing_soma) > 0) {
    stop(sprintf("Missing merge columns in soma data: %s\nAvailable columns (first 20): %s",
                 paste(missing_soma, collapse = ", "),
                 paste(head(soma_cols, 20), collapse = ", ")))
  }

  if (length(missing_cell) > 0) {
    stop(sprintf("Missing merge columns in cell data: %s\nAvailable columns (first 20): %s",
                 paste(missing_cell, collapse = ", "),
                 paste(head(cell_cols, 20), collapse = ", ")))
  }

  log_msg(sprintf("  Using %d merge columns:", length(merge_cols_soma)))
  for (i in seq_along(merge_cols_soma)) {
    log_msg(sprintf("    Soma: %-30s  ->  Cell: %s",
                    merge_cols_soma[i], merge_cols_cell[i]))
  }

  # 3. RENAME COLUMNS ---------------------------------------------------------
  log_msg("Step 3/7: Renaming columns...")

  # Clean column names - remove AreaShape_ and add suffix
  clean_and_suffix <- function(df, suffix) {
    colnames(df) <- gsub("AreaShape_", "", colnames(df))
    colnames(df) <- paste0(colnames(df), suffix)
    return(df)
  }

  result$raw_soma <- clean_and_suffix(result$raw_soma, suffix_soma)
  result$raw_cell <- clean_and_suffix(result$raw_cell, suffix_cell)

  # Update merge column names with suffixes
  merge_cols_soma_suffix <- paste0(merge_cols_soma, suffix_soma)
  merge_cols_cell_suffix <- paste0(merge_cols_cell, suffix_cell)

  # 4. MERGE DATA -------------------------------------------------------------
  log_msg("Step 4/7: Merging soma and cell data...")

  # Check if suffixed merge columns exist
  missing_soma_suffix <- setdiff(merge_cols_soma_suffix, colnames(result$raw_soma))
  missing_cell_suffix <- setdiff(merge_cols_cell_suffix, colnames(result$raw_cell))

  if (length(missing_soma_suffix) > 0) {
    log_msg(sprintf("  Warning: Some suffixed merge columns not found in soma data: %s",
                    paste(missing_soma_suffix, collapse = ", ")))
  }

  if (length(missing_cell_suffix) > 0) {
    log_msg(sprintf("  Warning: Some suffixed merge columns not found in cell data: %s",
                    paste(missing_cell_suffix, collapse = ", ")))
  }

  # Use only existing columns for merging
  existing_soma_suffix <- intersect(merge_cols_soma_suffix, colnames(result$raw_soma))
  existing_cell_suffix <- intersect(merge_cols_cell_suffix, colnames(result$raw_cell))

  if (length(existing_soma_suffix) == 0 || length(existing_cell_suffix) == 0) {
    stop("No valid merge columns found after adding suffixes")
  }

  # Merge data
  result$merged_data <- merge(
    result$raw_cell, result$raw_soma,
    by.x = existing_cell_suffix,
    by.y = existing_soma_suffix,
    all = TRUE
  )

  log_msg(sprintf("  Merged data: %d rows, %d columns",
                  nrow(result$merged_data), ncol(result$merged_data)))

  # 5. CLEAN COLUMN NAMES -----------------------------------------------------
  log_msg("Step 5/7: Cleaning column names...")

  # Remove prefixes from column names
  colnames(result$merged_data) <- gsub("Intensity_", "", colnames(result$merged_data))
  colnames(result$merged_data) <- gsub("Location_", "", colnames(result$merged_data))
  colnames(result$merged_data) <- gsub("Neighbors_", "", colnames(result$merged_data))

  # 6. FILTER COLUMNS ---------------------------------------------------------
  log_msg("Step 6/7: Filtering columns...")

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

  # Convert to appropriate suffixes
  columns_to_remove_with_suffixes <- c(
    paste0(columns_to_remove, suffix_soma),
    paste0(columns_to_remove, suffix_cell),
    columns_to_remove
  )

  # Only remove if they exist
  existing_to_remove <- intersect(columns_to_remove_with_suffixes, colnames(result$filtered_data))
  if (length(existing_to_remove) > 0) {
    result$filtered_data <- result$filtered_data[, !colnames(result$filtered_data) %in% existing_to_remove, drop = FALSE]
    log_msg(sprintf("  Removed %d unwanted columns", length(existing_to_remove)))
  }

  # 6A. RENAME SPECIFIC COLUMNS WITH FLEXIBLE MATCHING ------------------------
  log_msg("Step 6A/7: Renaming specific columns...")

  # Define target new names
  target_names <- c(
    "Branch_Ends" = "ObjectSkeleton_NumberBranchEnds_MorphologicalSkeleton_Iba",
    "Non_Trunk_Branch" = "ObjectSkeleton_NumberNonTrunkBranches_MorphologicalSkeleton_Iba",
    "Trunk_Branch" = "ObjectSkeleton_NumberTrunks_MorphologicalSkeleton_Iba",
    "Skeleton_Length" = "ObjectSkeleton_TotalObjectSkeletonLength_MorphologicalSkeleton_Iba"
  )

  # Common variations to try
  variations <- list(
    "Branch_Ends" = c(
      "ObjectSkeleton.*NumberBranchEnds.*",
      "NumberBranchEnds.*",
      "BranchEnds.*",
      "Branch_Ends.*"
    ),
    "Non_Trunk_Branch" = c(
      "ObjectSkeleton.*NumberNonTrunkBranches.*",
      "NumberNonTrunkBranches.*",
      "NonTrunkBranches.*",
      "Non_Trunk_Branch.*"
    ),
    "Trunk_Branch" = c(
      "ObjectSkeleton.*NumberTrunks.*",
      "NumberTrunks.*",
      "Trunks.*",
      "Trunk_Branch.*"
    ),
    "Skeleton_Length" = c(
      "ObjectSkeleton.*TotalObjectSkeletonLength.*",
      "TotalObjectSkeletonLength.*",
      "SkeletonLength.*",
      "Skeleton_Length.*"
    )
  )

  renamed_count <- 0
  all_cols <- colnames(result$filtered_data)

  # Try to rename each target
  for (new_name in names(target_names)) {
    renamed <- FALSE

    # First try exact match with suffix
    exact_pattern <- paste0("^", target_names[new_name], ".*", suffix_soma, "$")
    exact_matches <- grep(exact_pattern, all_cols, ignore.case = TRUE, value = TRUE)

    if (length(exact_matches) > 0) {
      old_name <- exact_matches[1]
      colnames(result$filtered_data)[colnames(result$filtered_data) == old_name] <- new_name
      log_msg(sprintf("  Exact rename: %s -> %s", old_name, new_name))
      renamed <- TRUE
      renamed_count <- renamed_count + 1
    }

    # If no exact match, try variations
    if (!renamed) {
      for (pattern in variations[[new_name]]) {
        # Add suffix to pattern
        pattern_with_suffix <- paste0(pattern, ".*", suffix_soma, "$")
        matches <- grep(pattern_with_suffix, all_cols, ignore.case = TRUE, value = TRUE)

        if (length(matches) > 0) {
          old_name <- matches[1]
          colnames(result$filtered_data)[colnames(result$filtered_data) == old_name] <- new_name
          log_msg(sprintf("  Pattern rename: %s -> %s", old_name, new_name))
          renamed <- TRUE
          renamed_count <- renamed_count + 1
          break
        }
      }
    }

    # If still not found, try without suffix
    if (!renamed) {
      for (pattern in variations[[new_name]]) {
        matches <- grep(pattern, all_cols, ignore.case = TRUE, value = TRUE)
        if (length(matches) > 0 && grepl(suffix_soma, matches[1])) {
          old_name <- matches[1]
          colnames(result$filtered_data)[colnames(result$filtered_data) == old_name] <- new_name
          log_msg(sprintf("  Generic rename: %s -> %s", old_name, new_name))
          renamed <- TRUE
          renamed_count <- renamed_count + 1
          break
        }
      }
    }
  }

  if (renamed_count == 0 && verbose) {
    log_msg("  No skeleton/branch columns found to rename. Available columns containing 'Skeleton' or 'Branch':")
    relevant_cols <- grep("Skeleton|Branch", all_cols, ignore.case = TRUE, value = TRUE)
    if (length(relevant_cols) > 0) {
      for (col in relevant_cols) {
        log_msg(sprintf("    - %s", col))
      }
    } else {
      log_msg("    None found")
    }
  } else {
    log_msg(sprintf("  Successfully renamed %d columns", renamed_count))
  }

  # 7. COMPUTE DERIVED FEATURES -----------------------------------------------
  if (compute_features) {
    log_msg("Step 7/7: Computing derived features...")

    # Initialize computed features dataframe
    computed <- data.frame(row.names = 1:nrow(result$filtered_data))

    # Helper function to get column name with suffix
    get_col <- function(base_name, suffix) {
      col_name <- paste0(base_name, suffix)
      if (col_name %in% colnames(result$filtered_data)) {
        return(col_name)
      }
      # Try without suffix
      if (base_name %in% colnames(result$filtered_data)) {
        return(base_name)
      }
      return(NULL)
    }

    # 1. Ramification Index (RI)
    perimeter_col <- get_col("Perimeter", suffix_cell)
    area_cell_col <- get_col("Area", suffix_cell)

    if (!is.null(perimeter_col) && !is.null(area_cell_col)) {
      computed$RI <- (result$filtered_data[[perimeter_col]] / result$filtered_data[[area_cell_col]]) /
        (2 * sqrt(pi / result$filtered_data[[area_cell_col]]))
      log_msg("  Computed: RI")
    } else {
      warning("Missing columns for RI calculation")
    }

    # 2. Area ratio (cell to soma)
    area_soma_col <- get_col("Area", suffix_soma)
    if (!is.null(area_cell_col) && !is.null(area_soma_col)) {
      computed$area_ratio <- result$filtered_data[[area_cell_col]] / result$filtered_data[[area_soma_col]]
      log_msg("  Computed: area_ratio")
    }

    # 3. Length to Width Ratio
    max_feret_cell <- get_col("MaxFeretDiameter", suffix_cell)
    min_feret_cell <- get_col("MinFeretDiameter", suffix_cell)
    max_feret_soma <- get_col("MaxFeretDiameter", suffix_soma)
    min_feret_soma <- get_col("MinFeretDiameter", suffix_soma)

    if (!is.null(max_feret_cell) && !is.null(min_feret_cell)) {
      computed$Length_Width_Ratio_cell <- result$filtered_data[[max_feret_cell]] /
        result$filtered_data[[min_feret_cell]]
      log_msg("  Computed: Length_Width_Ratio_cell")
    }

    if (!is.null(max_feret_soma) && !is.null(min_feret_soma)) {
      computed$Length_Width_Ratio_soma <- result$filtered_data[[max_feret_soma]] /
        result$filtered_data[[min_feret_soma]]
      log_msg("  Computed: Length_Width_Ratio_soma")
    }

    # 4. Aspect Ratio
    major_axis_cell <- get_col("MajorAxisLength", suffix_cell)
    minor_axis_cell <- get_col("MinorAxisLength", suffix_cell)
    major_axis_soma <- get_col("MajorAxisLength", suffix_soma)
    minor_axis_soma <- get_col("MinorAxisLength", suffix_soma)

    if (!is.null(major_axis_cell) && !is.null(minor_axis_cell)) {
      computed$Aspect_Ratio_cell <- result$filtered_data[[major_axis_cell]] /
        result$filtered_data[[minor_axis_cell]]
      log_msg("  Computed: Aspect_Ratio_cell")
    }

    if (!is.null(major_axis_soma) && !is.null(minor_axis_soma)) {
      computed$Aspect_Ratio_soma <- result$filtered_data[[major_axis_soma]] /
        result$filtered_data[[minor_axis_soma]]
      log_msg("  Computed: Aspect_Ratio_soma")
    }

    # 5. Total Branches
    if ("Non_Trunk_Branch" %in% colnames(result$filtered_data) &&
        "Trunk_Branch" %in% colnames(result$filtered_data)) {
      computed$Total_Branch <- result$filtered_data$Non_Trunk_Branch +
        result$filtered_data$Trunk_Branch
      log_msg("  Computed: Total_Branch")
    }

    # 6. Cytoplasmic Area
    if (!is.null(area_cell_col) && !is.null(area_soma_col)) {
      computed$Cyto_Area <- result$filtered_data[[area_cell_col]] - result$filtered_data[[area_soma_col]]
      log_msg("  Computed: Cyto_Area")
    }

    result$object$computed_features <- computed
    log_msg(sprintf("  Total computed %d derived features", ncol(computed)))
  }

  # 8. CREATE MICROFACEV2 OBJECT ----------------------------------------------
  log_msg("Creating MicroFaceV2 object...")

  # FIRST: Identify metadata columns that actually exist
  all_cols <- colnames(result$filtered_data)

  # Identify potential metadata columns
  metadata_candidates <- character()

  # 1. Merge columns (with suffixes)
  metadata_candidates <- c(metadata_candidates,
                           intersect(merge_cols_cell_suffix, all_cols),
                           intersect(merge_cols_soma_suffix, all_cols))

  # 2. Number columns
  number_cols <- grep("Number", all_cols, ignore.case = TRUE, value = TRUE)
  metadata_candidates <- c(metadata_candidates, number_cols)

  # 3. FileName columns
  filename_cols <- grep("FileName", all_cols, ignore.case = TRUE, value = TRUE)
  metadata_candidates <- c(metadata_candidates, filename_cols)

  # 4. PathName columns
  pathname_cols <- grep("PathName", all_cols, ignore.case = TRUE, value = TRUE)
  metadata_candidates <- c(metadata_candidates, pathname_cols)

  # 5. Coordinates if requested
  if (keep_coordinates) {
    # Try exact matches first
    existing_coords <- intersect(coordinate_cols, all_cols)
    if (length(existing_coords) == 0) {
      # Try pattern matching
      coord_patterns <- c("Center", "X", "Y", "Z", "Location")
      coord_cols <- unique(unlist(sapply(coord_patterns, function(p) {
        grep(p, all_cols, ignore.case = TRUE, value = TRUE)
      })))
      metadata_candidates <- c(metadata_candidates, coord_cols)
    } else {
      metadata_candidates <- c(metadata_candidates, existing_coords)
    }
  }

  # Remove duplicates and ensure columns exist
  metadata_cols <- unique(metadata_candidates)
  metadata_cols <- intersect(metadata_cols, all_cols)

  # Create metadata dataframe
  if (length(metadata_cols) > 0) {
    result$object$metadata <- result$filtered_data[, metadata_cols, drop = FALSE]
    log_msg(sprintf("  Metadata: %d columns", length(metadata_cols)))
  } else {
    # Create empty metadata with row names
    result$object$metadata <- data.frame(row.names = 1:nrow(result$filtered_data))
    log_msg("  Warning: No metadata columns identified")
  }

  # Create data dataframe (everything except metadata)
  data_cols <- setdiff(all_cols, metadata_cols)

  if (length(data_cols) > 0) {
    result$object$data <- result$filtered_data[, data_cols, drop = FALSE]
    log_msg(sprintf("  Feature data: %d columns", length(data_cols)))
  } else {
    result$object$data <- data.frame(row.names = 1:nrow(result$filtered_data))
    log_msg("  Warning: No feature columns identified")
  }

  # Add computed features to data if they exist
  if (!is.null(result$object$computed_features) && ncol(result$object$computed_features) > 0) {
    result$object$data <- cbind(result$object$data, result$object$computed_features)
    log_msg("  Added computed features to feature data")
  }

  # Create assay matrix (numeric data only, scaled)
  numeric_cols <- sapply(result$object$data, is.numeric)

  if (sum(numeric_cols) > 0) {
    assay_data <- as.matrix(result$object$data[, numeric_cols, drop = FALSE])

    # Remove columns with zero variance or all NA
    col_var <- apply(assay_data, 2, var, na.rm = TRUE)
    keep_vars <- col_var > 0 & !is.na(col_var)

    if (sum(keep_vars) > 0) {
      assay_data <- assay_data[, keep_vars, drop = FALSE]
      # Scale the data (centered and scaled)
      result$object$assay <- scale(assay_data)
      log_msg(sprintf("  Assay matrix: %d cells × %d scaled features",
                      nrow(result$object$assay), ncol(result$object$assay)))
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
    feature_type = "original",
    is_computed = colnames(result$object$data) %in%
      if (!is.null(result$object$computed_features))
        colnames(result$object$computed_features) else character(0),
    is_numeric = sapply(result$object$data, is.numeric),
    stringsAsFactors = FALSE
  )

  # Mark renamed columns
  renamed_cols <- c("Branch_Ends", "Non_Trunk_Branch", "Trunk_Branch", "Skeleton_Length")
  result$object$feature_info$feature_type <- ifelse(
    result$object$feature_info$feature_name %in% renamed_cols,
    "renamed",
    result$object$feature_info$feature_type
  )

  # 9. ADD USER METADATA IF PROVIDED ------------------------------------------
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

  # 10. REORDER METADATA COLUMNS ----------------------------------------------
  if (ncol(result$object$metadata) > 0) {
    char_cols <- names(result$object$metadata)[sapply(result$object$metadata,
                                                      function(x) is.character(x) || is.factor(x))]
    coord_cols <- grep("Center|X|Y|Z|Location", names(result$object$metadata),
                       value = TRUE, ignore.case = TRUE)
    num_cols <- names(result$object$metadata)[sapply(result$object$metadata, is.numeric)]
    num_cols <- setdiff(num_cols, coord_cols)

    # Remove duplicates
    char_cols <- unique(char_cols)
    coord_cols <- unique(coord_cols)
    num_cols <- unique(num_cols)

    # Create new order
    new_order <- c(char_cols, coord_cols, num_cols)
    new_order <- new_order[new_order %in% colnames(result$object$metadata)]

    # Reorder if we have columns
    if (length(new_order) > 0) {
      result$object$metadata <- result$object$metadata[, new_order, drop = FALSE]
    }
  }

  # FINAL SUMMARY -------------------------------------------------------------
  log_msg("Processing complete!")
  log_msg(sprintf("  Total cells: %d", nrow(result$object$metadata)))
  log_msg(sprintf("  Metadata columns: %d", ncol(result$object$metadata)))
  log_msg(sprintf("  Feature columns: %d", ncol(result$object$data)))
  log_msg(sprintf("  Number of merge columns used: %d", length(merge_cols_soma)))
  log_msg(sprintf("  Suffixes used: soma='%s', cell='%s'", suffix_soma, suffix_cell))
  if (!is.null(result$object$computed_features)) {
    log_msg(sprintf("  Computed features: %d", ncol(result$object$computed_features)))
  }

  # Set class for S3 methods
  class(result) <- c("MicroFaceV2", "list")

  return(result)
}

#' Alias for ProcessCellprofilerData for backward compatibility
#'
#' @description This is an alias that calls ProcessCPDataMergeCol with default parameters
#' to maintain backward compatibility with existing code.
#'
#' @param ... Arguments passed to ProcessCPDataMergeCol
#'
#' @export
ProcessCellprofilerData <- function(...) {
  # Set default merge columns for backward compatibility
  ProcessCPDataMergeCol(...,
                        merge_cols_soma = c("ImageNumber", "ObjectNumber", "FileName_OG_Iba"),
                        merge_cols_cell = c("ImageNumber", "ObjectNumber", "FileName_OG_Iba"),
                        suffix_soma = "_soma",
                        suffix_cell = "_cell")
}

#' Get Available Columns from CellProfiler Files
#'
#' @description Helper function to explore column names in CellProfiler output files
#' before processing. Useful for determining which columns to use for merging.
#'
#' @param soma_file Path to the soma measurements file
#' @param cell_file Path to the cell measurements file
#' @param n Number of column names to display for each file
#'
#' @return List with column names from soma and cell files
#' @export
GetCPColumns <- function(soma_file, cell_file, n = 50) {
  if (!file.exists(soma_file)) {
    stop(sprintf("Soma file not found: %s", soma_file))
  }
  if (!file.exists(cell_file)) {
    stop(sprintf("Cell file not found: %s", cell_file))
  }

  # Read just the headers
  soma_cols <- names(readr::read_delim(soma_file, delim = "\t", n_max = 0))
  cell_cols <- names(readr::read_delim(cell_file, delim = "\t", n_max = 0))

  result <- list(
    soma = soma_cols,
    cell = cell_cols,
    soma_count = length(soma_cols),
    cell_count = length(cell_cols),
    common = intersect(soma_cols, cell_cols)
  )

  cat("Column Summary:\n")
  cat(sprintf("  Soma file: %d columns\n", length(soma_cols)))
  cat(sprintf("  Cell file: %d columns\n", length(cell_cols)))
  cat(sprintf("  Common columns: %d\n", length(result$common)))

  if (n > 0) {
    cat(sprintf("\nFirst %d soma columns:\n", min(n, length(soma_cols))))
    print(head(soma_cols, n))

    cat(sprintf("\nFirst %d cell columns:\n", min(n, length(cell_cols))))
    print(head(cell_cols, n))

    if (length(result$common) > 0) {
      cat(sprintf("\nFirst %d common columns (potential merge candidates):\n",
                  min(n, length(result$common))))
      print(head(result$common, n))
    }
  }

  invisible(result)
}
