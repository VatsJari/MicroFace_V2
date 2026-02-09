#' @importFrom utils install.packages installed.packages
#' @importFrom methods is
#' @importFrom stats setNames
NULL

#' Load and Install Packages
#'
#' @description This function checks for required packages, installs them if missing,
#' and loads them into the R session. It supports CRAN, Bioconductor, and GitHub packages.
#' Provides comprehensive error handling and detailed logging.
#'
#' @param cran_packages Character vector of CRAN package names. Default is NULL (uses default set).
#' @param bioc_packages Character vector of Bioconductor package names. Default is NULL (uses default set).
#' @param github_packages Character vector of GitHub packages in "username/repo" format. Default is NULL.
#' @param load_packages Logical. Should packages be loaded after installation? Default is TRUE.
#' @param update_packages Logical. Should packages be updated if older versions exist? Default is FALSE.
#' @param verbose Logical. Should messages be printed? Default is TRUE.
#' @param install_only Logical. Install packages without loading them. Default is FALSE.
#' @param force_install Logical. Force reinstallation of packages even if they exist. Default is FALSE.
#'
#' @return An invisible list containing:
#' \itemize{
#'   \item{cran_installed}{Character vector of newly installed CRAN packages}
#'   \item{cran_failed}{Character vector of failed CRAN installations}
#'   \item{bioc_installed}{Character vector of newly installed Bioconductor packages}
#'   \item{bioc_failed}{Character vector of failed Bioconductor installations}
#'   \item{github_installed}{Character vector of newly installed GitHub packages}
#'   \item{github_failed}{Character vector of failed GitHub installations}
#'   \item{loaded}{Character vector of successfully loaded packages}
#'   \item{load_failed}{Character vector of packages that failed to load}
#'   \item{all_packages}{Character vector of all packages processed}
#'   \item{status}{Overall status: "success", "partial", or "failed"}
#' }
#'
#' @section Default Packages:
#' The function includes comprehensive default sets for CRAN and Bioconductor packages
#' commonly used in data analysis and bioinformatics workflows.
#'
#' @section Error Handling:
#' The function includes robust error handling that:
#' \itemize{
#'   \item{Continues even if individual packages fail}
#'   \item{Provides detailed error messages}
#'   \item{Tracks successes and failures separately}
#'   \item{Validates installations before attempting to load}
#' }
#'
#' @examples
#' \dontrun{
#' # Basic usage with default packages
#' result <- LoadPackages()
#'
#' # Custom packages with detailed output
#' result <- LoadPackages(
#'   cran_packages = c("dplyr", "ggplot2", "tidyr"),
#'   bioc_packages = c("Biobase"),
#'   github_packages = c("hrbrmstr/streamgraph"),
#'   verbose = TRUE
#' )
#'
#' # Install only (don't load)
#' LoadPackages(load_packages = FALSE)
#'
#' # Update existing packages
#' LoadPackages(update_packages = TRUE)
#'
#' # Check installation results
#' if (length(result$cran_failed) > 0) {
#'   warning("Some CRAN packages failed to install")
#' }
#' }
#'
#' @export
LoadPackages <- function(cran_packages = NULL,
                         bioc_packages = NULL,
                         github_packages = NULL,
                         load_packages = TRUE,
                         update_packages = FALSE,
                         verbose = TRUE,
                         install_only = FALSE,
                         force_install = FALSE) {

  # Start timer for performance tracking
  start_time <- Sys.time()

  # Initialize result tracking with additional metadata
  results <- list(
    cran_installed = character(),
    cran_failed = character(),
    bioc_installed = character(),
    bioc_failed = character(),
    github_installed = character(),
    github_failed = character(),
    loaded = character(),
    load_failed = character(),
    all_packages = character(),
    start_time = start_time,
    end_time = NULL,
    duration = NULL,
    session_info = utils::sessionInfo(),
    status = "initialized"
  )

  # Default packages if none provided
  if (is.null(cran_packages)) {
    cran_packages <- .default_cran_packages()
  }

  if (is.null(bioc_packages)) {
    bioc_packages <- .default_bioc_packages()
  }

  # Store all packages for tracking
  results$all_packages <- unique(c(cran_packages, bioc_packages,
                                   basename(github_packages)))

  # Input validation
  .validate_inputs(cran_packages, bioc_packages, github_packages,
                   load_packages, update_packages, verbose)

  tryCatch({
    # Process CRAN packages
    if (length(cran_packages) > 0) {
      cran_result <- .install_cran_packages(cran_packages, update_packages,
                                            verbose, force_install)
      results$cran_installed <- cran_result$installed
      results$cran_failed <- cran_result$failed
    }

    # Process Bioconductor packages
    if (length(bioc_packages) > 0) {
      bioc_result <- .install_bioc_packages(bioc_packages, update_packages,
                                            verbose, force_install)
      results$bioc_installed <- bioc_result$installed
      results$bioc_failed <- bioc_result$failed
    }

    # Process GitHub packages
    if (length(github_packages) > 0) {
      github_result <- .install_github_packages(github_packages, update_packages,
                                                verbose, force_install)
      results$github_installed <- github_result$installed
      results$github_failed <- github_result$failed
    }

    # Load packages if requested and not install_only
    if (load_packages && !install_only) {
      load_result <- .load_installed_packages(cran_packages, bioc_packages,
                                              github_packages, verbose)
      results$loaded <- load_result$loaded
      results$load_failed <- load_result$failed
    }

    # Determine overall status
    results$status <- .determine_status(results)

  }, error = function(e) {
    # Handle unexpected errors
    if (verbose) {
      warning(sprintf("Unexpected error in LoadPackages: %s", e$message))
    }
    results$status <- "error"
    results$error_message <- e$message
  })

  # Calculate timing
  results$end_time <- Sys.time()
  results$duration <- difftime(results$end_time, results$start_time,
                               units = "secs")

  # Print summary
  if (verbose) {
    .print_summary(results)
  }

  # Return results invisibly
  invisible(results)
}

