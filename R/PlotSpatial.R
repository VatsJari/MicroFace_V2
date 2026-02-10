#' Plot Spatial Coordinates from MicroFaceV2 Object
#'
#' @description Visualize cell spatial coordinates (X and Y positions) with
#' extensive customization options including built-in faceting by metadata variables.
#' Can color points by any column from metadata or feature data, size points
#' by variables, shape points by categorical variables, and create faceted
#' plots by one or more variables. This function provides a comprehensive
#' interface for spatial visualization similar to \code{PlotReductions}.
#'
#' @param microface_obj A MicroFaceV2 object
#' @param x_coord Column name for X coordinates. Default: "Center_X_soma.1"
#' @param y_coord Column name for Y coordinates. Default: "Center_Y_soma.1"
#' @param color_by Column name(s) to color points by. Can be:
#'   \itemize{
#'     \item{Single column name (e.g., "Condition", "RI")}
#'     \item{Vector of column names (e.g., c("Cyto_Area", "RI")) - creates faceted plot}
#'   }
#'   If NULL, points are not colored. Default: NULL
#' @param size_by Column name to size points by. Points will be sized proportionally
#'   to this numeric variable. If NULL, all points have same size. Default: NULL
#' @param pt_size Base point size. Used when size_by is NULL or as minimum size
#'   when size_by is specified. Default: 1.5
#' @param size_range Range of point sizes when size_by is specified.
#'   Default: c(1, 6)
#' @param alpha Point transparency (0-1). Default: 0.7
#' @param shape_by Column name to shape points by. Points will have different
#'   shapes based on this categorical variable. Default: NULL
#' @param label Logical. Add labels to the plot? Default: FALSE
#' @param label_size Label size. Default: 4
#' @param palette Color palette to use. Can be:
#'   \itemize{
#'     \item{Character vector of colors}
#'     \item{Name of RColorBrewer palette}
#'     \item{"viridis", "magma", "plasma", "inferno", "cividis" for viridis palettes}
#'   }
#' @param plot_title Plot title. If NULL, automatically generated. Default: NULL
#' @param facet_by Column name(s) to facet by (e.g., "ImageNumber_cell"). Creates
#'   separate panels for each level of this variable. Can be a single column name
#'   or a vector of column names for multi-dimensional faceting.
#'   Default: NULL
#' @param facet_type Type of faceting: "wrap" for facet_wrap (wraps panels into
#'   rectangular layout) or "grid" for facet_grid (creates grid with rows and columns).
#'   Default: "wrap"
#' @param facet_nrow Number of rows in faceted plot (for facet_wrap).
#'   Default: NULL (auto)
#' @param facet_ncol Number of columns in faceted plot (for facet_wrap).
#'   Default: NULL (auto)
#' @param facet_scales Should scales be fixed ("fixed", the default), free ("free"),
#'   or free in one dimension ("free_x", "free_y")? Default: "fixed"
#' @param facet_wrap Logical. DEPRECATED: Use facet_type instead. When color_by has
#'   multiple columns, create faceted plot? Default: TRUE
#' @param facet_ncol_old Number of columns in faceted plot for color_by multiple
#'   variables. DEPRECATED: Use facet_ncol instead. Default: NULL
#' @param include_features Logical. Include feature data when searching for columns?
#'   Default: TRUE
#' @param show_legend Logical. Show plot legend? Default: TRUE
#' @param aspect_ratio Aspect ratio of the plot (height/width). Set to NULL for
#'   automatic scaling based on coordinate ranges. Default: NULL (auto)
#' @param scale_coords Logical. DEPRECATED: Coordinates are now always shown in
#'   their original values. For square plots, use aspect_ratio = 1.
#'   Default: FALSE
#' @param ... Additional arguments passed to ggplot2
#'
#' @return ggplot2 object
#' @export
#'
#' @examples
#' \dontrun{
#' # Basic spatial plot with original coordinates
#' PlotSpatial(microglia)
#'
#' # Facet by ImageNumber with original coordinates
#' PlotSpatial(microglia, color_by = "RI", facet_by = "ImageNumber_cell")
#' }
PlotSpatial <- function(microface_obj,
                        x_coord = "Center_X_soma.1",
                        y_coord = "Center_Y_soma.1",
                        color_by = NULL,
                        size_by = NULL,
                        pt_size = 0.5,
                        size_range = c(1, 6),
                        alpha = 0.7,
                        shape_by = NULL,
                        label = FALSE,
                        label_size = 4,
                        palette = NULL,
                        plot_title = NULL,
                        facet_by = NULL,
                        facet_type = "wrap",
                        facet_nrow = NULL,
                        facet_ncol = NULL,
                        facet_scales = "fixed",
                        facet_wrap = TRUE,
                        facet_ncol_old = NULL,
                        include_features = TRUE,
                        show_legend = TRUE,
                        aspect_ratio = NULL,
                        scale_coords = FALSE,
                        ...) {

  if (!inherits(microface_obj, "MicroFaceV2")) {
    stop("Input must be a MicroFaceV2 object")
  }

  # Check if ggplot2 is available
  if (!requireNamespace("ggplot2", quietly = TRUE)) {
    stop("Package 'ggplot2' is required for plotting. Please install it: install.packages('ggplot2')")
  }

  # Warning for deprecated parameter
  if (scale_coords) {
    warning("Parameter 'scale_coords' is deprecated. Coordinates are now always shown in their original values. Use aspect_ratio = 1 for square plots.")
  }

  # Store color_by in a variable that won't be overwritten
  color_by_input <- color_by

  # Handle deprecated parameters
  if (!is.null(facet_ncol_old)) {
    warning("Parameter 'facet_ncol_old' is deprecated. Use 'facet_ncol' instead.")
    if (is.null(facet_ncol)) {
      facet_ncol <- facet_ncol_old
    }
  }

  # Get metadata and features
  metadata <- microface_obj$object$metadata

  # Check if coordinate columns exist
  if (!x_coord %in% colnames(metadata)) {
    similar_x <- grep("Center.*X|X.*Center", colnames(metadata),
                      ignore.case = TRUE, value = TRUE)
    if (length(similar_x) > 0) {
      stop(sprintf("Column '%s' not found in metadata. Similar columns: %s",
                   x_coord, paste(similar_x, collapse = ", ")))
    } else {
      stop(sprintf("Column '%s' not found in metadata. Available columns: %s",
                   x_coord, paste(head(colnames(metadata), 20), collapse = ", ")))
    }
  }

  if (!y_coord %in% colnames(metadata)) {
    similar_y <- grep("Center.*Y|Y.*Center", colnames(metadata),
                      ignore.case = TRUE, value = TRUE)
    if (length(similar_y) > 0) {
      stop(sprintf("Column '%s' not found in metadata. Similar columns: %s",
                   y_coord, paste(similar_y, collapse = ", ")))
    } else {
      stop(sprintf("Column '%s' not found in metadata. Available columns: %s",
                   y_coord, paste(head(colnames(metadata), 20), collapse = ", ")))
    }
  }

  # Create plot data with ORIGINAL coordinates (no scaling)
  plot_data <- data.frame(
    X = metadata[[x_coord]],
    Y = metadata[[y_coord]],
    row.names = rownames(metadata)
  )

  # Keep original column names for plotting
  x_coord_plot <- "X"
  y_coord_plot <- "Y"
  x_lab <- x_coord
  y_lab <- y_coord

  # Add metadata
  plot_data <- cbind(plot_data, metadata)

  # Add features if requested
  if (include_features && !is.null(microface_obj$object$data)) {
    plot_data <- cbind(plot_data, microface_obj$object$data)
  }

  # Add computed features if available
  if (include_features && !is.null(microface_obj$object$computed_features)) {
    # Only add computed features not already in plot_data
    computed_not_in_data <- setdiff(colnames(microface_obj$object$computed_features),
                                    colnames(plot_data))
    if (length(computed_not_in_data) > 0) {
      plot_data <- cbind(plot_data,
                         microface_obj$object$computed_features[, computed_not_in_data, drop = FALSE])
    }
  }

  # ==========================================================================
  # CASE 1: Multiple color_by variables (creates faceted plot by color variables)
  # ==========================================================================
  if (!is.null(color_by_input) && length(color_by_input) > 1) {

    # Validate all color_by columns exist
    missing_cols <- setdiff(color_by_input, colnames(plot_data))
    if (length(missing_cols) > 0) {
      available <- GetAvailableColumns(microface_obj, categories = "all")
      similar_cols <- lapply(missing_cols, function(col) {
        grep(col, available$all_columns, ignore.case = TRUE, value = TRUE)
      })

      stop(sprintf(
        "Some columns not found: %s\nSimilar columns: %s",
        paste(missing_cols, collapse = ", "),
        paste(unlist(similar_cols), collapse = ", ")
      ))
    }

    if (facet_wrap) {
      # Create faceted plot by color variables
      plots <- lapply(color_by_input, function(var) {
        p <- create_spatial_single_plot(
          plot_data = plot_data,
          x_coord = x_coord_plot,
          y_coord = y_coord_plot,
          color_by = var,
          size_by = size_by,
          pt_size = pt_size,
          size_range = size_range,
          alpha = alpha,
          shape_by = shape_by,
          label = label,
          label_size = label_size,
          palette = palette,
          plot_title = NULL,
          show_legend = show_legend,
          ...
        )

        # Add faceting by facet_by if specified
        if (!is.null(facet_by)) {
          p <- add_faceting(p, plot_data, facet_by, facet_type,
                            facet_nrow, facet_ncol, facet_scales)
        }

        return(p)
      })

      # Combine with patchwork if available
      if (requireNamespace("patchwork", quietly = TRUE)) {
        combined_plot <- patchwork::wrap_plots(plots, ncol = facet_ncol)

        # Add overall title
        if (is.null(plot_title)) {
          plot_title <- "Spatial Plot - Multiple Variables"
          if (!is.null(facet_by)) {
            plot_title <- paste(plot_title, "Faceted by", paste(facet_by, collapse = ", "))
          }
        }
        combined_plot <- combined_plot +
          patchwork::plot_annotation(title = plot_title)

        # Add axis labels to combined plot
        combined_plot <- combined_plot &
          ggplot2::xlab(x_lab) &
          ggplot2::ylab(y_lab)

        # Add aspect ratio if specified
        if (!is.null(aspect_ratio)) {
          combined_plot <- combined_plot &
            ggplot2::coord_fixed(ratio = aspect_ratio)
        }

        return(combined_plot)

      } else {
        # Return list of plots if patchwork not available
        warning("Package 'patchwork' not installed. Returning list of individual plots.")
        names(plots) <- color_by_input
        return(plots)
      }

    } else {
      # Create overlaid plot with multiple colors (not recommended)
      warning("Multiple color_by variables without faceting may produce confusing plots.")

      # Create base plot
      p <- ggplot2::ggplot(plot_data,
                           ggplot2::aes(x = .data[[x_coord_plot]],
                                        y = .data[[y_coord_plot]]))

      # Add points for each variable
      for (i in seq_along(color_by_input)) {
        var <- color_by_input[i]

        # Create subset data for this variable
        subset_data <- plot_data[!is.na(plot_data[[var]]), ]

        # Add geom_point for this variable
        p <- p + ggplot2::geom_point(
          data = subset_data,
          ggplot2::aes(color = .data[[var]]),
          size = pt_size,
          alpha = alpha * 0.7,
          show.legend = show_legend
        )
      }

      # Add faceting if requested
      if (!is.null(facet_by)) {
        p <- add_faceting(p, plot_data, facet_by, facet_type,
                          facet_nrow, facet_ncol, facet_scales)
      }

      # Add labels and theme
      p <- add_spatial_plot_labels(p, plot_title, color_by_input, x_lab, y_lab)
      p <- apply_spatial_plot_theme(p, show_legend)

      # Add aspect ratio
      if (!is.null(aspect_ratio)) {
        p <- p + ggplot2::coord_fixed(ratio = aspect_ratio)
      }

      return(p)
    }

  } else {
    # ========================================================================
    # CASE 2: Single color_by variable or no color_by
    # ========================================================================

    # If color_by is a vector of length 1, extract the single value
    if (!is.null(color_by_input) && length(color_by_input) == 1) {
      color_by_single <- color_by_input[1]
    } else {
      color_by_single <- color_by_input
    }

    # Create the base plot
    p <- create_spatial_single_plot(
      plot_data = plot_data,
      x_coord = x_coord_plot,
      y_coord = y_coord_plot,
      color_by = color_by_single,
      size_by = size_by,
      pt_size = pt_size,
      size_range = size_range,
      alpha = alpha,
      shape_by = shape_by,
      label = label,
      label_size = label_size,
      palette = palette,
      plot_title = plot_title,
      show_legend = show_legend,
      ...
    )

    # Add faceting if requested
    if (!is.null(facet_by)) {
      p <- add_faceting(p, plot_data, facet_by, facet_type,
                        facet_nrow, facet_ncol, facet_scales)
    }

    # Add axis labels
    p <- p + ggplot2::xlab(x_lab) + ggplot2::ylab(y_lab)

    # Apply aspect ratio (but preserve original values)
    if (!is.null(aspect_ratio)) {
      p <- p + ggplot2::coord_fixed(ratio = aspect_ratio)
    }

    return(p)
  }
}

