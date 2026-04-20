#' Morphological Feature Enrichment Analysis
#'
#' @description Perform enrichment analysis to identify which morphological features
#' are characteristic of specific clusters or groups. Calculates cluster-specific
#' mean enrichment, effect sizes (Cohen's d), and statistical significance
#' (Kruskal-Wallis test). Results are visualized as a heatmap.
#'
#' @param microface_obj A MicroFaceV2 object
#' @param group_by Column name to group by for enrichment analysis.
#'   Can be cluster assignments (e.g., "gmm_cluster", "kmeans_cluster") or
#'   any categorical metadata column (e.g., "Condition", "Treatment").
#'   Default: "gmm_cluster"
#' @param features Character vector of specific features to analyze.
#'   If NULL, uses all numeric features from the assay matrix.
#'   Default: NULL
#' @param exclude_features Character vector of feature names to exclude.
#'   Default: c("ImageNumber", "ObjectNumber", "Metadata_", "Center_X", "Center_Y")
#' @param scale_features Logical. Scale features to mean = 0, sd = 1?
#'   Default: TRUE
#' @param test_method Statistical test to use for group comparisons.
#'   Options: "kruskal.test" (default), "anova", "wilcox.test".
#'   Default: "kruskal.test"
#' @param p_adjust_method Method for p-value adjustment for multiple comparisons.
#'   Options: "fdr", "bonferroni", "holm", "none". Default: "fdr"
#' @param effect_size Compute effect sizes (Cohen's d for one-vs-all)?
#'   Default: TRUE
#' @param heatmap_scale How to scale the heatmap. Options: "row", "column", "none".
#'   Default: "row"
#' @param heatmap_colors Color palette for heatmap. Default: c("blue", "white", "red")
#' @param heatmap_title Heatmap title. If NULL, automatically generated.
#'   Default: NULL
#' @param show_heatmap Logical. Display the heatmap? Default: TRUE
#' @param verbose Logical. Print progress messages? Default: TRUE
#'
#' @return List containing:
#'   \itemize{
#'     \item{enrichment_matrix: Mean feature values per group}
#'     \item{effect_sizes: Cohen's d for each feature-group combination}
#'     \item{statistics: Statistical test results (p-values)}
#'     \item{significant_features: Features with significant differences}
#'     \item{heatmap_plot: ggplot2 heatmap object}
#'     \item{summary: Summary statistics}
#'   }
#' @export
#'
#' @examples
#' \dontrun{
#' # Enrichment analysis for GMM clusters
#' enrichment <- MorphoEnrichment(microglia, group_by = "gmm_cluster")
#'
#' # View results
#' head(enrichment$enrichment_matrix)
#' print(enrichment$heatmap_plot)
#'
#' # Enrichment for experimental conditions
#' enrichment <- MorphoEnrichment(microglia, group_by = "Condition")
#'
#' # Analyze specific features only
#' enrichment <- MorphoEnrichment(microglia,
#'                               group_by = "gmm_cluster",
#'                               features = c("Area_cell", "RI", "area_ratio"))
#' }
MorphoEnrichment <- function(microface_obj,
                             group_by = "gmm_cluster",
                             features = NULL,
                             exclude_features = c("ImageNumber", "ObjectNumber", "Metadata_", "Center_X", "Center_Y"),
                             scale_features = TRUE,
                             test_method = "kruskal.test",
                             p_adjust_method = "fdr",
                             effect_size = TRUE,
                             heatmap_scale = "row",
                             heatmap_colors = c("blue", "white", "red"),
                             heatmap_title = NULL,
                             show_heatmap = TRUE,
                             verbose = TRUE) {

  if (!inherits(microface_obj, "MicroFaceV2")) {
    stop("Input must be a MicroFaceV2 object")
  }

  # Check if group_by column exists
  if (!group_by %in% colnames(microface_obj$object$metadata)) {
    stop(sprintf("Column '%s' not found in metadata. Available columns: %s",
                 group_by, paste(head(colnames(microface_obj$object$metadata), 20), collapse = ", ")))
  }

  if (verbose) {
    cat("\n", paste(rep("=", 60), collapse = ""), "\n")
    cat("MORPHOLOGICAL FEATURE ENRICHMENT ANALYSIS\n")
    cat(paste(rep("=", 60), collapse = ""), "\n")
    cat(sprintf("\nGrouping by: %s\n", group_by))
  }

  # Extract data
  groups <- microface_obj$object$metadata[[group_by]]

  # Get feature data
  if (is.null(features)) {
    # Use all numeric features from assay matrix or data
    if (!is.null(microface_obj$object$assay) && ncol(microface_obj$object$assay) > 0) {
      feature_data <- microface_obj$object$assay
    } else if (!is.null(microface_obj$object$data) && ncol(microface_obj$object$data) > 0) {
      feature_data <- microface_obj$object$data
    } else {
      stop("No feature data found in object")
    }

    # Convert to data frame if matrix
    if (is.matrix(feature_data)) {
      feature_data <- as.data.frame(feature_data)
    }

    # Remove excluded features (columns containing exclude_pattern)
    exclude_pattern <- paste(exclude_features, collapse = "|")
    keep_cols <- !grepl(exclude_pattern, colnames(feature_data), ignore.case = TRUE)
    feature_data <- feature_data[, keep_cols, drop = FALSE]

    # Keep only numeric columns - FIXED: use vapply instead of sapply
    is_numeric <- vapply(feature_data, is.numeric, logical(1))
    if (sum(is_numeric) == 0) {
      stop("No numeric features found after filtering")
    }
    feature_data <- feature_data[, is_numeric, drop = FALSE]

  } else {
    # Use specified features
    available_features <- intersect(features, colnames(microface_obj$object$data))
    if (length(available_features) == 0) {
      stop("None of the specified features found in data")
    }
    feature_data <- microface_obj$object$data[, available_features, drop = FALSE]
  }

  if (verbose) {
    cat(sprintf("  Analyzing %d morphological features\n", ncol(feature_data)))
    cat(sprintf("  Number of groups: %d\n", length(unique(groups))))
    cat(sprintf("  Total cells: %d\n", nrow(feature_data)))
  }

  # Remove NA values
  complete_cases <- stats::complete.cases(feature_data) & !is.na(groups)
  if (sum(!complete_cases) > 0) {
    if (verbose) cat(sprintf("  Removed %d cells with missing data\n", sum(!complete_cases)))
    feature_data <- feature_data[complete_cases, , drop = FALSE]
    groups <- groups[complete_cases]
  }

  # Check if we have enough cells per group
  group_counts <- table(groups)
  if (any(group_counts < 3)) {
    warning(sprintf("Some groups have very few cells: %s",
                    paste(names(group_counts[group_counts < 3]), collapse = ", ")))
  }

  # Scale features if requested
  if (scale_features) {
    if (verbose) cat("  Scaling features to mean = 0, sd = 1\n")
    feature_data_scaled <- as.data.frame(scale(feature_data))
    colnames(feature_data_scaled) <- colnames(feature_data)
  } else {
    feature_data_scaled <- feature_data
  }

  # Add group column
  df <- feature_data_scaled
  df$Group <- as.factor(groups)

  # ==========================================================================
  # 1. Enrichment Matrix (mean per feature per group)
  # ==========================================================================
  if (verbose) cat("\n[1/4] Computing enrichment matrix...\n")

  enrichment_matrix <- aggregate(
    df[, colnames(feature_data_scaled), drop = FALSE],
    by = list(Group = df$Group),
    FUN = mean,
    na.rm = TRUE
  )

  # Convert to matrix with rownames
  rownames(enrichment_matrix) <- enrichment_matrix$Group
  enrichment_matrix <- as.matrix(enrichment_matrix[, -1, drop = FALSE])

  if (verbose) {
    cat(sprintf("  Enrichment matrix: %d groups × %d features\n",
                nrow(enrichment_matrix), ncol(enrichment_matrix)))
  }

  # ==========================================================================
  # 2. Statistical Tests
  # ==========================================================================
  if (verbose) cat("\n[2/4] Performing statistical tests...\n")

  # Perform statistical tests for each feature
  stat_results <- data.frame(
    Feature = colnames(feature_data_scaled),
    statistic = NA_real_,
    p_value = NA_real_,
    method = test_method,
    stringsAsFactors = FALSE
  )

  for (i in seq_len(ncol(feature_data_scaled))) {
    feature_name <- colnames(feature_data_scaled)[i]
    feature_values <- df[[feature_name]]

    if (test_method == "kruskal.test") {
      test_result <- tryCatch({
        stats::kruskal.test(feature_values ~ df$Group)
      }, error = function(e) {
        return(NULL)
      })

      if (!is.null(test_result)) {
        stat_results$statistic[i] <- test_result$statistic
        stat_results$p_value[i] <- test_result$p.value
      }

    } else if (test_method == "anova") {
      test_result <- tryCatch({
        summary(stats::aov(feature_values ~ df$Group))[[1]]
      }, error = function(e) {
        return(NULL)
      })

      if (!is.null(test_result)) {
        stat_results$statistic[i] <- test_result$`F value`[1]
        stat_results$p_value[i] <- test_result$`Pr(>F)`[1]
      }

    } else if (test_method == "wilcox.test") {
      # For multiple groups, use Kruskal-Wallis as overall test
      test_result <- tryCatch({
        stats::kruskal.test(feature_values ~ df$Group)
      }, error = function(e) {
        return(NULL)
      })

      if (!is.null(test_result)) {
        stat_results$statistic[i] <- test_result$statistic
        stat_results$p_value[i] <- test_result$p.value
      }
    }
  }

  # Remove rows with NA p-values
  stat_results <- stat_results[!is.na(stat_results$p_value), ]

  # Adjust p-values for multiple comparisons
  stat_results$p_adjusted <- stats::p.adjust(stat_results$p_value, method = p_adjust_method)

  # Identify significant features
  significant_features <- stat_results$Feature[stat_results$p_adjusted < 0.05]

  if (verbose) {
    cat(sprintf("  Test method: %s\n", test_method))
    cat(sprintf("  P-value adjustment: %s\n", p_adjust_method))
    cat(sprintf("  Significant features (p < 0.05): %d / %d\n",
                length(significant_features), nrow(stat_results)))
  }

  # ==========================================================================
  # 3. Effect Sizes (Cohen's d - one group vs all others)
  # ==========================================================================
  effect_sizes <- NULL

  if (effect_size && nrow(enrichment_matrix) > 1) {
    if (verbose) cat("\n[3/4] Computing effect sizes (Cohen's d)...\n")

    effect_list <- list()
    group_levels <- levels(df$Group)

    for (feature in colnames(feature_data_scaled)) {
      for (grp in group_levels) {
        # Get values for this group
        this_group <- df[df$Group == grp, feature]
        # Get values for all other groups
        other_groups <- df[df$Group != grp, feature]

        # Calculate Cohen's d
        n1 <- length(this_group)
        n2 <- length(other_groups)
        sd1 <- stats::sd(this_group, na.rm = TRUE)
        sd2 <- stats::sd(other_groups, na.rm = TRUE)

        # Pooled standard deviation
        pooled_sd <- sqrt(((n1 - 1) * sd1^2 + (n2 - 1) * sd2^2) / (n1 + n2 - 2))

        if (pooled_sd > 0 && !is.na(pooled_sd)) {
          cohens_d <- (mean(this_group, na.rm = TRUE) - mean(other_groups, na.rm = TRUE)) / pooled_sd
        } else {
          cohens_d <- NA
        }

        effect_list[[length(effect_list) + 1]] <- data.frame(
          Feature = feature,
          Group = grp,
          Cohens_d = cohens_d,
          stringsAsFactors = FALSE
        )
      }
    }

    # Reshape to wide format
    effect_sizes <- do.call(rbind, effect_list)
    effect_sizes <- reshape(effect_sizes,
                            idvar = "Feature",
                            timevar = "Group",
                            direction = "wide")

    # Clean column names
    colnames(effect_sizes) <- gsub("Cohens_d\\.", "", colnames(effect_sizes))

    if (verbose) {
      cat("  Effect sizes computed for all feature-group combinations\n")
    }
  }

  # ==========================================================================
  # 4. Heatmap Visualization
  # ==========================================================================
  if (verbose) cat("\n[4/4] Creating heatmap...\n")

  heatmap_plot <- NULL

  if (show_heatmap && nrow(enrichment_matrix) > 1 && ncol(enrichment_matrix) > 1) {
    if (!requireNamespace("ggplot2", quietly = TRUE)) {
      warning("Package 'ggplot2' not installed. Cannot create heatmap.")
    } else {

      # Prepare data for heatmap
      heatmap_data <- enrichment_matrix

      # Optionally, only show significant features
      if (length(significant_features) > 0 && length(significant_features) <= 100) {
        keep_features <- intersect(significant_features, colnames(heatmap_data))
        if (length(keep_features) > 0) {
          heatmap_data <- heatmap_data[, keep_features, drop = FALSE]
          if (verbose) cat(sprintf("  Showing %d significant features in heatmap\n", ncol(heatmap_data)))
        }
      } else if (length(significant_features) > 100) {
        if (verbose) cat("  Too many significant features. Showing top 50 by variance.\n")
        feature_vars <- apply(heatmap_data, 2, var, na.rm = TRUE)
        top_features <- names(sort(feature_vars, decreasing = TRUE)[1:50])
        heatmap_data <- heatmap_data[, top_features, drop = FALSE]
      }

      # Create heatmap using ggplot2
      heatmap_df <- as.data.frame(as.table(heatmap_data))
      colnames(heatmap_df) <- c("Group", "Feature", "Enrichment")

      # Determine color limits
      max_abs <- max(abs(heatmap_df$Enrichment), na.rm = TRUE)
      if (max_abs == 0 || is.na(max_abs)) max_abs <- 1

      # Create heatmap
      heatmap_plot <- ggplot2::ggplot(heatmap_df,
                                      ggplot2::aes(x = .data$Feature,
                                                   y = .data$Group,
                                                   fill = .data$Enrichment)) +
        ggplot2::geom_tile() +
        ggplot2::scale_fill_gradient2(
          low = heatmap_colors[1],
          mid = heatmap_colors[2],
          high = heatmap_colors[3],
          midpoint = 0,
          limit = c(-max_abs, max_abs),
          name = "Enrichment\n(Z-score)"
        ) +
        ggplot2::theme_minimal() +
        ggplot2::theme(
          axis.text.x = ggplot2::element_text(angle = 45, hjust = 1, size = 8),
          axis.text.y = ggplot2::element_text(size = 10),
          axis.title = ggplot2::element_blank(),
          plot.title = ggplot2::element_text(hjust = 0.5, size = 14, face = "bold"),
          legend.position = "right"
        ) +
        ggplot2::labs(title = ifelse(is.null(heatmap_title),
                                     sprintf("Morphological Feature Enrichment\nGrouped by: %s", group_by),
                                     heatmap_title))

      # Add clustering if requested
      if (heatmap_scale == "row" && nrow(heatmap_data) > 1 && ncol(heatmap_data) > 1) {
        # Perform clustering for ordering
        if (nrow(heatmap_data) >= 2 && ncol(heatmap_data) >= 2) {
          row_order <- tryCatch({
            stats::hclust(stats::dist(heatmap_data))$order
          }, error = function(e) { 1:nrow(heatmap_data) })

          col_order <- tryCatch({
            stats::hclust(stats::dist(t(heatmap_data)))$order
          }, error = function(e) { 1:ncol(heatmap_data) })

          heatmap_plot <- heatmap_plot +
            ggplot2::scale_x_discrete(limits = colnames(heatmap_data)[col_order]) +
            ggplot2::scale_y_discrete(limits = rownames(heatmap_data)[row_order])
        }
      }

      if (show_heatmap) {
        print(heatmap_plot)
      }

      if (verbose) cat("  Heatmap created successfully\n")
    }
  }

  # ==========================================================================
  # 5. Summary Statistics
  # ==========================================================================
  summary_stats <- list(
    n_groups = length(unique(groups)),
    n_features = ncol(feature_data),
    n_cells = nrow(feature_data),
    group_sizes = table(groups),
    test_method = test_method,
    p_adjust_method = p_adjust_method,
    n_significant = length(significant_features),
    significant_features = significant_features
  )

  if (verbose) {
    cat("\n", paste(rep("=", 60), collapse = ""), "\n")
    cat("✓ ENRICHMENT ANALYSIS COMPLETE!\n")
    cat(paste(rep("=", 60), collapse = ""), "\n")
    cat(sprintf("\nSummary:\n"))
    cat(sprintf("  Groups: %d\n", summary_stats$n_groups))
    cat(sprintf("  Features analyzed: %d\n", summary_stats$n_features))
    cat(sprintf("  Significant features: %d\n", summary_stats$n_significant))
    cat("\nGroup sizes:\n")
    print(summary_stats$group_sizes)
  }

  # ==========================================================================
  # 6. Return Results
  # ==========================================================================
  return(invisible(list(
    enrichment_matrix = enrichment_matrix,
    effect_sizes = effect_sizes,
    statistics = stat_results,
    significant_features = significant_features,
    heatmap_plot = heatmap_plot,
    summary = summary_stats,
    parameters = list(
      group_by = group_by,
      scale_features = scale_features,
      test_method = test_method,
      p_adjust_method = p_adjust_method,
      heatmap_scale = heatmap_scale
    )
  )))
}