#' @rdname LoadPackages
#' @export
LoadDefaultPackages <- function(..., verbose = TRUE) {
  LoadPackages(verbose = verbose, ...)
}

# Internal helper functions ------------------------------------------------

#' Get default CRAN packages
#' @keywords internal
.default_cran_packages <- function() {
  c(
    "readr", "plyr", "readxl", "dplyr", "factoextra", "cluster",
    "tidyverse", "corrplot", "dataRetrieval", "tidyr", "ggplot2",
    "rsq", "ggpmisc", "writexl", "pheatmap", "vroom", "ggforce",
    "plotrix", "moments", "Seurat", "patchwork", "clusterSim",
    "tidymodels", "recipes", "tidytext", "embed", "corrr",
    "viridis", "randomForest", "dendextend", "dendsort", "ape",
    "BBmisc", "ggExtra", "fmsb", "GGally", "gghighlight",
    "wesanderson", "remotes", "ggstream", "devtools", "ggdark",
    "parallel", "reshape2", "Rmagic", "phateR", "cowplot",
    "umap", "uwot", "RcppHNSW", "rnndescent", "plotly", "gg3D",
    "rstatix", "smoother", "diffusionMap", "dbscan", "FNN",
    "igraph", "destiny", "mclust", "scales"
  )
}

#' Get default Bioconductor packages
#' @keywords internal
.default_bioc_packages <- function() {
  c("Biobase", "ConsensusClusterPlus", "BiocParallel", "ggrast")
}

