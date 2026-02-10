\name{PlotMultiple}
\alias{PlotMultiple}
\title{Quick Multi-Variable Plot for Reductions}
\description{
Convenience function for plotting multiple variables quickly
using faceted plots for dimensionality reductions.
}
\usage{
PlotMultiple(microface_obj,
             reduction = "umap",
             variables,
             ncol = NULL,
             pt_size = 1.5,
             ...)
}
\arguments{
\item{microface_obj}{A MicroFaceV2 object}

\item{reduction}{Which reduction to plot. Options: "pca", "umap", "tsne".}

\item{variables}{Vector of variable names to plot}

\item{ncol}{Number of columns in faceted plot. Default: NULL (auto)}

\item{pt_size}{Point size for all facets. Default: 1.5}

\item{...}{Additional arguments passed to \code{\link{PlotReductions}}}
}
\value{
ggplot2 object
}
\examples{
\dontrun{
# Plot multiple morphological features
PlotMultiple(microglia, reduction = "tsne",
             variables = c("Cyto_Area", "RI", "area_ratio"),
             pt_size = 2.0,
             ncol = 2)

# With custom palette
PlotMultiple(microglia, reduction = "umap",
             variables = c("Condition", "Treatment", "Batch"),
             palette = "Set2",
             pt_size = 1.8)
}
}
\seealso{
\code{\link{PlotReductions}} for the full-featured plotting function
}
\author{
[Your Name/Affiliation]
}
\keyword{visualization}
\keyword{plotting}
\keyword{dimensionality reduction}
\keyword{facet}