#' Helper function to create a single spatial plot
#' @noRd
create_spatial_single_plot <- function(plot_data,
                                       x_coord,
                                       y_coord,
                                       color_by = NULL,
                                       size_by = NULL,
                                       pt_size = 1.5,
                                       size_range = c(1, 6),
                                       alpha = 0.7,
                                       shape_by = NULL,
                                       label = FALSE,
                                       label_size = 4,
                                       palette = NULL,
                                       plot_title = NULL,
                                       show_legend = TRUE,
                                       ...) {

  # Create base plot with aesthetics
  if (!is.null(color_by) && !is.null(size_by) && !is.null(shape_by)) {
    # All three aesthetics
    p <- ggplot2::ggplot(plot_data,
                         ggplot2::aes(x = .data[[x_coord]],
                                      y = .data[[y_coord]],
                                      color = .data[[color_by]],
                                      size = .data[[size_by]],
                                      shape = as.factor(.data[[shape_by]])))

  } else if (!is.null(color_by) && !is.null(size_by)) {
    # Color and size
    p <- ggplot2::ggplot(plot_data,
                         ggplot2::aes(x = .data[[x_coord]],
                                      y = .data[[y_coord]],
                                      color = .data[[color_by]],
                                      size = .data[[size_by]]))

  } else if (!is.null(color_by) && !is.null(shape_by)) {
    # Color and shape
    p <- ggplot2::ggplot(plot_data,
                         ggplot2::aes(x = .data[[x_coord]],
                                      y = .data[[y_coord]],
                                      color = .data[[color_by]],
                                      shape = as.factor(.data[[shape_by]])))

  } else if (!is.null(size_by) && !is.null(shape_by)) {
    # Size and shape
    p <- ggplot2::ggplot(plot_data,
                         ggplot2::aes(x = .data[[x_coord]],
                                      y = .data[[y_coord]],
                                      size = .data[[size_by]],
                                      shape = as.factor(.data[[shape_by]])))

  } else if (!is.null(color_by)) {
    # Color only
    p <- ggplot2::ggplot(plot_data,
                         ggplot2::aes(x = .data[[x_coord]],
                                      y = .data[[y_coord]],
                                      color = .data[[color_by]]))

  } else if (!is.null(size_by)) {
    # Size only
    p <- ggplot2::ggplot(plot_data,
                         ggplot2::aes(x = .data[[x_coord]],
                                      y = .data[[y_coord]],
                                      size = .data[[size_by]]))

  } else if (!is.null(shape_by)) {
    # Shape only
    p <- ggplot2::ggplot(plot_data,
                         ggplot2::aes(x = .data[[x_coord]],
                                      y = .data[[y_coord]],
                                      shape = as.factor(.data[[shape_by]])))

  } else {
    # No aesthetics
    p <- ggplot2::ggplot(plot_data,
                         ggplot2::aes(x = .data[[x_coord]],
                                      y = .data[[y_coord]]))
  }

  # Add points with appropriate aesthetics and size control
  if (!is.null(color_by) || !is.null(size_by) || !is.null(shape_by)) {
    # With some aesthetics - need to handle size specially

    if (!is.null(size_by)) {
      # When size_by is specified, points are sized by variable
      p <- p + ggplot2::geom_point(alpha = alpha, show.legend = show_legend)
    } else {
      # When no size_by, use pt_size
      p <- p + ggplot2::geom_point(size = pt_size, alpha = alpha, show.legend = show_legend)
    }

  } else {
    # No aesthetics - plain points with pt_size
    p <- p + ggplot2::geom_point(size = pt_size, alpha = alpha, color = "black")
  }

  # Apply scales based on aesthetics
  p <- apply_spatial_scales(p, color_by, size_by, shape_by, size_range, palette, plot_data)

  # Add labels if requested
  if (label && !is.null(color_by) && is_spatial_categorical(plot_data[[color_by]])) {
    p <- add_spatial_labels(p, plot_data, x_coord, y_coord, color_by, label_size)
  }

  # Add title and theme
  p <- add_spatial_plot_labels(p, plot_title, color_by)
  p <- apply_spatial_plot_theme(p, show_legend)

  return(p)
}

