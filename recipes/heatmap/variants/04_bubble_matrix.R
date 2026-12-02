register_recipe("heatmap","04_bubble_matrix","Effect size and evidence",155,132,"MPL_PiYG",
  draw=function(data,width_mm) {
    d <- .hm_input(data)
    cells <- subset(.hm_cells(d),!is.na(p))
    cells$evidence <- pmin(4.5,pmax(.5,-log10(pmax(cells$p,.Machine$double.xmin))))
    n <- nrow(d$matrix)
    ggplot(cells,aes(x,y)) +
      geom_hline(yintercept=seq_len(n),colour="#ECEFF3",linewidth=.18) +
      geom_vline(xintercept=seq_len(n),colour="#ECEFF3",linewidth=.18) +
      geom_point(aes(size=evidence,fill=value,colour=p<.05), shape=21,stroke=.35) +
      scale_colour_manual(values=c("FALSE"="#CAD0C9","TRUE"="#191919"),guide="none") +
      scale_size_continuous(name=expression(bold(-log[10](bolditalic(p)))),limits=c(.5,4.5),
         breaks=c(.5,2,4.5),range=c(.55,min(6,width_mm/n*.58)),
         guide=guide_legend(override.aes=list(fill="white",colour="black"))) +
      .hm_scale(d,width_mm) + .hm_axes(d,width_mm)
  })
