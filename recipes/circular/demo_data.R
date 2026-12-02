.demo_circular <- function(variant=NULL) .seeded(925,function() {
  profiles <- expand.grid(domain=.domains,group=c("SC","FC"),stringsAsFactors=FALSE)
  profiles$value <- c(.61,.48,.82,.53,.72,.46,.78,.68,.57,.71,.56,.73) + runif(12,-.035,.035)
  list(phase=c(stats::rnorm(110,1.12,.85),runif(70,0,2*pi)) %% (2*pi),profile=profiles)
})
