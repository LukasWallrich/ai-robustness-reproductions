source("analysis/01_anchor/inputs.R")
source("analysis/03_tier1/estimators.R")
# Keep literal subID fields and workbook text, including leading zeroes and suffixes.
sheet <- function(name) {
  m <- as.data.frame(readxl::read_excel(workbook,name))
  stopifnot(!anyNA(m$ID),!anyDuplicated(m$ID))
  rownames(m) <- m$ID
  m
}
a <- sheet("Analysis Data")
v <- sheet("VisSearch_Raw")
audit <- sheet("AUDIT_Raw")[v$ID,]
ids <- a$ID
stopifnot(length(ids)==99,all(ids %in% v$ID),identical(v$ID,audit$ID),
          all(audit[ids,"AUDIT_TOTAL"]==a$AUDIT_TOTAL))
x <- a$AUDIT_TOTAL
ab <- a$Alcohol_AB_Mdiff
fields <- c("Alc_Present","Alc_Absent","NonAlc_Present","NonAlc_Absent")
processed <- as.matrix(a[fields])
raw <- as.matrix(v[c("Alcohol_Present","Alcohol_Absent","Non-Alcohol_Present","Non-Alcohol_Absent")])
colnames(raw) <- fields
d <- ((processed[,3]-processed[,1])+(processed[,4]-processed[,2]))/2
score_check <- list(max_cell_gap=max(abs(ab-d)),
                    max_stimuli_gap=max(abs(ab-(a$NonAlc_Stimuli-a$Alc_Stimuli))))
stopifnot(score_check$max_cell_gap <= .01+1e-10,score_check$max_stimuli_gap < 1e-10)
prefix <- c(beer="BeerT.Lemo",wine="WineT.Coke",cola="CokeT.Wine",lemonade="LemoT.Beer")
# Within each presence level the columns are beer, wine, cola, lemonade.
cols <- function(type) unname(unlist(lapply(c("Present","Absent"), function(p)
  paste(prefix,p,type,sep="."))))
collapse <- function(m) cbind((m[,1]+m[,2])/2,(m[,5]+m[,6])/2,
                              (m[,3]+m[,4])/2,(m[,7]+m[,8])/2)