#' Helper function to add faceting to a plot
#' @noRd
add_faceting <- function(p, plot_data, facet_by, facet_type = "wrap",
                         facet_nrow = NULL, facet_ncol = NULL,
                         facet_scales = "fixed") {

  # Validate facet_by columns exist
  missing_facet_cols <- setdiff(facet_by, colnames(plot_data))
  if (length(missing_facet_cols) > 0) {
    stop(sprintf("Facet columns not found: %s",
                 paste(missing_facet_cols, collapse = ", ")))
  }

  # Create formula for faceting
  if (length(facet_by) == 1) {
    # Single variable
    facet_formula <- as.formula(paste("~", facet_by))
  } else {
    # Multiple variables for facet_grid
    if (facet_type == "grid" && length(facet_by) == 2) {
      # Two variables: rows ~ columns
      facet_formula <- as.formula(paste(facet_by[1], "~", facet_by[2]))
    } else {
      # Multiple variables: combine with +
      facet_formula <- as.formula(paste("~", paste(facet_by, collapse = " + ")))
    }
  }

  # Apply faceting
  if (facet_type == "grid") {
    p <- p + ggplot2::facet_grid(facet_formula, scales = facet_scales)
  } else if (facet_type == "wrap") {
    p <- p + ggplot2::facet_wrap(facet_formula,
                                 nrow = facet_nrow,
                                 ncol = facet_ncol,
                                 scales = facet_scales)
  } else {
    stop("facet_type must be 'grid' or 'wrap'")
  }

  return(p)
}

