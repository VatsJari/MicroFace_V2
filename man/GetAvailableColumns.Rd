\name{GetAvailableColumns}
\alias{GetAvailableColumns}
\title{Get Available Plotting Columns}
\description{
List all available columns that can be used for coloring plots. Useful for
exploring what metadata and features are available.
}
\usage{
GetAvailableColumns(microface_obj,
                    categories = "all",
                    pattern = NULL)
}
\arguments{
\item{microface_obj}{A MicroFaceV2 object}

\item{categories}{Which categories to include. Options: "metadata", "features",
  "computed", or "all". Default: "all"}

\item{pattern}{Optional regex pattern to filter column names}
}
\value{
Invisible list with two components:
\itemize{
  \item{by_category: List of columns organized by category}
  \item{all_columns: Combined vector of all columns}
}
}
\details{
This function helps users discover what columns are available for plotting
with \code{PlotReductions()} or for analysis with \code{GetReductions()}.

\strong{Column Categories:}
\itemize{
  \item{\strong{metadata}: Sample information, experimental conditions,
        IDs, and coordinates}
  \item{\strong{features}: Original morphological measurements from
        CellProfiler (e.g., Area_cell, Perimeter_soma)}
  \item{\strong{computed}: Derived features calculated by
        \code{ProcessCellprofilerData()} (e.g., RI, area_ratio)}
}

\strong{Filtering Options:}
\itemize{
  \item{Use \code{categories} to limit which categories to show}
  \item{Use \code{pattern} to search for columns matching a pattern
        (e.g., "Area" to find all area-related features)}
  \item{Patterns are case-insensitive and use regular expression syntax}
}

\strong{Output Format:}
The function prints a formatted summary to the console showing:
\itemize{
  \item{Count of columns in each category}
  \item{First 20 columns in each category (or all if ≤20)}
  \item{Search hints for finding specific columns}
}

\strong{Use Cases:}
\itemize{
  \item{Discover what metadata is available for coloring plots}
  \item{Find specific features for analysis or visualization}
  \item{Check if a particular column exists before using it in \code{PlotReductions()}}
  \item{Explore the structure of your MicroFaceV2 object}
}

\strong{Search Patterns:}
\preformatted{
# Find all columns containing "Area"
GetAvailableColumns(microglia, pattern = "Area")

# Find columns starting with "PC" (PCA components)
GetAvailableColumns(microglia, pattern = "^PC")

# Find columns ending with "_cell"
GetAvailableColumns(microglia, pattern = "_cell$")

# Find columns for a specific measurement
GetAvailableColumns(microglia, pattern = "Perimeter|Area")
}
}
\examples{
\dontrun{
# Get all available columns
available <- GetAvailableColumns(microglia)

# Get only metadata columns
GetAvailableColumns(microglia, categories = "metadata")

# Get only feature columns containing "Area"
area_features <- GetAvailableColumns(microglia,
                                     categories = "features",
                                     pattern = "Area")

# Get computed features only
GetAvailableColumns(microglia, categories = "computed")

# Use the returned list for programmatic access
cols <- GetAvailableColumns(microglia)
metadata_cols <- cols$by_category$metadata
all_plotting_cols <- cols$all_columns
}
}
\seealso{
\code{\link{PlotReductions}}, \code{\link{GetReductions}},
\code{\link{print.MicroFaceV2}}
}
\author{
MicroFaceV2 Package Developers
}