#' Validate function inputs
#' @keywords internal
.validate_inputs <- function(cran_packages, bioc_packages, github_packages,
                             load_packages, update_packages, verbose) {

  # Check parameter types
  if (!is.null(cran_packages) && !is.character(cran_packages)) {
    stop("cran_packages must be a character vector or NULL")
  }

  if (!is.null(bioc_packages) && !is.character(bioc_packages)) {
    stop("bioc_packages must be a character vector or NULL")
  }

  if (!is.null(github_packages) && !is.character(github_packages)) {
    stop("github_packages must be a character vector or NULL")
  }

  if (!is.logical(load_packages) || length(load_packages) != 1) {
    stop("load_packages must be a single logical value")
  }

  if (!is.logical(update_packages) || length(update_packages) != 1) {
    stop("update_packages must be a single logical value")
  }

  if (!is.logical(verbose) || length(verbose) != 1) {
    stop("verbose must be a single logical value")
  }

  # Check for empty strings
  all_pkgs <- c(cran_packages, bioc_packages, github_packages)
  if (any(trimws(all_pkgs) == "")) {
    warning("Empty strings found in package lists, removing them")
  }

  # Check for valid GitHub repo format
  if (!is.null(github_packages)) {
    invalid_github <- !grepl(".+/.+", github_packages)
    if (any(invalid_github)) {
      warning(sprintf("Invalid GitHub format (should be 'user/repo'): %s",
                      paste(github_packages[invalid_github], collapse = ", ")))
    }
  }
}

#' Install CRAN packages
#' @keywords internal
.install_cran_packages <- function(packages, update, verbose, force) {

  installed <- character()
  failed <- character()

  # Remove duplicates and empty strings
  packages <- unique(packages[trimws(packages) != ""])

  if (length(packages) == 0) {
    return(list(installed = installed, failed = failed))
  }

  if (verbose) {
    message(sprintf("\nProcessing %d CRAN packages...", length(packages)))
  }

  for (pkg in packages) {
    tryCatch({
      # Check if already installed
      is_installed <- requireNamespace(pkg, quietly = TRUE)

      if (is_installed && !force) {
        if (verbose) {
          message(sprintf("  ✓ %s is already installed", pkg))
        }
        if (update) {
          tryCatch({
            utils::install.packages(pkg, update = TRUE, ask = FALSE, quiet = !verbose)
            if (verbose) message(sprintf("  ↻ Updated %s", pkg))
          }, error = function(e) {
            if (verbose) warning(sprintf("  Failed to update %s", pkg))
          })
        }
      } else {
        # Install package
        if (verbose) message(sprintf("  Installing %s...", pkg))

        # Set a timeout for installation
        install_result <- tryCatch({
          utils::install.packages(pkg, dependencies = TRUE, quiet = !verbose)
          TRUE
        }, error = function(e) FALSE, warning = function(w) FALSE)

        if (install_result && requireNamespace(pkg, quietly = TRUE)) {
          if (verbose) message(sprintf("  ✓ Successfully installed %s", pkg))
          installed <- c(installed, pkg)
        } else {
          stop(sprintf("Installation failed for %s", pkg))
        }
      }
    }, error = function(e) {
      if (verbose) {
        warning(sprintf("  ✗ Failed to install %s: %s", pkg, e$message))
      }
      failed <- c(failed, pkg)
    })
  }

  list(installed = installed, failed = failed)
}