#' Helper function to check if a variable is categorical for spatial plots
#' @noRd
is_spatial_categorical <- function(x) {
  return(is.factor(x) || is.character(x) || is.logical(x))
}

#' Helper function to apply appropriate scales for spatial plots
#' @noRd
apply_spatial_scales <- function(p, color_by, size_by, shape_by, size_range, palette, plot_data) {

  # Color scale
  if (!is.null(color_by)) {
    color_data <- plot_data[[color_by]]
    is_numeric_color <- is.numeric(color_data)

    if (is_numeric_color) {
      # Continuous color scale
      if (!is.null(palette)) {
        if (palette %in% c("viridis", "magma", "plasma", "inferno", "cividis")) {
          if (requireNamespace("viridisLite", quietly = TRUE)) {
            p <- p + ggplot2::scale_color_viridis_c(option = palette)
          }
        } else if (length(palette) == 1 && requireNamespace("RColorBrewer", quietly = TRUE) &&
                   palette %in% rownames(RColorBrewer::brewer.pal.info)) {
          p <- p + ggplot2::scale_color_distiller(palette = palette)
        } else if (is.character(palette)) {
          p <- p + ggplot2::scale_color_gradientn(colors = palette)
        }
      } else {
        # Default viridis for continuous
        if (requireNamespace("viridisLite", quietly = TRUE)) {
          p <- p + ggplot2::scale_color_viridis_c()
        } else {
          p <- p + ggplot2::scale_color_gradient(low = "blue", high = "red")
        }
      }
    } else {
      # Categorical color scale
      if (!is.null(palette)) {
        if (length(palette) == 1 && requireNamespace("RColorBrewer", quietly = TRUE) &&
            palette %in% rownames(RColorBrewer::brewer.pal.info)) {
          n_colors <- length(unique(color_data))
          max_colors <- RColorBrewer::brewer.pal.info[palette, "maxcolors"]
          if (n_colors <= max_colors) {
            p <- p + ggplot2::scale_color_brewer(palette = palette)
          } else {
            warning(sprintf("Too many categories (%d) for palette '%s' (max %d). Using default.",
                            n_colors, palette, max_colors))
            p <- p + ggplot2::scale_color_discrete()
          }
        } else if (is.character(palette)) {
          if (length(palette) >= length(unique(color_data))) {
            p <- p + ggplot2::scale_color_manual(values = palette)
          } else {
            warning("Not enough colors in palette. Using default.")
            p <- p + ggplot2::scale_color_discrete()
          }
        }
      } else {
        # Default discrete palette
        p <- p + ggplot2::scale_color_discrete()
      }
    }
  }

  # Size scale
  if (!is.null(size_by)) {
    p <- p + ggplot2::scale_size(range = size_range)
  }

  # Shape scale
  if (!is.null(shape_by)) {
    p <- p + ggplot2::scale_shape_discrete()
  }

  return(p)
}

