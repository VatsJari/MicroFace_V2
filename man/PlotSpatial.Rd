\name{PlotSpatial}
\alias{PlotSpatial}
\title{Plot Spatial Coordinates from MicroFaceV2 Object}
\description{
Visualize cell spatial coordinates (X and Y positions) with extensive
customization options including built-in faceting by metadata variables.
Can color points by any column from metadata or feature data, size points
by variables, shape points by categorical variables, and create faceted
plots by one or more variables. This function provides a comprehensive
interface for spatial visualization similar to \code{PlotReductions}.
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
            facet_wrap = TRUE,
            facet_ncol_old = NULL,
            include_features = TRUE,
            show_legend = TRUE,
            aspect_ratio = 1,
            scale_coords = TRUE,
            ...)
}
\arguments{
\item{microface_obj}{A MicroFaceV2 object created by \code{ProcessCellprofilerData}}

\item{x_coord}{Column name for X coordinates. Default: "Center_X_soma.1"}

\item{y_coord}{Column name for Y coordinates. Default: "Center_Y_soma.1"}

\item{color_by}{Column name(s) to color points by. Can be:
  \itemize{
    \item{Single column name (e.g., "Condition", "RI")}
    \item{Vector of column names (e.g., \code{c("Cyto_Area", "RI")}) - creates
          faceted plot showing each variable separately}
  }
  If NULL, points are not colored. Default: NULL}

\item{size_by}{Column name to size points by. Points will be sized proportionally
  to this numeric variable (e.g., larger points for cells with larger area).
  If NULL, all points have same size. Default: NULL}

\item{pt_size}{Base point size. Used when size_by is NULL or as minimum size
  when size_by is specified. Default: 1.5}

\item{size_range}{Range of point sizes when size_by is specified.
  First value is minimum size, second is maximum size. Default: c(1, 6)}

\item{alpha}{Point transparency (0-1). Default: 0.7. Lower values make points
  more transparent, useful for dense clusters.}

\item{shape_by}{Column name to shape points by. Points will have different
  shapes based on this categorical variable. Useful for distinguishing groups
  when color is already used for another variable. Default: NULL}

\item{label}{Logical. Add labels to the plot? Only works when coloring by
  a categorical variable. Labels show group names at centroid positions.
  Default: FALSE}

\item{label_size}{Label size. Default: 4}

\item{palette}{Color palette to use. Can be:
  \itemize{
    \item{Character vector of colors (e.g., \code{c("red", "blue", "green")})}
    \item{Name of RColorBrewer palette (e.g., "Set1", "Set2", "Set3")}
    \item{"viridis", "magma", "plasma", "inferno", "cividis" for viridis palettes}
  }
  For continuous variables, uses gradient scales; for categorical variables,
  uses discrete scales.}

\item{plot_title}{Plot title. If NULL, automatically generated based on
  coloring variable(s) and faceting. Default: NULL}

\item{facet_by}{Column name(s) to facet by (e.g., "ImageNumber_cell"). Creates
  separate panels for each level of this variable. Can be a single column name
  or a vector of column names for multi-dimensional faceting. This is particularly
  useful for visualizing spatial distributions across different images, conditions,
  or batches. Default: NULL}

\item{facet_type}{Type of faceting: "wrap" for facet_wrap (wraps panels into
  rectangular layout) or "grid" for facet_grid (creates grid with rows and columns).
  Use "grid" when you want to compare across two categorical variables (e.g.,
  Condition × Treatment). Default: "wrap"}

\item{facet_nrow}{Number of rows in faceted plot (for facet_wrap).
  Default: NULL (auto)}

\item{facet_ncol}{Number of columns in faceted plot (for facet_wrap).
  Default: NULL (auto)}

\item{facet_scales}{Should scales be fixed ("fixed", the default), free ("free"),
  or free in one dimension ("free_x", "free_y")? Use "free" when different
  faceting groups have very different coordinate ranges. Default: "fixed"}

\item{facet_wrap}{Logical. DEPRECATED: Use facet_type instead. When color_by has
  multiple columns, create faceted plot? Default: TRUE}

\item{aspect_ratio}{Aspect ratio of the plot (height/width). Set to NULL for
  automatic scaling based on coordinate ranges. Default: NULL (auto)}

\item{scale_coords}{Logical. DEPRECATED: Coordinates are now always shown in
  their original values. For square plots, use aspect_ratio = 1.
  Default: FALSE}

\item{facet_ncol_old}{Number of columns in faceted plot for color_by multiple
  variables. DEPRECATED: Use facet_ncol instead. Default: NULL}

\item{include_features}{Logical. Include feature data when searching for columns?
  Default: TRUE}

\item{show_legend}{Logical. Show plot legend? Default: TRUE}

\item{aspect_ratio}{Aspect ratio of the plot (height/width). Set to 1 for square
  plots, NULL for automatic scaling based on coordinate ranges. Default: 1}

\item{scale_coords}{Logical. Scale coordinates to make plot square? Useful when
  X and Y have different units or scales. When TRUE, coordinates are scaled to
  have equal ranges on both axes. Default: TRUE}

\item{...}{Additional arguments passed to ggplot2}
}
\value{
ggplot2 object. When \code{color_by} contains multiple variables and
  \code{facet_wrap = TRUE}, returns either:
  \itemize{
    \item{A combined ggplot2 object using patchwork (if patchwork is installed)}
    \item{A list of individual ggplot2 objects (if patchwork is not installed)}
  }
  When \code{facet_by} is specified, returns a ggplot2 object with faceting
  applied.
}
\details{
This function provides a comprehensive interface for spatial visualization of
microscopy data. It combines the flexibility of ggplot2 with the structured
data format of MicroFaceV2 objects.

\strong{Key Features:}
\itemize{
  \item{\strong{Spatial Coordinate Visualization}: Plot cells by their X and Y
        positions from microscopy images}
  \item{\strong{Built-in Faceting}: Easily create multi-panel plots by metadata
        variables (e.g., different images, conditions, batches)}
  \item{\strong{Multiple Variable Support}: Plot several morphological features
        simultaneously in faceted layouts}
  \item{\strong{Advanced Aesthetics}: Color, size, and shape points by different
        variables for complex visualizations}
  \item{\strong{Coordinate Scaling}: Automatic scaling of coordinates for
        consistent visualization across different scales}
}

\strong{Faceting Options:}
The \code{facet_by} parameter is particularly powerful for microscopy data:
\itemize{
  \item{\code{facet_by = "ImageNumber_cell"}: Create separate plots for each image}
  \item{\code{facet_by = c("Condition", "Batch")}: Create 2D grid of conditions × batches}
  \item{\code{facet_by = "Treatment"}: Compare different treatment groups}
}

\strong{Coordinate Handling:}
Coordinates are always displayed in their original values (e.g., pixels or
microns from the microscopy image). To create square plots while preserving
original values, use \code{aspect_ratio = 1}. The \code{scale_coords} parameter
is deprecated and no longer performs coordinate scaling.

}

