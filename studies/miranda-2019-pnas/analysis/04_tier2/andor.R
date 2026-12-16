source("analysis/04_tier2/common.R")
x <- readRDS(file.path(cache,"stem.rds"))$d
a <- book("41591_2016_BFnm3984_MOESM12_ESM.xlsx")[,.(person=`TCGA ID`,Y=CloneNumber)]
d <- merge(x,a,by="person")
e <- readRDS(file.path(cache,"expands.rds"))$d
shared <- merge(d[,.(person,Y)],e[,.(person,Y)],by="person")
stopifnot(!anyDuplicated(d$person),all(shared$Y.x==shared$Y.y))
f <- lm(Y~S+site+CPE,d)
g <- lm(Y~S+site+CPE,e)
r <- readRDS("analysis/02_recode/checkpoints/tcga_scores.rds")$meta
e[,recode:=r$stemness[match(sample,r$sample_id)]]
h <- lm(Y~S+site+CPE,copy(e)[,S:=recode])
ticket("T2-04","confirmed","Different Andor workbook overlaps",
       "Does switching source change the adjusted slope or the patient total?",
       "The workbook switch changes coverage with identical counts on the overlap and both adjusted slopes remain positive.",
       figure_five=slope(f),figure_two=slope(g),source_change=change(f,g,d$person,e$person),
       common=nrow(shared),disagreements=sum(shared$Y.x!=shared$Y.y),
       added=setdiff(e$person,d$person),removed=I(setdiff(d$person,e$person)),
       figure_two_recode_scores=slope(h),score_change=change(g,h,e$person),
       pooled=rank_pair(d$S,d$Y,e$S,e$Y,d$person,e$person),
       pooled_score_change=rank_pair(e$S,e$Y,e$recode,e$Y))