#' Helper function to add labels to spatial plot
#' @noRd
add_spatial_labels <- function(p, plot_data, x_coord, y_coord, color_by, label_size) {
  if (requireNamespace("ggrepel", quietly = TRUE)) {
    # Calculate centroids for each group
    centroids <- tryCatch({
      aggregate(plot_data[, c(x_coord, y_coord)],
                by = list(group = plot_data[[color_by]]),
                FUN = mean)
    }, error = function(e) {
      warning("Could not calculate centroids for labels: ", e$message)
      return(NULL)
    })

    if (!is.null(centroids)) {
      p <- p + ggrepel::geom_label_repel(
        data = centroids,
        ggplot2::aes(x = .data[[x_coord]], y = .data[[y_coord]], label = group),
        size = label_size,
        box.padding = 0.5,
        point.padding = 0.5
      )
    }
  } else {
    warning("Package 'ggrepel' not installed. Labels will not be added.")
  }
  return(p)
}

#' Helper function to add plot labels for spatial plot
#' @noRd
add_spatial_plot_labels <- function(p, plot_title, color_by = NULL, x_lab = NULL, y_lab = NULL) {
  if (is.null(plot_title)) {
    plot_title <- "Spatial Distribution"
    if (!is.null(color_by)) {
      if (length(color_by) == 1) {
        plot_title <- paste(plot_title, "- Colored by", color_by)
      } else if (length(color_by) > 1) {
        plot_title <- paste(plot_title, "- Multiple Variables")
      }
    }
  }

  p <- p + ggplot2::ggtitle(plot_title)

  # Add axis labels if provided
  if (!is.null(x_lab)) {
    p <- p + ggplot2::xlab(x_lab)
  }
  if (!is.null(y_lab)) {
    p <- p + ggplot2::ylab(y_lab)
  }

  return(p)
}