#' Install Bioconductor packages
#' @keywords internal
.install_bioc_packages <- function(packages, update, verbose, force) {

  installed <- character()
  failed <- character()

  packages <- unique(packages[trimws(packages) != ""])

  if (length(packages) == 0) {
    return(list(installed = installed, failed = failed))
  }

  if (verbose) {
    message(sprintf("\nProcessing %d Bioconductor packages...", length(packages)))
  }

  # Check and install BiocManager if needed
  if (!requireNamespace("BiocManager", quietly = TRUE)) {
    if (verbose) message("Installing BiocManager...")
    tryCatch({
      utils::install.packages("BiocManager", quiet = !verbose)
    }, error = function(e) {
      stop("Failed to install BiocManager. Please install manually: install.packages('BiocManager')")
    })
  }

  # Load BiocManager quietly
  suppressPackageStartupMessages(library(BiocManager, quietly = TRUE))

  for (pkg in packages) {
    tryCatch({
      # Check if already installed
      is_installed <- requireNamespace(pkg, quietly = TRUE)

      if (is_installed && !force) {
        if (verbose) {
          message(sprintf("  ✓ %s is already installed", pkg))
        }
        if (update) {
          tryCatch({
            BiocManager::install(pkg, update = TRUE, ask = FALSE, quiet = !verbose)
            if (verbose) message(sprintf("  ↻ Updated %s", pkg))
          }, error = function(e) {
            if (verbose) warning(sprintf("  Failed to update %s", pkg))
          })
        }
      } else {
        # Install package
        if (verbose) message(sprintf("  Installing %s...", pkg))

        install_result <- tryCatch({
          BiocManager::install(pkg, ask = FALSE, quiet = !verbose)
          TRUE
        }, error = function(e) FALSE, warning = function(w) FALSE)

        if (install_result && requireNamespace(pkg, quietly = TRUE)) {
          if (verbose) message(sprintf("  ✓ Successfully installed %s", pkg))
          installed <- c(installed, pkg)
        } else {
          stop(sprintf("Bioconductor installation failed for %s", pkg))
        }
      }
    }, error = function(e) {
      if (verbose) {
        warning(sprintf("  ✗ Failed to install %s: %s", pkg, e$message))
      }
      failed <- c(failed, pkg)
    })
  }

  list(installed = installed, failed = failed)
}

#' Install GitHub packages
#' @keywords internal
.install_github_packages <- function(packages, update, verbose, force) {

  installed <- character()
  failed <- character()

  packages <- unique(packages[trimws(packages) != ""])

  if (length(packages) == 0) {
    return(list(installed = installed, failed = failed))
  }

  if (verbose) {
    message(sprintf("\nProcessing %d GitHub packages...", length(packages)))
  }

  # Check and install remotes if needed
  if (!requireNamespace("remotes", quietly = TRUE)) {
    if (verbose) message("Installing remotes package...")
    tryCatch({
      utils::install.packages("remotes", quiet = !verbose)
    }, error = function(e) {
      stop("Failed to install remotes. Please install manually: install.packages('remotes')")
    })
  }

  for (pkg in packages) {
    tryCatch({
      # Extract package name
      pkg_name <- basename(pkg)

      # Check if already installed
      is_installed <- requireNamespace(pkg_name, quietly = TRUE)

      if (is_installed && !force) {
        if (verbose) {
          message(sprintf("  ✓ %s is already installed", pkg_name))
        }
        if (update) {
          tryCatch({
            remotes::install_github(pkg, upgrade = "always", quiet = !verbose)
            if (verbose) message(sprintf("  ↻ Updated %s", pkg_name))
          }, error = function(e) {
            if (verbose) warning(sprintf("  Failed to update %s", pkg_name))
          })
        }
      } else {
        # Install package
        if (verbose) message(sprintf("  Installing %s from GitHub...", pkg))

        install_result <- tryCatch({
          remotes::install_github(pkg, upgrade = "always", quiet = !verbose)
          TRUE
        }, error = function(e) FALSE, warning = function(w) FALSE)

        if (install_result && requireNamespace(pkg_name, quietly = TRUE)) {
          if (verbose) message(sprintf("  ✓ Successfully installed %s", pkg_name))
          installed <- c(installed, pkg)
        } else {
          stop(sprintf("GitHub installation failed for %s", pkg))
        }
      }
    }, error = function(e) {
      if (verbose) {
        warning(sprintf("  ✗ Failed to install %s: %s", pkg, e$message))
      }
      failed <- c(failed, pkg)
    })
  }

  list(installed = installed, failed = failed)
}

