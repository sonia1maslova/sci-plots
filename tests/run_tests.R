options(warn=2)
here <- normalizePath(sub("^--file=","",grep("^--file=",commandArgs(FALSE),value=TRUE)[1]))
root <- dirname(dirname(here))
source(file.path(root,"r_plotting_kit.R"),encoding="UTF-8")
run <- function() {
  wd <- getwd()
  out <- tempfile("rpk-tests-")
  dir.create(out)
  on.exit({setwd(wd); unlink(out,recursive=TRUE)},add=TRUE)
  setwd(out)
  before <- grDevices::dev.list()
  passes <- 0L
  check <- function(test, condition) {
    if (!isTRUE(condition)) stop("FAIL ",test,call.=FALSE)
    passes <<- passes+1L
    cat(sprintf("PASS %03d  %s\n",passes,test))
  }
  scripts <- list.files(root,"\\.R$",recursive=TRUE,full.names=TRUE,ignore.case=TRUE)
  for(f in scripts) parse(f,encoding="UTF-8")
  check(sprintf("%d R sources parse",length(scripts)),length(scripts)>=30)
  sandbox <- new.env(parent=globalenv())
  options(rpk.root=NULL)
  source(file.path(root,"r_plotting_kit.R"),local=sandbox,encoding="UTF-8")
  check("source finds itself from an unrelated working directory without options",identical(list_recipes(),sandbox$list_recipes()))
  options(rpk.root=root)
  sys.source(file.path(root,"r_plotting_kit.R"),envir=sandbox)
  check("loader works outside root, including sys.source with explicit root",
        identical(list_recipes(),sandbox$list_recipes()))
  refs <- list_palettes()
  nested <- "2_colors/02_green_purple/variants/02_soft_30"
  check("catalogue contains all 9 palettes",length(refs)==9 && nested %in% refs)
  check("nested palette matches its text file",identical(load_palette(nested),
        read_rgb_txt(file.path(root,"assets","colors","palettes",nested,"colors.txt"))))
  rose <- load_palette("2_colors/04_rose_cyan")
  check("SC and FC exact HEX",identical(rose,c("#D6437E","#45AECF")))
  check("reverse palette",identical(load_palette("2_colors/04_rose_cyan",reverse=TRUE),rev(rose)))
  check("native 128 / interpolated 256 map",length(load_colormap(n=NULL))==128 &&
        length(load_colormap())==256 && identical(load_colormap()[c(1,256)],load_colormap(n=NULL)[c(1,128)]))
  check("luminance",identical(is_dark_hex(c("#000000","#FFFFFF")),c(TRUE,FALSE)))
  ps <- c(.0499,.0501,.0099,.0101,.00099,.00101,.05,.01,.001,NA_real_)
  check("raw thresholds including equality and NA",identical(p_to_stars(ps),c("*","","**","*","***","**","","*","**",NA)))
  check("p text numerical boundaries",identical(fmt_p_text(ps[1:6]),
       c("p < 0.05","p = 0.050","p < 0.01","p < 0.05","p < 0.001","p < 0.01")))
  for(i in seq_len(6)) {
    e <- fmt_p_expr(ps[i])[[1]]
    check(paste("plotmath p",ps[i]),identical(e[[2]],quote(bolditalic(p))) &&
          identical(as.character(e[[1]]),if(i==2) "==" else "<") &&
          identical(e[[3]][[2]],sub("^p [<=] ","",fmt_p_text(ps[i]))))
  }
  check("bold italic r",identical(fmt_r_expr(.324)[[1]],quote(bolditalic(r)==bold("0.32"))))
  check("mathematical prime",identical(fmt_path_expr(prime=TRUE)[[1]],quote(bolditalic(c)*bold("\u2032"))))
  check("path labels use raw p; stars can be hidden or missing",
        identical(fmt_path_expr("b",.29,2,p=.00999)[[1]][[3]],quote(bold("0.29**"))) &&
        identical(fmt_path_expr(value=.14,p=.032,show_stars=FALSE),fmt_path_expr(value=.14)) &&
        identical(fmt_path_expr(value=.14,p=NA_real_),fmt_path_expr(value=.14)))
  for(w in c(85,95,96,120,145,146,180)) {
    t <- compute_typo_tokens(w)
    check(paste("typography",w),t$title_pt==if(w<=95) 9.5 else if(w<=145) 10.5 else 11.5)
  }
  p <- render_recipe("scatter")
  save_pub_plot(p,"default")
  check("PNG only by default",setequal(list.files(pattern="^default\\."),c("default.png","default.meta.json")) &&
        !file.exists("default.pdf") && !file.exists("default.svg"))
  save_pub_plot(p,"explicit",formats=c("png","pdf"))
  check("explicit PDF and PNG",all(file.exists(c("explicit.png","explicit.pdf","explicit.meta.json"))))
  m <- jsonlite::read_json("default.meta.json")
  fields <- c("generated_at","r_version","device","font_family","width_mm","height_mm","dpi","pixel_width",
              "pixel_height","formats","palette_ref","recipe_meta","files")
  check("metadata contract",all(fields %in% names(m)) && m$dpi==300 && m$recipe_meta$family=="scatter" &&
        m$pixel_width==read_png_dims("default.png")[1] && m$pixel_height==read_png_dims("default.png")[2])
  save_pub_plot(grid::textGrob("Grob",gp=grid::gpar(fontface="bold")),"grob")
  check("grob export",file.exists("grob.png"))
  rendered <- function(name,w,h) {
    file <- paste0(name,".png")
    dims <- read_png_dims(file)
    bytes <- file.info(file)$size
    check(sprintf("%s  %dx%d  %d bytes",name,dims[1],dims[2],bytes),
          bytes>15000 && identical(unname(dims),as.integer(round(c(w,h)/25.4*300))))
  }
  all <- list_recipes()
  check("6 families, 16 recipes, one default per family",nrow(all)==16 &&
        length(unique(all$family))==6 && all(tapply(all$default,all$family,sum)==1))
  set.seed(129)
  rng <- .Random.seed
  for(i in seq_len(nrow(all))) {
    r <- all[i,]
    stem <- paste(r$family,r$variant,sep="__")
    render_recipe(r$family,r$variant,out_path=stem)
    rendered(stem,r$width_mm,r$height_mm)
  }
  check("demo loaders preserve random state", {
    set.seed(129)
    invisible(lapply(unique(all$family),load_demo_data))
    identical(rng,.Random.seed)
  })
  default_heat <- load_demo_data("heatmap")
  rectangular <- load_demo_data("heatmap","02_circular_sectors")
  check("shared square data and 5-sector matrix",identical(dim(default_heat$matrix),c(16L,16L)) &&
        identical(dim(rectangular$matrix),c(11L,70L)) && length(unique(rectangular$group))==5)
  compare_variants("heatmap",data=default_heat,width_mm=180,height_mm=172,out_path="compare")
  rendered("compare",180,172)
  check("circlize graphics state cleared",length(circlize::get.all.sector.index())==0)
  comp <- compare_variants("scatter",variants=c("01_correlation_classic","03_grouped_scatter"))
  check("ggplot-only comparison is patchwork",inherits(comp,"patchwork"))
  save_pub_plot(comp,"scatter-compare",180,85)
  rendered("scatter-compare",180,85)
  check("no leaked graphics devices",identical(before,grDevices::dev.list()))
  cat(sprintf("\n%d/%d PASS; 0 warnings; 0 errors.\n",passes,passes))
}
options(rpk.root=root)
run()
