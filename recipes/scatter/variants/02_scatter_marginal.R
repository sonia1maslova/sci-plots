register_recipe("scatter","02_scatter_marginal","Correlation with marginal densities",120,105,.rose_cyan,
  draw=function(data,width_mm,p_value=NULL,xlab="Participation coefficient",ylab="Task selectivity") {
    d <- .scatter_rows(data)
    main <- .scatter_base(d,width_mm,p_value,xlab,ylab)
    stripped <- theme_void(base_family=resolve_font_family()) +
      theme(plot.background=element_rect(fill="white",colour=NA),plot.margin=margin(0,0,0,0))
    top <- ggplot(d,aes(x=x)) + geom_density(fill="#45AECF",alpha=.32,colour="#24758F",linewidth=.45) +
      scale_y_continuous(limits=function(lim)c(0,lim[2]*1.12)) +
      coord_cartesian(xlim=main$x,expand=FALSE) + stripped
    right <- ggplot(d,aes(y=y)) + geom_density(orientation="y",fill="#45AECF",alpha=.32,colour="#24758F",linewidth=.45) +
      scale_x_continuous(limits=function(lim)c(0,lim[2]*1.12)) +
      coord_cartesian(ylim=main$y,expand=FALSE) + stripped
    patchwork::wrap_plots(A=top,B=main$plot + theme(plot.margin=margin(0,0,2,2,unit="mm")),C=right,
                          design="A#\nBC",widths=c(1,.19),heights=c(.19,1))
  })
