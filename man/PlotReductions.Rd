\name{PlotReductions}
\alias{PlotReductions}
\title{Plot Reduced Dimensions with Advanced Options}
\description{
Advanced visualization of reduced dimensions (PCA, UMAP, t-SNE).
Can color points by multiple columns, size points by a variable, shape points
by a categorical variable, and create faceted plots. When \code{color_by}
contains multiple variables, creates a faceted plot showing each variable in
a separate panel.
}
\usage{
PlotReductions(microface_obj,
               reduction = "umap",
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
               facet_wrap = TRUE,
               facet_ncol = NULL,
               include_features = TRUE,
               show_legend = TRUE,
               ...)
}
\arguments{
\item{microface_obj}{A MicroFaceV2 object}

\item{reduction}{Which reduction to plot. Options: "pca", "umap", "tsne".
  Default: "umap"}

\item{color_by}{Column name(s) to color points by. Can be:
  \itemize{
    \item{Single column name (e.g., "Condition", "RI")}
    \item{Vector of column names (e.g., c("Cyto_Area", "RI")) - creates faceted plot}
  }
  If NULL, points are not colored. Default: NULL}

\item{size_by}{Column name to size points by. Points will be sized proportionally
  to this numeric variable. If NULL, all points have same size. Default: NULL}

\item{pt_size}{Base point size. Used when size_by is NULL or as minimum size
  when size_by is specified. When faceting with multiple color_by variables,
  this controls the base point size for all facets. Default: 1.5}

\item{size_range}{Range of point sizes when size_by is specified.
  Default: c(1, 6)}

\item{alpha}{Point transparency (0-1). Default: 0.7}

\item{shape_by}{Column name to shape points by. Points will have different
  shapes based on this categorical variable. Default: NULL}

\item{label}{Logical. Add labels to the plot? Default: FALSE}

\item{label_size}{Label size. Default: 4}

\item{palette}{Color palette to use. Can be:
  \itemize{
    \item{Character vector of colors}
    \item{Name of RColorBrewer palette}
    \item{"viridis", "magma", "plasma", "inferno", "cividis" for viridis palettes}
  }
  Default: NULL}

\item{plot_title}{Plot title. If NULL, automatically generated. Default: NULL}

\item{facet_wrap}{Logical. When color_by has multiple columns, create faceted
  plot? Default: TRUE}

\item{facet_ncol}{Number of columns in faceted plot. Default: NULL (auto)}

\item{include_features}{Logical. Include feature data when searching for columns?
  Default: TRUE}

\item{show_legend}{Logical. Show plot legend? Default: TRUE}

\item{...}{Additional arguments passed to ggplot2 \code{geom_point}}
}
\value{
ggplot2 object or list of ggplot2 objects. When \code{color_by} contains
multiple variables and \code{facet_wrap = TRUE}, returns a combined ggplot2
object (if patchwork is available) or a list of individual plots.
}
\examples{
\dontrun{
# Single variable coloring
PlotReductions(microglia, reduction = "umap", color_by = "Condition")

# Multiple variables (faceted plot)
PlotReductions(microglia, reduction = "tsne",
               color_by = c("Cyto_Area", "RI"))

# Size points by variable
PlotReductions(microglia, reduction = "pca",
               color_by = "Condition",
               size_by = "Area_cell",
               pt_size = 2.0,
               size_range = c(1, 8))

# Multiple aesthetics
PlotReductions(microglia, reduction = "umap",
               color_by = "RI",
               size_by = "Area_cell",
               shape_by = "Condition",
               pt_size = 1.8,
               alpha = 0.8)

# Custom palette
PlotReductions(microglia, reduction = "pca",
               color_by = "Condition",
               palette = c("red", "blue", "green"))

# Viridis palette for continuous variable
PlotReductions(microglia, reduction = "umap",
               color_by = "RI",
               palette = "viridis")

# Additional ggplot2 arguments
PlotReductions(microglia, reduction = "tsne",
               color_by = "Condition",
               pt_size = 2.0,
               shape = 16,
               stroke = 0.5)
}
}
\seealso{
\code{\link{PlotMultiple}} for a convenience function for plotting multiple
variables quickly, \code{\link{GetReductions}} to extract reduction data,
\code{\link{GetAvailableColumns}} to list available columns for plotting
}
\author{
[Your Name/Affiliation]
}
\keyword{visualization}
\keyword{plotting}
\keyword{dimensionality reduction}
