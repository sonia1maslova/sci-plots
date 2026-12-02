register_recipe("scatter","01_correlation_classic","Correlation with 95% confidence band",85,75,.rose_cyan,
  default=TRUE,draw=function(data,width_mm,p_value=NULL,xlab="Participation coefficient",ylab="Task selectivity")
    .scatter_base(.scatter_rows(data),width_mm,p_value,xlab,ylab)$plot)
