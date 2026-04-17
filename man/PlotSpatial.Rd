\name{PlotSpatial}
\alias{PlotSpatial}
\title{Plot Spatial Coordinates from MicroFaceV2 Object}
\description{
Visualize cell spatial coordinates (X and Y positions) with extensive
customization options including built-in faceting by metadata variables.
Can color points by any column from metadata or feature data, including
cluster assignments from GMM or K-means clustering.

This function provides a comprehensive interface for spatial visualization
similar to \code{\link{PlotReductions}} but for original spatial coordinates.
}
\usage{
PlotSpatial(microface_obj,
            x_coord = "Center_X_soma.1",
            y_coord = "Center_Y_soma.1",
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
            facet_by = NULL,
            facet_type = "wrap",
            facet_nrow = NULL,
            facet_ncol = NULL,
            facet_scales = "fixed",
            include_features = TRUE,
            show_legend = TRUE,
            aspect_ratio = NULL,
            ...)
}
\arguments{
\item{microface_obj}{A MicroFaceV2 object}

\item{x_coord}{Column name for X coordinates. Default: "Center_X_soma.1"}

\item{y_coord}{Column name for Y coordinates. Default: "Center_Y_soma.1"}

\item{color_by}{Column name(s) to color points by. Can be:
  \itemize{
    \item{Single column name (e.g., "Condition", "RI", "gmm_cluster")}
    \item{Vector of column names (e.g., c("Cyto_Area", "RI")) - creates faceted plot}
  }
  If NULL, points are not colored. Default: NULL}

\item{size_by}{Column name to size points by. Points will be sized proportionally
  to this numeric variable. If NULL, all points have same size. Default: NULL}

\item{pt_size}{Base point size. Used when size_by is NULL or as minimum size
  when size_by is specified. Default: 1.5}

\item{size_range}{Range of point sizes when size_by is specified.
  Default: c(1, 6)}

\item{alpha}{Point transparency (0-1). Default: 0.7}

\item{shape_by}{Column name to shape points by. Points will have different
  shapes based on this categorical variable. Default: NULL}

\item{label}{Logical. Add centroid labels to the plot? Only works for
  categorical variables. Default: FALSE}

\item{label_size}{Label size. Default: 4}

\item{palette}{Color palette to use. Can be:
  \itemize{
    \item{Character vector of colors}
    \item{Name of RColorBrewer palette (e.g., "Set1", "Dark2")}
    \item{"viridis", "magma", "plasma", "inferno", "cividis" for viridis palettes}
  }
  Default: NULL}

\item{plot_title}{Plot title. If NULL, automatically generated. Default: NULL}

\item{facet_by}{Column name(s) to facet by (e.g., "ImageNumber_cell", "gmm_cluster").
  Creates separate panels for each level of this variable. Can be a single column name
  or a vector of column names for multi-dimensional faceting.
  Default: NULL}

\item{facet_type}{Type of faceting: "wrap" for facet_wrap (wraps panels into
  rectangular layout) or "grid" for facet_grid (creates grid with rows and columns).
  Default: "wrap"}

\item{facet_nrow}{Number of rows in faceted plot (for facet_wrap).
  Default: NULL (auto)}

\item{facet_ncol}{Number of columns in faceted plot (for facet_wrap).
  Default: NULL (auto)}

\item{facet_scales}{Should scales be fixed ("fixed", the default), free ("free"),
  or free in one dimension ("free_x", "free_y")? Default: "fixed"}

\item{include_features}{Logical. Include feature data when searching for columns?
  Default: TRUE}

\item{show_legend}{Logical. Show plot legend? Default: TRUE}

\item{aspect_ratio}{Aspect ratio of the plot (height/width). Set to NULL for
  automatic scaling based on coordinate ranges. Default: NULL}

\item{...}{Additional arguments passed to ggplot2 \code{geom_point}}
}
\value{
ggplot2 object. When \code{color_by} contains multiple variables, returns a
combined ggplot2 object (if patchwork is available) or a list of individual plots.
}
\examples{
\dontrun{
# Basic spatial plot
PlotSpatial(microglia)

# Color by GMM clusters
PlotSpatial(microglia, color_by = "gmm_cluster", pt_size = 1.5)

# Color by K-means clusters
PlotSpatial(microglia, color_by = "kmeans_cluster", pt_size = 1.5)

# Show classification uncertainty spatially
PlotSpatial(microglia, color_by = "gmm_uncertainty",
            palette = "viridis", pt_size = 1.5)

# Facet by cluster to see spatial distribution of each cluster
PlotSpatial(microglia, color_by = "gmm_cluster",
            facet_by = "gmm_cluster", pt_size = 1.2)

# Facet by experimental condition
PlotSpatial(microglia, color_by = "gmm_cluster",
            facet_by = "Condition", pt_size = 1.2)

# Color by morphological feature
PlotSpatial(microglia, color_by = "Area_cell",
            palette = "plasma", pt_size = 1.5)

# Size points by cell area
PlotSpatial(microglia, color_by = "gmm_cluster",
            size_by = "Area_cell", pt_size = 1.0, size_range = c(1, 6))

# Multiple variables (faceted plot)
PlotSpatial(microglia, color_by = c("Area_cell", "RI", "gmm_cluster"),
            pt_size = 1.2, facet_ncol = 2)

# Custom aspect ratio for square plots
PlotSpatial(microglia, color_by = "gmm_cluster",
            aspect_ratio = 1, pt_size = 1.5)
}
}
\seealso{
\code{\link{ClusterCells}} for generating cluster assignments,
\code{\link{PlotReductions}} for dimensionality reduction plots,
\code{\link{GetReductions}} to extract data,
\code{\link{GetAvailableColumns}} to list available columns
}
\author{
MicroFaceV2 Package Developers
}
\keyword{visualization}
\keyword{plotting}
\keyword{spatial}
\keyword{clustering}