#' Plot Enrichment Heatmap
#'
#' @description Convenience function to plot the enrichment heatmap from
#' MorphoEnrichment results.
#'
#' @param enrichment_results Results from MorphoEnrichment() function
#' @param ... Additional arguments passed to print
#'
#' @return The heatmap plot (invisibly)
#' @export
#'
#' @examples
#' \dontrun{
#' results <- MorphoEnrichment(microglia)
#' PlotEnrichment(results)
#' }
PlotEnrichment <- function(enrichment_results, ...) {
  if (is.null(enrichment_results$heatmap_plot)) {
    stop("No heatmap plot found in enrichment results")
  }
  print(enrichment_results$heatmap_plot, ...)
  return(invisible(enrichment_results$heatmap_plot))
}

#' Get Top Enriched Features
#'
#' @description Extract top enriched features for each group from enrichment results.
#'
#' @param enrichment_results Results from MorphoEnrichment() function
#' @param n Number of top features to return per group. Default: 10
#' @param by Enrichment direction. Options: "both", "positive", "negative".
#'   Default: "both"
#'
#' @return Data frame with top enriched features
#' @export
#'
#' @examples
#' \dontrun{
#' results <- MorphoEnrichment(microglia)
#' top_features <- GetTopEnrichedFeatures(results, n = 5)
#' print(top_features)
#' }
GetTopEnrichedFeatures <- function(enrichment_results, n = 10, by = "both") {

  if (is.null(enrichment_results$enrichment_matrix)) {
    stop("No enrichment matrix found in results")
  }

  enrichment_mat <- enrichment_results$enrichment_matrix

  top_features_list <- list()

  for (grp in rownames(enrichment_mat)) {
    group_enrichment <- enrichment_mat[grp, ]

    if (by == "positive") {
      # Only positive enrichment
      sorted <- sort(group_enrichment[group_enrichment > 0], decreasing = TRUE)
    } else if (by == "negative") {
      # Only negative enrichment
      sorted <- sort(group_enrichment[group_enrichment < 0], decreasing = FALSE)
    } else {
      # Both positive and negative, by absolute value
      sorted <- group_enrichment[order(abs(group_enrichment), decreasing = TRUE)]
    }

    if (length(sorted) > 0) {
      top_features <- head(sorted, min(n, length(sorted)))
      top_features_list[[grp]] <- data.frame(
        Group = grp,
        Feature = names(top_features),
        Enrichment = as.numeric(top_features),
        Direction = ifelse(top_features > 0, "Up", "Down"),
        stringsAsFactors = FALSE
      )
    }
  }

  if (length(top_features_list) > 0) {
    result <- do.call(rbind, top_features_list)
    rownames(result) <- NULL
    return(result)
  } else {
    return(NULL)
  }
}
