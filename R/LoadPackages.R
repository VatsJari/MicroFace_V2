#' Load and Install Packages
#'
#' @description This function checks for required packages, installs them if missing,
#' and loads them into the R session. It supports CRAN, Bioconductor, and GitHub packages.
#' Includes a "Load only" mode that skips installation checks and just loads packages.
#'
#' @param cran_packages Character vector of CRAN package names. Default is NULL.
#' @param bioc_packages Character vector of Bioconductor package names. Default is NULL.
#' @param github_packages Character vector of GitHub packages in "username/repo" format. Default is NULL.
#' @param load_packages Logical. Should packages be loaded after installation? Default is TRUE.
#' @param update_packages Logical. Should packages be updated if older versions exist? Default is FALSE.
#' @param verbose Logical. Should messages be printed? Default is TRUE.
#' @param install_only Logical. Install packages without loading them. Default is FALSE.
#' @param force_install Logical. Force reinstallation of packages even if they exist. Default is FALSE.
#' @param load_only Logical. Skip installation checks and just load packages that are already installed.
#'                  When TRUE, packages are loaded without checking if they need installation/updates.
#'                  Default is FALSE.
#'
#' @return Invisible list containing installation status and loaded packages.
#' @export
#'
#' @examples
#' \dontrun{
#' # Basic usage with default packages
#' LoadPackages()
#'
#' # Custom packages
#' LoadPackages(
#'   cran_packages = c("dplyr", "ggplot2"),
#'   bioc_packages = c("Biobase"),
#'   github_packages = c("hrbrmstr/streamgraph")
#' )
#'
#' # Load only mode - skips installation checks
#' LoadPackages(load_only = TRUE)
#'
#' # Mixed mode - install only missing packages then load
#' LoadPackages(
#'   cran_packages = c("dplyr", "ggplot2", "some_new_package"),
#'   load_only = FALSE  # Will install missing packages
#' )
#' }
LoadPackages <- function(cran_packages = NULL, bioc_packages = NULL,
                         github_packages = NULL, load_packages = TRUE,
                         update_packages = FALSE, verbose = TRUE,
                         install_only = FALSE, force_install = FALSE,
                         load_only = FALSE) {

  # Start timer
  start_time <- Sys.time()

  # Initialize results
  results <- list(
    cran_installed = character(),
    cran_failed = character(),
    bioc_installed = character(),
    bioc_failed = character(),
    github_installed = character(),
    github_failed = character(),
    loaded = character(),
    load_failed = character(),
    start_time = start_time,
    end_time = NULL,
    duration = NULL,
    mode = ifelse(load_only, "load_only", "install_and_load")
  )

  # Default packages if none provided
  if (is.null(cran_packages)) {
    cran_packages <- c("readr", "plyr", "readxl", "dplyr", "factoextra", "cluster",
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
                       "igraph", "destiny", "mclust", "scales")
  }

  if (is.null(bioc_packages)) {
    bioc_packages <- c("Biobase", "ConsensusClusterPlus", "BiocParallel", "ggrast")
  }

  # Input validation
  if (!is.null(cran_packages) && !is.character(cran_packages)) {
    stop("cran_packages must be NULL or a character vector")
  }
  if (!is.null(bioc_packages) && !is.character(bioc_packages)) {
    stop("bioc_packages must be NULL or a character vector")
  }
  if (!is.null(github_packages) && !is.character(github_packages)) {
    stop("github_packages must be NULL or a character vector")
  }

  # Ensure github_packages is character(0) if NULL
  if (is.null(github_packages)) {
    github_packages <- character(0)
  }

  # Helper function to check if package is installed
  is_pkg_installed <- function(pkg) {
    requireNamespace(pkg, quietly = TRUE)
  }

  # Helper function to print formatted messages
  print_header <- function(title, width = 50) {
    if (verbose) {
      cat("\n")
      cat(paste0(rep("=", width), collapse = ""), "\n")
      cat(title, "\n")
      cat(paste0(rep("=", width), collapse = ""), "\n")
    }
  }

  # LOAD ONLY MODE ------------------------------------------------------------
  if (load_only) {
    if (verbose) {
      print_header("LOAD ONLY MODE: Skipping installation checks")
    }

    # Combine all packages to load
    all_packages_to_load <- unique(c(cran_packages, bioc_packages))

    # Add GitHub package names (basename) if any
    if (length(github_packages) > 0) {
      github_pkg_names <- sapply(github_packages, basename)
      all_packages_to_load <- unique(c(all_packages_to_load, github_pkg_names))
    }

    # Remove installation-only packages
    all_packages_to_load <- setdiff(all_packages_to_load,
                                    c("BiocManager", "remotes", "devtools"))

    if (verbose && load_packages && !install_only) {
      message(sprintf("\nLoading %d packages (load_only mode)...", length(all_packages_to_load)))
    }

    for (pkg in all_packages_to_load) {
      tryCatch({
        if (is_pkg_installed(pkg)) {
          if (load_packages && !install_only) {
            suppressPackageStartupMessages(library(pkg, character.only = TRUE))
            if (verbose) message(sprintf("  ✓ Loaded: %s", pkg))
            results$loaded <- c(results$loaded, pkg)
          } else {
            if (verbose) message(sprintf("  ✓ Available: %s (not loading due to install_only=TRUE)", pkg))
          }
        } else {
          if (verbose) warning(sprintf("  ✗ Package %s is not installed (load_only mode)", pkg))
          results$load_failed <- c(results$load_failed, pkg)
        }
      }, error = function(e) {
        if (verbose) warning(sprintf("  ✗ Error loading %s: %s", pkg, e$message))
        results$load_failed <- c(results$load_failed, pkg)
      })
    }

    # Final timing and results
    results$end_time <- Sys.time()
    results$duration <- difftime(results$end_time, start_time, units = "secs")

    # Print summary for load_only mode
    if (verbose) {
      print_header("LOAD ONLY MODE SUMMARY")

      if (load_packages && !install_only) {
        if (length(results$loaded) > 0) {
          cat(sprintf("✓ Successfully loaded: %d packages\n", length(results$loaded)))
        }

        if (length(results$load_failed) > 0) {
          cat(sprintf("✗ Failed to load: %d packages (not installed)\n", length(results$load_failed)))
        }
      } else if (install_only) {
        cat("⚠ Install_only mode: Packages checked but not loaded\n")
      }

      cat(sprintf("\nTime: %.2f seconds\n", results$duration))
      cat(paste0(rep("=", 50), collapse = ""), "\n")
    }

    invisible(results)

  } else {
    # NORMAL MODE (Installation + Loading) ------------------------------------

    # 1. Process CRAN packages
    if (length(cran_packages) > 0) {
      cran_packages <- unique(cran_packages)
      if (verbose) {
        print_header("Processing CRAN packages")
      }

      for (pkg in cran_packages) {
        tryCatch({
          if (is_pkg_installed(pkg) && !force_install) {
            if (verbose) message(sprintf("  ✓ %s is already installed", pkg))
            if (update_packages) {
              utils::install.packages(pkg, quiet = !verbose)
              if (verbose) message(sprintf("  ↻ Updated %s", pkg))
            }
          } else {
            if (verbose) message(sprintf("  Installing %s...", pkg))
            utils::install.packages(pkg, dependencies = TRUE, quiet = !verbose)
            if (is_pkg_installed(pkg)) {
              if (verbose) message(sprintf("  ✓ Successfully installed %s", pkg))
              results$cran_installed <- c(results$cran_installed, pkg)
            } else {
              stop(sprintf("Installation verification failed for %s", pkg))
            }
          }
        }, error = function(e) {
          if (verbose) warning(sprintf("  ✗ Failed to install %s: %s", pkg, e$message))
          results$cran_failed <- c(results$cran_failed, pkg)
        })
      }
    }

    # 2. Process Bioconductor packages
    if (length(bioc_packages) > 0) {
      bioc_packages <- unique(bioc_packages)
      if (verbose) {
        print_header("Processing Bioconductor packages")
      }

      # Install BiocManager if needed
      if (!is_pkg_installed("BiocManager")) {
        if (verbose) message("Installing BiocManager...")
        utils::install.packages("BiocManager", quiet = !verbose)
      }

      for (pkg in bioc_packages) {
        tryCatch({
          if (is_pkg_installed(pkg) && !force_install) {
            if (verbose) message(sprintf("  ✓ %s is already installed", pkg))
            if (update_packages) {
              BiocManager::install(pkg, update = TRUE, ask = FALSE, quiet = !verbose)
              if (verbose) message(sprintf("  ↻ Updated %s", pkg))
            }
          } else {
            if (verbose) message(sprintf("  Installing %s...", pkg))
            BiocManager::install(pkg, ask = FALSE, quiet = !verbose)
            if (is_pkg_installed(pkg)) {
              if (verbose) message(sprintf("  ✓ Successfully installed %s", pkg))
              results$bioc_installed <- c(results$bioc_installed, pkg)
            } else {
              stop(sprintf("Installation verification failed for %s", pkg))
            }
          }
        }, error = function(e) {
          if (verbose) warning(sprintf("  ✗ Failed to install %s: %s", pkg, e$message))
          results$bioc_failed <- c(results$bioc_failed, pkg)
        })
      }
    }

    # 3. Process GitHub packages
    if (length(github_packages) > 0) {
      github_packages <- unique(github_packages)
      if (verbose) {
        print_header("Processing GitHub packages")
      }

      # Install remotes if needed
      if (!is_pkg_installed("remotes")) {
        if (verbose) message("Installing remotes...")
        utils::install.packages("remotes", quiet = !verbose)
      }

      for (pkg in github_packages) {
        tryCatch({
          pkg_name <- basename(pkg)
          if (is_pkg_installed(pkg_name) && !force_install) {
            if (verbose) message(sprintf("  ✓ %s is already installed", pkg_name))
            if (update_packages) {
              remotes::install_github(pkg, upgrade = "always", quiet = !verbose)
              if (verbose) message(sprintf("  ↻ Updated %s", pkg_name))
            }
          } else {
            if (verbose) message(sprintf("  Installing %s from GitHub...", pkg))
            remotes::install_github(pkg, upgrade = "always", quiet = !verbose)
            if (is_pkg_installed(pkg_name)) {
              if (verbose) message(sprintf("  ✓ Successfully installed %s", pkg_name))
              results$github_installed <- c(results$github_installed, pkg)
            } else {
              stop(sprintf("Installation verification failed for %s", pkg))
            }
          }
        }, error = function(e) {
          if (verbose) warning(sprintf("  ✗ Failed to install %s: %s", pkg, e$message))
          results$github_failed <- c(results$github_failed, pkg)
        })
      }
    }

    # 4. Load packages if requested
    if (load_packages && !install_only) {
      if (verbose) {
        print_header("Loading packages")
      }

      # Combine all packages to load
      all_packages_to_load <- unique(c(cran_packages, bioc_packages))

      # Add GitHub package names (basename) if any
      if (length(github_packages) > 0) {
        github_pkg_names <- sapply(github_packages, basename)
        all_packages_to_load <- unique(c(all_packages_to_load, github_pkg_names))
      }

      # Remove installation-only packages
      all_packages_to_load <- setdiff(all_packages_to_load,
                                      c("BiocManager", "remotes", "devtools"))

      for (pkg in all_packages_to_load) {
        tryCatch({
          if (is_pkg_installed(pkg)) {
            suppressPackageStartupMessages(library(pkg, character.only = TRUE))
            if (verbose) message(sprintf("  ✓ Loaded: %s", pkg))
            results$loaded <- c(results$loaded, pkg)
          } else {
            if (verbose) warning(sprintf("  ✗ Package %s not found for loading", pkg))
            results$load_failed <- c(results$load_failed, pkg)
          }
        }, error = function(e) {
          if (verbose) warning(sprintf("  ✗ Error loading %s: %s", pkg, e$message))
          results$load_failed <- c(results$load_failed, pkg)
        })
      }
    }

    # 5. Final timing and results
    results$end_time <- Sys.time()
    results$duration <- difftime(results$end_time, start_time, units = "secs")

    # Print summary
    if (verbose) {
      print_header("PACKAGE MANAGER SUMMARY")

      if (length(results$cran_installed) > 0) {
        cat(sprintf("✓ CRAN packages installed: %d\n", length(results$cran_installed)))
      }
      if (length(results$bioc_installed) > 0) {
        cat(sprintf("✓ Bioconductor packages installed: %d\n", length(results$bioc_installed)))
      }
      if (length(results$github_installed) > 0) {
        cat(sprintf("✓ GitHub packages installed: %d\n", length(results$github_installed)))
      }

      total_failed <- length(results$cran_failed) + length(results$bioc_failed) +
        length(results$github_failed) + length(results$load_failed)

      if (total_failed > 0) {
        cat(sprintf("\n✗ Total failures: %d\n", total_failed))
      }

      if (load_packages && length(results$loaded) > 0) {
        cat(sprintf("\n✓ Successfully loaded: %d packages\n", length(results$loaded)))
      }

      cat(sprintf("\nTime: %.2f seconds\n", results$duration))
      cat(paste0(rep("=", 50), collapse = ""), "\n")
    }

    invisible(results)
  }
}

#' @rdname LoadPackages
#' @export
LoadDefaultPackages <- function(..., verbose = TRUE) {
  LoadPackages(verbose = verbose, ...)
}

#' Quick Load Packages (Load Only Mode)
#'
#' @description Convenience function to quickly load packages without installation checks.
#' This is equivalent to calling LoadPackages(load_only = TRUE).
#'
#' @param ... Arguments passed to LoadPackages
#' @return Invisible list of loaded packages
#' @export
QuickLoad <- function(...) {
  LoadPackages(load_only = TRUE, ...)
}
