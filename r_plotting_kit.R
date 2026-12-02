# Source this file from any working directory. The public API is copied into
# the caller's environment; the recipe registry and helpers stay private.
local({
  candidates <- as.character(unlist(lapply(rev(sys.frames()), function(f) {
    if (is.character(f$ofile)) f$ofile
  })))
  args <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  roots <- c(dirname(candidates[basename(candidates) == "r_plotting_kit.R"]),
             getOption("rpk.root"), dirname(args), getwd())
  roots <- roots[file.exists(file.path(roots, "r_plotting_kit.R")) &
                 file.exists(file.path(roots, "R", "dispatch.R"))]
  if (!length(roots)) stop("Set options(rpk.root = '/path/to/r_plotting_kit') before sourcing.")
  root <- normalizePath(roots[1], winslash = "/")
  imports <- new.env(parent = parent.env(globalenv()))
  for (name in getNamespaceExports("ggplot2"))
    assign(name, getExportedValue("ggplot2", name), envir = imports)
  kit <- new.env(parent = imports)
  kit$.rpk_root <- root
  load_file <- function(path) sys.source(path, envir = kit, keep.source = FALSE)
  for (f in sort(list.files(file.path(root, "R"), pattern = "\\.R$", full.names = TRUE))) load_file(f)
  for (family_dir in sort(list.dirs(file.path(root, "recipes"), recursive = FALSE))) {
    load_file(file.path(family_dir, "demo_data.R"))
    for (f in sort(list.files(file.path(family_dir, "variants"), "\\.R$", full.names = TRUE))) load_file(f)
  }
  api <- ls(kit, all.names = FALSE)
  list2env(mget(api, kit, inherits = FALSE), envir = parent.env(environment()))
})
invisible(NULL)
