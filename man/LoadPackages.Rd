\name{LoadPackages}
\alias{LoadPackages}
\title{Load and Install Packages with Optional Load-Only Mode}
\description{
A comprehensive package manager that installs and loads CRAN, Bioconductor,
and GitHub packages. Includes two operating modes: normal mode (checks and
installs missing packages) and load-only mode (fast loading of already-installed
packages). This is the main function for package management in the MicroFaceV2
package.
}
\usage{
LoadPackages(
  cran_packages = NULL,
  bioc_packages = NULL,
  github_packages = NULL,
  load_packages = TRUE,
  update_packages = FALSE,
  verbose = TRUE,
  install_only = FALSE,
  force_install = FALSE,
  load_only = FALSE
)
}
\arguments{
\item{cran_packages}{Character vector of CRAN package names. If NULL (default),
uses a comprehensive default list of packages commonly used in data analysis
and bioinformatics.}

\item{bioc_packages}{Character vector of Bioconductor package names. If NULL
(default), uses default Bioconductor packages: c("Biobase", "ConsensusClusterPlus",
"BiocParallel", "ggrast").}

\item{github_packages}{Character vector of GitHub packages in "username/repo"
format. Default is NULL (no GitHub packages).}

\item{load_packages}{Logical. Should packages be loaded into the R session after
installation/checking? Default: TRUE.}

\item{update_packages}{Logical. Should existing packages be updated to their
latest versions? Default: FALSE.}

\item{verbose}{Logical. Should progress messages and summaries be printed to
the console? Default: TRUE.}

\item{install_only}{Logical. Install packages without loading them? Useful for
batch installations. Default: FALSE.}

\item{force_install}{Logical. Force reinstallation of packages even if they
already exist? Default: FALSE.}

\item{load_only}{Logical. Skip all installation checks and just load already-
installed packages? When TRUE, the function runs 5-10x faster. Use this for
routine work when all packages are known to be installed. Default: FALSE.}
}
\value{
Invisible list containing detailed results of the operation:
\itemize{
  \item{\code{cran_installed}: Character vector of newly installed CRAN packages}
  \item{\code{cran_failed}: Character vector of failed CRAN installations}
  \item{\code{bioc_installed}: Character vector of newly installed Bioconductor packages}
  \item{\code{bioc_failed}: Character vector of failed Bioconductor installations}
  \item{\code{github_installed}: Character vector of newly installed GitHub packages}
  \item{\code{github_failed}: Character vector of failed GitHub installations}
  \item{\code{loaded}: Character vector of successfully loaded packages}
  \item{\code{load_failed}: Character vector of packages that failed to load}
  \item{\code{start_time}, \code{end_time}, \code{duration}: Timing information}
  \item{\code{mode}: Either "load_only" or "install_and_load"}
}
}
\details{
\strong{Two Operating Modes:}

\enumerate{
  \item{\strong{Normal Mode (load_only = FALSE)}:
    \itemize{
      \item{Checks if each specified package is already installed}
      \item{Installs missing packages from appropriate sources:
        \itemize{
          \item{CRAN packages via \code{utils::install.packages()}}
          \item{Bioconductor packages via \code{BiocManager::install()}}
          \item{GitHub packages via \code{remotes::install_github()}}
        }
      }
      \item{Optionally updates existing packages if \code{update_packages = TRUE}}
      \item{Loads packages into the R session (unless \code{load_packages = FALSE})}
    }
    \strong{Time:} 30-60 seconds for full default package set
  }

  \item{\strong{Load-Only Mode (load_only = TRUE)}:
    \itemize{
      \item{Skips all installation checks and attempts}
      \item{Simply loads already-installed packages using \code{library()}}
      \item{Significantly faster than normal mode}
      \item{Issues warnings for packages that are not installed}
    }
    \strong{Time:} 3-6 seconds for full default package set
  }
}

\strong{Default Package List:}
When \code{cran_packages = NULL}, the function uses a comprehensive list of
72 packages commonly used in data analysis, visualization, and bioinformatics,
including: tidyverse, Seurat, ggplot2, dplyr, tidyr, umap, patchwork, and many
others.

\strong{Error Handling:}
The function uses robust error handling with \code{tryCatch()} to ensure that
failures of individual packages don't stop the entire process. Failed installations
and load attempts are tracked in the returned results.

\strong{Performance Tips:}
\begin{itemize}
  \item{Use \code{load_only = TRUE} for routine work when packages are already installed}
  \item{Use \code{load_only = FALSE} when setting up a new environment}
  \item{Set \code{verbose = FALSE} for cleaner output in scripts}
  \item{Use \code{install_only = TRUE} for batch installations without loading}
\end{itemize}
}
\examples{
\dontrun{
# 1. Basic usage with default packages (normal mode)
result <- LoadPackages()
print(result$loaded)  # See what packages were loaded

# 2. Load-only mode (fast, for routine work)
result_fast <- LoadPackages(load_only = TRUE)

# 3. Custom packages with load-only mode
LoadPackages(
  cran_packages = c("dplyr", "ggplot2", "tidyr"),
  bioc_packages = c("Biobase"),
  load_only = TRUE,
  verbose = TRUE
)

# 4. Install missing packages (normal mode)
LoadPackages(
  cran_packages = c("dplyr", "ggplot2", "some_new_package"),
  load_only = FALSE  # Will install "some_new_package" if missing
)

# 5. Install only, don't load (useful for batch setups)
LoadPackages(
  cran_packages = c("newpackage1", "newpackage2"),
  load_packages = FALSE,
  install_only = TRUE
)

# 6. Update all existing packages
LoadPackages(update_packages = TRUE, verbose = TRUE)

# 7. Force reinstall everything
LoadPackages(force_install = TRUE, verbose = TRUE)

# 8. Silent mode (no messages)
LoadPackages(verbose = FALSE)
}
}
\seealso{
\code{\link{QuickLoad}} for fast loading convenience function,
\code{\link{LoadDefaultPackages}} for loading default packages with sensible defaults,
\code{\link{ProcessCPDataMergeCol}} for CellProfiler data processing,
\code{\link{AddMetaData}} for adding metadata to objects
}
\author{
MicroFaceV2 Package Developers
}
