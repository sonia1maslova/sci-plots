register_recipe("mediation_and_layout","02_multipanel_showcase","Four-panel neuroscience figure",180,150,"MPL_PiYG + rose_cyan + behavior_domains",
  draw=function(data,width_mm) {
    families <- c("heatmap","scatter","distribution","forest")
    variants <- c("01_block_diagonal","01_correlation_classic","01_raincloud_classic","02_lollipop_ranked")
    panels <- if(is.null(data$panels)) data else data$panels
    if(!all(families %in% names(panels))) stop("Supply named heatmap, scatter, distribution and forest inputs in panels.")
    panels <- lapply(seq_along(families),function(i) render_recipe(families[i],variants[i],
                       data=panels[[families[i]]],width_mm=width_mm/2))
    combined <- patchwork::wrap_plots(panels,ncol=2) +
      patchwork::plot_annotation(tag_levels="A",theme=theme_yuhdua(width_mm))
    combined & theme(plot.tag=element_text(face="bold",colour="black",family=resolve_font_family(),
                                            size=compute_typo_tokens(width_mm)$tag_pt),
                     plot.margin=margin(2,2,2,2,unit="mm"))
  })