beverage_rt <- as.matrix(v[cols("RT")])
counts <- 16*as.matrix(v[cols("Acc")])
close <- function(m,n) abs(m-n)<=pmax(1e-10,1e-8*pmax(abs(m),abs(n)))
hundredths <- function(m) sign(m)*floor(abs(m)*100+.5+1e-12)/100
verify <- function() {
  pre <- raw[ids,]
  notes <- grepl("re-coded",a$Notes)
  rounded <- !all(close(pre[!notes,],processed[!notes,]))
  mapped <- if(rounded) hundredths(pre) else pre
  changes <- !close(mapped,processed)
  checks <- list(equal_weights=all(close(pre,collapse(beverage_rt[ids,]))),
                 grid=!rounded || all(close(processed,hundredths(processed))),
                 unflagged_match=!any(changes[!notes,]),
                 identified=sum(notes)==2 && all((rowSums(changes)>0)==notes))
  list(pass=all(unlist(checks)),checks=checks,rounded=rounded,mapped=mapped,changes=changes)
}
verified <- verify()
trial_matrix <- function(t,fun) {
  z <- with(t[t$correct,],tapply(rt,list(id,beverage,presence),fun))
  cbind(z[ids,beverages,"present"],z[ids,beverages,"absent"])
}
decode <- function() {
  series <- c("AUDIT","ACQ","DMQ","VisualSearch")
  mats <- setNames(lapply(series,function(task) {
    paths <- Sys.glob(file.path(folder,paste0("*_",task,".mat")))
    m <- parallel::mclapply(paths, load_mat, mc.cores=3, mc.set.seed=FALSE)
    names(m) <- vapply(m,function(z)as.character(z$subID)[1],"")
    m
  }),series)
  keys <- names(mats$AUDIT)
  unique_sets <- all(vapply(mats,function(z)!anyDuplicated(names(z)) &&
    setequal(names(z),keys),TRUE))
  missing <- setdiff(v$ID,keys)
  extra <- setdiff(keys,v$ID)
  exceptional <- length(missing)==1 && length(extra)==1
  agree <- FALSE
  if(exceptional) {
    m <- mats$AUDIT[[extra]]
    agree <- m$age[1]==audit[missing,"Age"] && m$sex[1]==audit[missing,"Sex"] &&
      all(as.vector(m$audit)==unlist(audit[missing,paste0("AUDIT",1:10)]))
  }
  gid <- list(pass=unique_sets && agree,unique_sets=unique_sets,workbook_key=missing,
              mat_key=extra,demographics_and_items=agree,series=series,keys=length(keys))
  lookup <- readxl::read_excel("data/raw/VCS Task Stimuli/Stimuli Checks/Box_Coordinates.xlsx","Correct")
  boxes <- setNames(lookup$Correct_Response,normal_stim(lookup$Stimulus_Name))
  key <- setNames(v$ID,v$ID)
  if(exceptional) key[missing] <- extra
  vs <- mats$VisualSearch[key]
  order_code <- vapply(vs,function(m) {
    b <- as.vector(m$block)
    if(all(b==1:4)) 1 else if(all(b==4:1)) -1 else NA_real_
  },0)
  names(order_code) <- v$ID
  cb <- vapply(vs,function(m)m$CB[1],0)
  orders <- list(valid=all(is.finite(order_code)),cb_disagreements=sum(cb!=ifelse(order_code==1,1,2)))
  empty <- list(gid=gid,orders=orders,o=order_code,gate=list(pass=FALSE))
  if(!gid$pass || !orders$valid || anyDuplicated(names(boxes))) return(empty)
  t <- do.call(rbind,lapply(ids,function(id) {
    m <- mats$VisualSearch[[key[id]]]
    # Response columns follow the presentation order in block. Each stim_b
    # vector is indexed by its beverage number, including in reverse order.
    display <- normal_stim(unlist(m[paste0("stim_b",m$block)],use.names=FALSE))
    box <- unname(boxes[display])
    data.frame(id,display,expected_box=box,correct=as.vector(m$response_box)==box,
      rt=as.vector(m$response_time+m$onset),position=rep(1:4,each=32),trial=1:32,
      beverage=rep(c("beer","cola","wine","lemonade")[m$block],each=32),
      presence=ifelse(box==0,"absent","present"))
  }))
  t$cell <- paste(ifelse(t$beverage %in% beverages[1:2],"alc","nonalc"),t$presence,sep="_")
  layout <- all(is.finite(t$rt) & t$rt>0) && all(t$expected_box %in% 0:24) &&
    all(table(t$id,t$display)==1) && length(unique(t$display))==128 &&
    all(table(t$id,t$beverage,t$presence)==16)
  if(!layout) return(empty)
  released <- as.data.frame(suppressMessages(readxl::read_excel(
    "data/raw/Analysis Data [aggregate]/Raw Accuracy Data (exclusions removed).xlsx")))
  released <- released[!is.na(released$ID),] # omit the unkeyed summary row
  stopifnot(!anyDuplicated(released$ID),setequal(released$ID,ids))
  rownames(released) <- released$ID
  acc <- 16*as.matrix(released[ids,cols("Acc")])
  rt <- as.matrix(released[ids,cols("RT")])
  n <- trial_matrix(t,length)
  mu <- trial_matrix(t,mean)
  bad <- is.na(mu) | n!=acc | n!=counts[ids,] | abs(mu-rt)>.005 | abs(mu-beverage_rt[ids,])>.005
  k <- which(bad,arr.ind=TRUE)
  mismatches <- data.frame(id=ids[k[,1]],cell=cols("RT")[k[,2]],decoded_n=n[k],
    released_n=acc[k],raw_n=counts[ids,][k],decoded_rt=mu[k],released_rt=rt[k],raw_rt=beverage_rt[ids,][k])
  gate <- list(pass=mean(!bad)>=.99 && max(rowSums(bad))<=2,layout=layout,
    matches=sum(!bad),total=length(bad),max_mismatches=max(rowSums(bad)),mismatches=mismatches,
    min_correct=min(n),max_rt_error=max(abs(mu-rt)),max_raw_error=max(abs(mu-beverage_rt[ids,])))
  list(gid=gid,orders=orders,o=order_code,gate=gate,t=t)
}