\strong{Performance Tips:}
\itemize{
  \item{For datasets with many cells (>10,000), use smaller \code{pt_size} and
        lower \code{alpha} values}
  \item{When faceting by many groups, consider using \code{facet_ncol} to control
        layout and \code{facet_scales = "free"} if coordinate ranges vary greatly}
  \item{Use \code{FindSpatialCoordinates()} to discover available coordinate columns}
  \item{Use \code{PlotSpatialMultiple()} for quick exploratory analysis of
        multiple variables}
}

\strong{Dependencies:}
\itemize{
  \item{\code{ggplot2}: Required for all plotting}
  \item{\code{patchwork}: Recommended for combining multiple plots (auto-detected)}
  \item{\code{ggrepel}: Required for label placement (auto-detected)}
  \item{\code{viridisLite}: Required for viridis color scales (auto-detected)}
  \item{\code{RColorBrewer}: Required for Brewer color palettes (auto-detected)}
}
}
\examples{
\dontrun{
# Load package and process data
library(MicroFaceV2)
QuickLoad()
microglia <- ProcessCellprofilerData(soma_file, cell_file)

# ----------------------------------------------------------------------
# BASIC SPATIAL PLOTS
# ----------------------------------------------------------------------

# Basic spatial plot (no coloring)
PlotSpatial(microglia)

# Color by morphological feature
PlotSpatial(microglia, color_by = "RI")

# Color by computed feature with viridis palette
PlotSpatial(microglia, color_by = "Cyto_Area", palette = "viridis")

# ----------------------------------------------------------------------
# FACETING EXAMPLES
# ----------------------------------------------------------------------

# Facet by ImageNumber (your requested example)
PlotSpatial(microglia, color_by = "RI", facet_by = "ImageNumber_cell")

# Facet with grid layout (2D faceting)
PlotSpatial(microglia, color_by = "Condition",
            facet_by = c("Batch", "Treatment"),
            facet_type = "grid")

# Facet with wrap layout and custom columns
PlotSpatial(microglia, color_by = "RI",
            facet_by = "ImageNumber_cell",
            facet_type = "wrap",
            facet_ncol = 3)

# Facet with free scales (if images have different sizes)
PlotSpatial(microglia, color_by = "RI",
            facet_by = "ImageNumber_cell",
            facet_scales = "free")

# ----------------------------------------------------------------------
# MULTIPLE VARIABLES WITH FACETING
# ----------------------------------------------------------------------

# Multiple color variables faceted by image
PlotSpatial(microglia,
            color_by = c("Cyto_Area", "RI", "area_ratio"),
            facet_by = "ImageNumber_cell",
            facet_ncol = 2)

# ----------------------------------------------------------------------
# ADVANCED AESTHETICS
# ----------------------------------------------------------------------

# Size points by area, color by RI, facet by image
PlotSpatial(microglia,
            color_by = "RI",
            size_by = "Area_cell",
            facet_by = "ImageNumber_cell",
            size_range = c(0.5, 8))

# Multiple aesthetics with faceting
PlotSpatial(microglia,
            color_by = "Cyto_Area",
            size_by = "Perimeter_cell",
            shape_by = "Condition",
            facet_by = "Batch",
            alpha = 0.6,
            palette = "plasma")

# ----------------------------------------------------------------------
# CUSTOM COORDINATE COLUMNS
# ----------------------------------------------------------------------

# Use different coordinate columns
PlotSpatial(microglia,
            x_coord = "Center_X_cell",
            y_coord = "Center_Y_cell",
            color_by = "Perimeter_cell",
            facet_by = "ImageNumber_cell")

# ----------------------------------------------------------------------
# USING CONVENIENCE FUNCTIONS
# ----------------------------------------------------------------------

# Quick multi-variable plot
PlotSpatialMultiple(microglia,
                    variables = c("Cyto_Area", "RI", "area_ratio"),
                    facet_by = "ImageNumber_cell",
                    ncol = 2)

# Discover available coordinates
coords <- FindSpatialCoordinates(microglia)
PlotSpatial(microglia,
            x_coord = coords$x_coordinates[1],
            y_coord = coords$y_coordinates[1],
            color_by = "RI",
            facet_by = "ImageNumber_cell")
}
}
\seealso{
\code{\link{PlotSpatialMultiple}} for quick multi-variable plotting,
\code{\link{FindSpatialCoordinates}} to discover available coordinate columns,
\code{\link{PlotReductions}} for dimensionality reduction visualizations,
\code{\link{GetAvailableColumns}} to discover available plotting columns,
\code{\link{AddMetaData}} to add metadata for faceting variables
}
\author{
MicroFaceV2 Package Developers
}
