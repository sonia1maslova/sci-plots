register_recipe("circular","02_polar_profile","Six-domain connectivity profiles",120,100,.rose_cyan,
  draw=function(data,width_mm) {
    d <- if(is.data.frame(data)) data else data$profile
    if(!all(c("domain","group","value") %in% names(d)) ||
       !setequal(d$domain,.domains) || !setequal(d$group,c("SC","FC")) ||
       !all(table(d$domain,d$group)==1) || any(!is.finite(d$value) | d$value<0 | d$value>1))
      stop("Supply one value in [0,1] per domain and group.")
    axes <- data.frame(domain=.domains,angle=(seq_along(.domains)-1)*2*pi/6)
    axes$x <- sin(axes$angle); axes$y <- cos(axes$angle)
    vertical <- abs(axes$x) < .15
    axes$hjust <- ifelse(vertical,.5,ifelse(axes$x > 0,0,1))
    axes$vjust <- ifelse(vertical,ifelse(axes$y > 0,0,1),.5)
    d <- merge(d,axes,by="domain",sort=FALSE)
    d <- d[order(d$group,d$angle),]; d$group <- factor(d$group,levels=c("SC","FC"))
    rings <- do.call(rbind,lapply(c(.25,.5,.75,1),function(r) transform(axes,x=x*r,y=y*r,r=r)))
    ggplot() + geom_polygon(data=rings,aes(x,y,group=r),fill=NA,colour="#E2E8F0",linewidth=.29) +
      geom_segment(data=axes,aes(x=0,y=0,xend=x,yend=y),colour="#E2E8F0",linewidth=.29) +
      geom_polygon(data=d,aes(value*x,value*y,group=group,colour=group,fill=group),alpha=.22,linewidth=.65) +
      geom_point(data=d,aes(value*x,value*y,colour=group),size=1.65) +
      geom_text(data=axes,aes(x=1.10*x,y=1.13*y,label=domain,hjust=hjust,vjust=vjust),
                family=resolve_font_family(),fontface="bold",size=compute_typo_tokens(width_mm)$annot_mm) +
      scale_color_yuhdua() + scale_fill_yuhdua() + coord_fixed(xlim=c(-1.68,1.68),ylim=c(-1.30,1.30)) +
      labs(x=NULL,y=NULL,fill=NULL,colour=NULL) +
      theme_yuhdua(width_mm,axis.line=element_blank(),axis.ticks=element_blank(),
                   axis.text=element_blank(),legend.position="top")
  })