#' Helper function to apply plot theme for spatial plot
#' @noRd
apply_spatial_plot_theme <- function(p, show_legend, aspect_ratio = NULL) {
  p <- p + ggplot2::theme_minimal() +
    ggplot2::theme(
      plot.title = ggplot2::element_text(hjust = 0.5, size = 10, face = "bold"),
      axis.title = ggplot2::element_text(size = 12),
      axis.text = ggplot2::element_text(size = 10),
      legend.title = ggplot2::element_text(size = 10),
      legend.text = ggplot2::element_text(size = 9),
      panel.grid = ggplot2::element_blank(),
      panel.border = ggplot2::element_rect(fill = NA, color = "black", linewidth = 0.5),
      legend.position = if (show_legend) "right" else "none"
    )

  return(p)
}

#' Quick Spatial Multi-Variable Plot
#'
#' @description Convenience function for plotting multiple variables on spatial
#' coordinates quickly using faceted plots.
#'
#' @param microface_obj A MicroFaceV2 object
#' @param x_coord Column name for X coordinates. Default: "Center_X_soma.1"
#' @param y_coord Column name for Y coordinates. Default: "Center_Y_soma.1"
#' @param variables Vector of variable names to plot
#' @param facet_by Column name(s) to facet by. Default: NULL
#' @param ncol Number of columns in faceted plot
#' @param ... Additional arguments passed to PlotSpatial
#'
#' @return ggplot2 object
#' @export
#'
#' @examples
#' \dontrun{
#' # Plot multiple morphological features spatially
#' PlotSpatialMultiple(microglia,
#'                     variables = c("Cyto_Area", "RI", "area_ratio"))
#' }
PlotSpatialMultiple <- function(microface_obj,
                                x_coord = "Center_X_soma.1",
                                y_coord = "Center_Y_soma.1",
                                variables,
                                facet_by = NULL,
                                ncol = NULL,
                                ...) {

  PlotSpatial(microface_obj,
              x_coord = x_coord,
              y_coord = y_coord,
              color_by = variables,
              facet_by = facet_by,
              facet_ncol = ncol,
              ...)
}