#' Load installed packages
#' @keywords internal
.load_installed_packages <- function(cran_packages, bioc_packages,
                                     github_packages, verbose) {

  loaded <- character()
  failed <- character()

  # Combine all package names
  all_packages <- unique(c(cran_packages, bioc_packages))

  # Add GitHub package names (basename)
  if (!is.null(github_packages)) {
    github_names <- vapply(github_packages, basename, FUN.VALUE = character(1))
    all_packages <- unique(c(all_packages, github_names))
  }

  # Remove installation-only packages
  skip_packages <- c("BiocManager", "remotes", "devtools")
  all_packages <- setdiff(all_packages, skip_packages)

  if (length(all_packages) == 0) {
    return(list(loaded = loaded, failed = failed))
  }

  if (verbose) {
    message(sprintf("\nLoading %d packages...", length(all_packages)))
  }

  for (pkg in all_packages) {
    tryCatch({
      if (requireNamespace(pkg, quietly = TRUE)) {
        suppressPackageStartupMessages(
          library(pkg, character.only = TRUE, quietly = TRUE)
        )
        if (verbose) message(sprintf("  ✓ Loaded: %s", pkg))
        loaded <- c(loaded, pkg)
      } else {
        warning(sprintf("Package %s not found for loading", pkg))
        failed <- c(failed, pkg)
      }
    }, error = function(e) {
      warning(sprintf("Error loading package %s: %s", pkg, e$message))
      failed <- c(failed, pkg)
    })
  }

  list(loaded = loaded, failed = failed)
}

#' Determine overall status
#' @keywords internal
.determine_status <- function(results) {

  total_failed <- length(results$cran_failed) +
    length(results$bioc_failed) +
    length(results$github_failed) +
    length(results$load_failed)

  if (total_failed == 0) {
    return("success")
  } else if (total_failed < length(results$all_packages)) {
    return("partial")
  } else {
    return("failed")
  }
}

#' Print summary of results
#' @keywords internal
.print_summary <- function(results) {

  cat("\n" + strrep("=", 60) + "\n")
  cat("PACKAGE MANAGER SUMMARY\n")
  cat(strrep("=", 60) + "\n\n")

  # Installation summary
  cat("INSTALLATION RESULTS:\n")
  cat(strrep("-", 40) + "\n")

  if (length(results$cran_installed) > 0) {
    cat(sprintf("✓ CRAN packages installed: %d\n", length(results$cran_installed)))
  }

  if (length(results$bioc_installed) > 0) {
    cat(sprintf("✓ Bioconductor packages installed: %d\n", length(results$bioc_installed)))
  }

  if (length(results$github_installed) > 0) {
    cat(sprintf("✓ GitHub packages installed: %d\n", length(results$github_installed)))
  }

  # Failure summary
  failures <- c(results$cran_failed, results$bioc_failed,
                results$github_failed, results$load_failed)

  if (length(failures) > 0) {
    cat("\nFAILURES:\n")
    cat(strrep("-", 40) + "\n")
    cat(sprintf("✗ Total failures: %d\n", length(failures)))

    if (length(results$cran_failed) > 0) {
      cat(sprintf("  CRAN: %s\n", paste(results$cran_failed, collapse = ", ")))
    }

    if (length(results$bioc_failed) > 0) {
      cat(sprintf("  Bioconductor: %s\n", paste(results$bioc_failed, collapse = ", ")))
    }

    if (length(results$github_failed) > 0) {
      cat(sprintf("  GitHub: %s\n", paste(results$github_failed, collapse = ", ")))
    }

    if (length(results$load_failed) > 0) {
      cat(sprintf("  Load failures: %s\n", paste(results$load_failed, collapse = ", ")))
    }
  }

  # Load summary
  if (length(results$loaded) > 0) {
    cat(sprintf("\n✓ Successfully loaded: %d packages\n", length(results$loaded)))
  }

  # Status and timing
  cat("\n" + strrep("-", 40) + "\n")
  cat(sprintf("STATUS: %s\n", toupper(results$status)))
  cat(sprintf("TIME: %.2f seconds\n", results$duration))
  cat(strrep("=", 60) + "\n")
}