#' Find Available Spatial Coordinates
#'
#' @description Helper function to discover available spatial coordinate columns
#' in the metadata.
#'
#' @param microface_obj A MicroFaceV2 object
#' @param pattern Regex pattern to filter coordinate names
#'
#' @return List of coordinate column names
#' @export
#'
#' @examples
#' \dontrun{
#' # Find all coordinate columns
#' FindSpatialCoordinates(microglia)
#'
#' # Find X coordinate columns
#' FindSpatialCoordinates(microglia, pattern = ".*X.*")
#' }
FindSpatialCoordinates <- function(microface_obj, pattern = NULL) {

  if (!inherits(microface_obj, "MicroFaceV2")) {
    stop("Input must be a MicroFaceV2 object")
  }

  metadata_cols <- colnames(microface_obj$object$metadata)

  # Common patterns for spatial coordinates
  coord_patterns <- c(
    "Center", "X", "Y", "Location", "Position",
    "Coordinate", "centroid", "position"
  )

  # Find columns matching any pattern
  coord_cols <- unique(unlist(lapply(coord_patterns, function(p) {
    grep(p, metadata_cols, ignore.case = TRUE, value = TRUE)
  })))

  # Apply user pattern if provided
  if (!is.null(pattern)) {
    coord_cols <- grep(pattern, coord_cols, value = TRUE)
  }

  # Separate X and Y coordinates
  x_cols <- grep("X|Height|Width", coord_cols, ignore.case = TRUE, value = TRUE)
  y_cols <- grep("Y|Length|Depth", coord_cols, ignore.case = TRUE, value = TRUE)
  other_cols <- setdiff(coord_cols, c(x_cols, y_cols))

  # Print summary
  cat("Available Spatial Coordinates:\n")
  cat("=============================\n")
  cat(sprintf("X coordinates (%d): %s\n",
              length(x_cols),
              paste(x_cols, collapse = ", ")))
  cat(sprintf("Y coordinates (%d): %s\n",
              length(y_cols),
              paste(y_cols, collapse = ", ")))
  if (length(other_cols) > 0) {
    cat(sprintf("Other spatial columns (%d): %s\n",
                length(other_cols),
                paste(other_cols, collapse = ", ")))
  }

  # Return structured list
  invisible(list(
    x_coordinates = x_cols,
    y_coordinates = y_cols,
    other_spatial = other_cols,
    all_coordinates = coord_cols
  ))
}
