#Diversity Ideologies & White Resistance
#Studies 2-7 Power Analysis

#Loading Relevant Libraries

library(rjags)
source(file="~/Dropbox/Research/Research Tools and Materials/Statistics and Figures/Bayesian Analysis/DBDA2Eprograms/DBDA2E-utilities.R")

#Creating Data Frame for Power Analysis

WR_PA <- data.frame()

# Study 2 ----------------------------------------------

##Creating Study 2 Function

Study2_CBMC_minNforHDIpower = function( genPriorMode , genPriorN ,
                            HDImaxwid=NULL , nullVal=NULL , 
                            ROPE=c(max(0,nullVal-.02),min(1,nullVal+.02)) ,
                            desiredPower=0.8 , audPriorMode=0.5 , audPriorN=2 ,
                            HDImass=0.95 , initSampSize=20 , verbose=TRUE ) {
  # Check for argument consistency:
  if ( !xor( is.null(HDImaxwid) , is.null(nullVal) ) ) {
    stop("One and only one of HDImaxwid and nullVal must be specified.")
  }
  # Load HDIofICDF function if not already present:
  if ( !exists("HDIofICDF") ) source("DBDA2E-utilities.R")
  # Convert prior mode and N to a,b parameters of beta distribution:
  genPriorA = genPriorMode * (genPriorN-2) + 1
  genPriorB = ( 1.0 - genPriorMode ) * (genPriorN-2) + 1
  audPriorA = audPriorMode * (audPriorN-2) + 1
  audPriorB = ( 1.0 - audPriorMode ) * (audPriorN-2) + 1
  # Initialize loop for incrementing sampleSize:
  sampleSize = initSampSize
  notPowerfulEnough = TRUE
  # Increment sampleSize until desired power is achieved:
  while( notPowerfulEnough ) {
    zvec = 0:sampleSize # vector of all possible z values for N flips.
    # Compute probability of each z value for data-generating prior:
    pzvec = exp( lchoose( sampleSize , zvec )
                 + lbeta( zvec + genPriorA , sampleSize-zvec + genPriorB )
                 - lbeta( genPriorA , genPriorB ) )
    # For each z value, compute posterior HDI: 
    # hdiMat will hold HDI limits for each z:
    hdiMat = matrix( 0 , nrow=length(zvec) , ncol=2 )
    for ( zIdx in 1:length(zvec) ) {
      z = zvec[zIdx]
      hdiMat[zIdx,] = HDIofICDF( qbeta , 
                                 shape1 = z + audPriorA ,
                                 shape2 = sampleSize - z + audPriorB ,
                                 credMass = HDImass )
    }
    # Compute HDI widths:
    hdiWid = hdiMat[,2] - hdiMat[,1]
    # Sum the probabilities of outcomes with satisfactory HDI widths:
    if ( !is.null( HDImaxwid ) ) {
      powerHDI = sum( pzvec[ hdiWid < HDImaxwid ] )
    }
    # Sum the probabilities of outcomes with HDI excluding ROPE:
    if ( !is.null( nullVal ) ) {
      powerHDI = sum( pzvec[ hdiMat[,1] > ROPE[2] | hdiMat[,2] < ROPE[1] ] )
    }
    if ( verbose ) {
      cat( " For sample size = ", sampleSize , ", power = " , powerHDI ,
           "\n" , sep="" ) ; flush.console()
    }
    if ( powerHDI >= desiredPower ) {  # If desired power is attained,
      notPowerfulEnough = FALSE       # set flag to stop,
    } 
    if (sampleSize == 199){
      powerHDI <- as.numeric(powerHDI)
    }
    if (sampleSize == 199){
      dftemp <- data.frame()
    }
    if (sampleSize == 199){
      dftemp <- rbind(dftemp, powerHDI)
    }
    if (sampleSize == 199){
      names(dftemp)[1] <- 'Power'
    }
    if (sampleSize == 199){
      write.csv(dftemp, file="~/Desktop/Study2PA_CBMC.csv")
    }
    if (sampleSize == 199){break}
  } # End while( notPowerfulEnough ).
  # Return the sample size that achieved the desired power:
  return( sampleSize )
} # End of function.


#Calculating Power Analysis

ROPE_lb <- -2
ROPE_ub <- 2
repeat {
  ROPE_lb <- ROPE_lb + .001
  ROPE_ub <- ROPE_ub - .001
  
  sampSize = Study2_CBMC_minNforHDIpower(genPriorMode=0, genPriorN=2,
                           HDImaxwid=NULL, nullVal=0, ROPE=c (ROPE_lb,ROPE_ub),
                           desiredPower=0.8,
                           audPriorMode=0, audPriorN=1,
                           HDImass=0.95, initSampSize=SCREENED_SAMPLE_SIZE, verbose=TRUE )

  Study2_PA <- read.csv(file="~/Desktop/Study2PA_CBMC.csv")
  Study2_PA$Rope_LB <- ROPE_lb
  Study2_PA$Rope_UB <- ROPE_ub
  if (Study2_PA$Power >= .80){break}
}

#Storing Power Analysis

names(Study2_PA)[1] <- 'Study'
Study2_PA$Study <- 2
Study2_PA$Comparison <- "CB vs MC"
Study2_PA$N <- 199
  
# Study 3 ----------------------------------------------

##Creating Study 3 Function

Study3_CBMC_minNforHDIpower = function( genPriorMode , genPriorN ,
                                        HDImaxwid=NULL , nullVal=NULL , 
                                        ROPE=c(max(0,nullVal-.02),min(1,nullVal+.02)) ,
                                        desiredPower=0.8 , audPriorMode=0.5 , audPriorN=2 ,
                                        HDImass=0.95 , initSampSize=20 , verbose=TRUE ) {
  # Check for argument consistency:
  if ( !xor( is.null(HDImaxwid) , is.null(nullVal) ) ) {
    stop("One and only one of HDImaxwid and nullVal must be specified.")
  }
  # Load HDIofICDF function if not already present:
  if ( !exists("HDIofICDF") ) source("DBDA2E-utilities.R")
  # Convert prior mode and N to a,b parameters of beta distribution:
  genPriorA = genPriorMode * (genPriorN-2) + 1
  genPriorB = ( 1.0 - genPriorMode ) * (genPriorN-2) + 1
  audPriorA = audPriorMode * (audPriorN-2) + 1
  audPriorB = ( 1.0 - audPriorMode ) * (audPriorN-2) + 1
  # Initialize loop for incrementing sampleSize:
  sampleSize = initSampSize
  notPowerfulEnough = TRUE
  # Increment sampleSize until desired power is achieved:
  while( notPowerfulEnough ) {
    zvec = 0:sampleSize # vector of all possible z values for N flips.
    # Compute probability of each z value for data-generating prior:
    pzvec = exp( lchoose( sampleSize , zvec )
                 + lbeta( zvec + genPriorA , sampleSize-zvec + genPriorB )
                 - lbeta( genPriorA , genPriorB ) )
    # For each z value, compute posterior HDI: 
    # hdiMat will hold HDI limits for each z:
    hdiMat = matrix( 0 , nrow=length(zvec) , ncol=2 )
    for ( zIdx in 1:length(zvec) ) {
      z = zvec[zIdx]
      hdiMat[zIdx,] = HDIofICDF( qbeta , 
                                 shape1 = z + audPriorA ,
                                 shape2 = sampleSize - z + audPriorB ,
                                 credMass = HDImass )
    }
    # Compute HDI widths:
    hdiWid = hdiMat[,2] - hdiMat[,1]
    # Sum the probabilities of outcomes with satisfactory HDI widths:
    if ( !is.null( HDImaxwid ) ) {
      powerHDI = sum( pzvec[ hdiWid < HDImaxwid ] )
    }
    # Sum the probabilities of outcomes with HDI excluding ROPE:
    if ( !is.null( nullVal ) ) {
      powerHDI = sum( pzvec[ hdiMat[,1] > ROPE[2] | hdiMat[,2] < ROPE[1] ] )
    }
    if ( verbose ) {
      cat( " For sample size = ", sampleSize , ", power = " , powerHDI ,
           "\n" , sep="" ) ; flush.console()
    }
    if ( powerHDI >= desiredPower ) {  # If desired power is attained,
      notPowerfulEnough = FALSE       # set flag to stop,
    } 
    if (sampleSize == 221){
      powerHDI <- as.numeric(powerHDI)
    }
    if (sampleSize == 221){
      dftemp <- data.frame()
    }
    if (sampleSize == 221){
      dftemp <- rbind(dftemp, powerHDI)
    }
    if (sampleSize == 221){
      names(dftemp)[1] <- 'Power'
    }
    if (sampleSize == 221){
      write.csv(dftemp, file="~/Desktop/Study3PA_CBMC.csv")
    }
    if (sampleSize == 221){break}
  } # End while( notPowerfulEnough ).
  # Return the sample size that achieved the desired power:
  return( sampleSize )
} # End of function.


#Calculating Power Analysis

ROPE_lb <- -2
ROPE_ub <- 2
repeat {
  ROPE_lb <- ROPE_lb + .001
  ROPE_ub <- ROPE_ub - .001
  
  sampSize = Study3_CBMC_minNforHDIpower(genPriorMode=0, genPriorN=2,
                                         HDImaxwid=NULL, nullVal=0, ROPE=c (ROPE_lb,ROPE_ub),
                                         desiredPower=0.8,
                                         audPriorMode=0, audPriorN=1,
                                         HDImass=0.95, initSampSize=SCREENED_SAMPLE_SIZE, verbose=TRUE )
  
  Study3_PA <- read.csv(file="~/Desktop/Study3PA_CBMC.csv")
  Study3_PA$Rope_LB <- ROPE_lb
  Study3_PA$Rope_UB <- ROPE_ub
  if (Study3_PA$Power >= .80){break}
}

#Storing Power Analysis

names(Study3_PA)[1] <- 'Study'
Study3_PA$Study <- 3
Study3_PA$Comparison <- "CB vs MC"
Study3_PA$N <- 221


# Study 4 ----------------------------------------------

##Creating Study 4 Function

Study4_CBMC_minNforHDIpower = function( genPriorMode , genPriorN ,
                                        HDImaxwid=NULL , nullVal=NULL , 
                                        ROPE=c(max(0,nullVal-.02),min(1,nullVal+.02)) ,
                                        desiredPower=0.8 , audPriorMode=0.5 , audPriorN=2 ,
                                        HDImass=0.95 , initSampSize=20 , verbose=TRUE ) {
  # Check for argument consistency:
  if ( !xor( is.null(HDImaxwid) , is.null(nullVal) ) ) {
    stop("One and only one of HDImaxwid and nullVal must be specified.")
  }
  # Load HDIofICDF function if not already present:
  if ( !exists("HDIofICDF") ) source("DBDA2E-utilities.R")
  # Convert prior mode and N to a,b parameters of beta distribution:
  genPriorA = genPriorMode * (genPriorN-2) + 1
  genPriorB = ( 1.0 - genPriorMode ) * (genPriorN-2) + 1
  audPriorA = audPriorMode * (audPriorN-2) + 1
  audPriorB = ( 1.0 - audPriorMode ) * (audPriorN-2) + 1
  # Initialize loop for incrementing sampleSize:
  sampleSize = initSampSize
  notPowerfulEnough = TRUE
  # Increment sampleSize until desired power is achieved:
  while( notPowerfulEnough ) {
    zvec = 0:sampleSize # vector of all possible z values for N flips.
    # Compute probability of each z value for data-generating prior:
    pzvec = exp( lchoose( sampleSize , zvec )
                 + lbeta( zvec + genPriorA , sampleSize-zvec + genPriorB )
                 - lbeta( genPriorA , genPriorB ) )
    # For each z value, compute posterior HDI: 
    # hdiMat will hold HDI limits for each z:
    hdiMat = matrix( 0 , nrow=length(zvec) , ncol=2 )
    for ( zIdx in 1:length(zvec) ) {
      z = zvec[zIdx]
      hdiMat[zIdx,] = HDIofICDF( qbeta , 
                                 shape1 = z + audPriorA ,
                                 shape2 = sampleSize - z + audPriorB ,
                                 credMass = HDImass )
    }
    # Compute HDI widths:
    hdiWid = hdiMat[,2] - hdiMat[,1]
    # Sum the probabilities of outcomes with satisfactory HDI widths:
    if ( !is.null( HDImaxwid ) ) {
      powerHDI = sum( pzvec[ hdiWid < HDImaxwid ] )
    }
    # Sum the probabilities of outcomes with HDI excluding ROPE:
    if ( !is.null( nullVal ) ) {
      powerHDI = sum( pzvec[ hdiMat[,1] > ROPE[2] | hdiMat[,2] < ROPE[1] ] )
    }
    if ( verbose ) {
      cat( " For sample size = ", sampleSize , ", power = " , powerHDI ,
           "\n" , sep="" ) ; flush.console()
    }
    if ( powerHDI >= desiredPower ) {  # If desired power is attained,
      notPowerfulEnough = FALSE       # set flag to stop,
    } 
    if (sampleSize == 393){
      powerHDI <- as.numeric(powerHDI)
    }
    if (sampleSize == 393){
      dftemp <- data.frame()
    }
    if (sampleSize == 393){
      dftemp <- rbind(dftemp, powerHDI)
    }
    if (sampleSize == 393){
      names(dftemp)[1] <- 'Power'
    }
    if (sampleSize == 393){
      write.csv(dftemp, file="~/Desktop/Study4PA_CBMC.csv")
    }
    if (sampleSize == 393){break}
  } # End while( notPowerfulEnough ).
  # Return the sample size that achieved the desired power:
  return( sampleSize )
} # End of function.


#Calculating Power Analysis

ROPE_lb <- -2
ROPE_ub <- 2
repeat {
  ROPE_lb <- ROPE_lb + .001
  ROPE_ub <- ROPE_ub - .001
  
  sampSize = Study4_CBMC_minNforHDIpower(genPriorMode=0, genPriorN=2,
                                         HDImaxwid=NULL, nullVal=0, ROPE=c (ROPE_lb,ROPE_ub),
                                         desiredPower=0.8,
                                         audPriorMode=0, audPriorN=1,
                                         HDImass=0.95, initSampSize=SCREENED_SAMPLE_SIZE, verbose=TRUE )
  
  Study4_PA <- read.csv(file="~/Desktop/Study4PA_CBMC.csv")
  Study4_PA$Rope_LB <- ROPE_lb
  Study4_PA$Rope_UB <- ROPE_ub
  if (Study4_PA$Power >= .80){break}
}

#Storing Power Analysis

names(Study4_PA)[1] <- 'Study'
Study4_PA$Study <- 4
Study4_PA$Comparison <- "CB vs MC"
Study4_PA$N <- 393

# Study 5 Colorblind versus Multicultural ----------------------------------------------

##Creating Study 5 Function

Study5_CBMC_minNforHDIpower = function( genPriorMode , genPriorN ,
                                        HDImaxwid=NULL , nullVal=NULL , 
                                        ROPE=c(max(0,nullVal-.02),min(1,nullVal+.02)) ,
                                        desiredPower=0.8 , audPriorMode=0.5 , audPriorN=2 ,
                                        HDImass=0.95 , initSampSize=20 , verbose=TRUE ) {
  # Check for argument consistency:
  if ( !xor( is.null(HDImaxwid) , is.null(nullVal) ) ) {
    stop("One and only one of HDImaxwid and nullVal must be specified.")
  }
  # Load HDIofICDF function if not already present:
  if ( !exists("HDIofICDF") ) source("DBDA2E-utilities.R")
  # Convert prior mode and N to a,b parameters of beta distribution:
  genPriorA = genPriorMode * (genPriorN-2) + 1
  genPriorB = ( 1.0 - genPriorMode ) * (genPriorN-2) + 1
  audPriorA = audPriorMode * (audPriorN-2) + 1
  audPriorB = ( 1.0 - audPriorMode ) * (audPriorN-2) + 1
  # Initialize loop for incrementing sampleSize:
  sampleSize = initSampSize
  notPowerfulEnough = TRUE
  # Increment sampleSize until desired power is achieved:
  while( notPowerfulEnough ) {
    zvec = 0:sampleSize # vector of all possible z values for N flips.
    # Compute probability of each z value for data-generating prior:
    pzvec = exp( lchoose( sampleSize , zvec )
                 + lbeta( zvec + genPriorA , sampleSize-zvec + genPriorB )
                 - lbeta( genPriorA , genPriorB ) )
    # For each z value, compute posterior HDI: 
    # hdiMat will hold HDI limits for each z:
    hdiMat = matrix( 0 , nrow=length(zvec) , ncol=2 )
    for ( zIdx in 1:length(zvec) ) {
      z = zvec[zIdx]
      hdiMat[zIdx,] = HDIofICDF( qbeta , 
                                 shape1 = z + audPriorA ,
                                 shape2 = sampleSize - z + audPriorB ,
                                 credMass = HDImass )
    }
    # Compute HDI widths:
    hdiWid = hdiMat[,2] - hdiMat[,1]
    # Sum the probabilities of outcomes with satisfactory HDI widths:
    if ( !is.null( HDImaxwid ) ) {
      powerHDI = sum( pzvec[ hdiWid < HDImaxwid ] )
    }
    # Sum the probabilities of outcomes with HDI excluding ROPE:
    if ( !is.null( nullVal ) ) {
      powerHDI = sum( pzvec[ hdiMat[,1] > ROPE[2] | hdiMat[,2] < ROPE[1] ] )
    }
    if ( verbose ) {
      cat( " For sample size = ", sampleSize , ", power = " , powerHDI ,
           "\n" , sep="" ) ; flush.console()
    }
    if ( powerHDI >= desiredPower ) {  # If desired power is attained,
      notPowerfulEnough = FALSE       # set flag to stop,
    } 
    if (sampleSize == 183){
      powerHDI <- as.numeric(powerHDI)
    }
    if (sampleSize == 183){
      dftemp <- data.frame()
    }
    if (sampleSize == 183){
      dftemp <- rbind(dftemp, powerHDI)
    }
    if (sampleSize == 183){
      names(dftemp)[1] <- 'Power'
    }
    if (sampleSize == 183){
      write.csv(dftemp, file="~/Desktop/Study5PA_CBMC.csv")
    }
    if (sampleSize == 183){break}
  } # End while( notPowerfulEnough ).
  # Return the sample size that achieved the desired power:
  return( sampleSize )
} # End of function.


#Calculating Power Analysis

ROPE_lb <- -2
ROPE_ub <- 2
repeat {
  ROPE_lb <- ROPE_lb + .001
  ROPE_ub <- ROPE_ub - .001
  
  sampSize = Study5_CBMC_minNforHDIpower(genPriorMode=0, genPriorN=2,
                                         HDImaxwid=NULL, nullVal=0, ROPE=c (ROPE_lb,ROPE_ub),
                                         desiredPower=0.8,
                                         audPriorMode=0, audPriorN=1,
                                         HDImass=0.95, initSampSize=SCREENED_SAMPLE_SIZE, verbose=TRUE )
  
  Study5PA_CBMC <- read.csv(file="~/Desktop/Study5PA_CBMC.csv")
  Study5PA_CBMC$Rope_LB <- ROPE_lb
  Study5PA_CBMC$Rope_UB <- ROPE_ub
  if (Study5PA_CBMC$Power >= .80){break}
}

#Storing Power Analysis

names(Study5PA_CBMC)[1] <- 'Study'
Study5PA_CBMC$Study <- 5
Study5PA_CBMC$Comparison <- "CB vs MC"
Study5PA_CBMC$N <- 183

# Study 5 Multicultural versus AIM ----------------------------------------------

##Creating Study 5 Function

Study5_MCAIM_minNforHDIpower = function( genPriorMode , genPriorN ,
                                        HDImaxwid=NULL , nullVal=NULL , 
                                        ROPE=c(max(0,nullVal-.02),min(1,nullVal+.02)) ,
                                        desiredPower=0.8 , audPriorMode=0.5 , audPriorN=2 ,
                                        HDImass=0.95 , initSampSize=20 , verbose=TRUE ) {
  # Check for argument consistency:
  if ( !xor( is.null(HDImaxwid) , is.null(nullVal) ) ) {
    stop("One and only one of HDImaxwid and nullVal must be specified.")
  }
  # Load HDIofICDF function if not already present:
  if ( !exists("HDIofICDF") ) source("DBDA2E-utilities.R")
  # Convert prior mode and N to a,b parameters of beta distribution:
  genPriorA = genPriorMode * (genPriorN-2) + 1
  genPriorB = ( 1.0 - genPriorMode ) * (genPriorN-2) + 1
  audPriorA = audPriorMode * (audPriorN-2) + 1
  audPriorB = ( 1.0 - audPriorMode ) * (audPriorN-2) + 1
  # Initialize loop for incrementing sampleSize:
  sampleSize = initSampSize
  notPowerfulEnough = TRUE
  # Increment sampleSize until desired power is achieved:
  while( notPowerfulEnough ) {
    zvec = 0:sampleSize # vector of all possible z values for N flips.
    # Compute probability of each z value for data-generating prior:
    pzvec = exp( lchoose( sampleSize , zvec )
                 + lbeta( zvec + genPriorA , sampleSize-zvec + genPriorB )
                 - lbeta( genPriorA , genPriorB ) )
    # For each z value, compute posterior HDI: 
    # hdiMat will hold HDI limits for each z:
    hdiMat = matrix( 0 , nrow=length(zvec) , ncol=2 )
    for ( zIdx in 1:length(zvec) ) {
      z = zvec[zIdx]
      hdiMat[zIdx,] = HDIofICDF( qbeta , 
                                 shape1 = z + audPriorA ,
                                 shape2 = sampleSize - z + audPriorB ,
                                 credMass = HDImass )
    }
    # Compute HDI widths:
    hdiWid = hdiMat[,2] - hdiMat[,1]
    # Sum the probabilities of outcomes with satisfactory HDI widths:
    if ( !is.null( HDImaxwid ) ) {
      powerHDI = sum( pzvec[ hdiWid < HDImaxwid ] )
    }
    # Sum the probabilities of outcomes with HDI excluding ROPE:
    if ( !is.null( nullVal ) ) {
      powerHDI = sum( pzvec[ hdiMat[,1] > ROPE[2] | hdiMat[,2] < ROPE[1] ] )
    }
    if ( verbose ) {
      cat( " For sample size = ", sampleSize , ", power = " , powerHDI ,
           "\n" , sep="" ) ; flush.console()
    }
    if ( powerHDI >= desiredPower ) {  # If desired power is attained,
      notPowerfulEnough = FALSE       # set flag to stop,
    } 
    if (sampleSize == 180){
      powerHDI <- as.numeric(powerHDI)
    }
    if (sampleSize == 180){
      dftemp <- data.frame()
    }
    if (sampleSize == 180){
      dftemp <- rbind(dftemp, powerHDI)
    }
    if (sampleSize == 180){
      names(dftemp)[1] <- 'Power'
    }
    if (sampleSize == 180){
      write.csv(dftemp, file="~/Desktop/Study5PA_MCAIM.csv")
    }
    if (sampleSize == 180){break}
  } # End while( notPowerfulEnough ).
  # Return the sample size that achieved the desired power:
  return( sampleSize )
} # End of function.


#Calculating Power Analysis

ROPE_lb <- -2
ROPE_ub <- 2
repeat {
  ROPE_lb <- ROPE_lb + .001
  ROPE_ub <- ROPE_ub - .001
  
  sampSize = Study5_MCAIM_minNforHDIpower(genPriorMode=0, genPriorN=2,
                                         HDImaxwid=NULL, nullVal=0, ROPE=c (ROPE_lb,ROPE_ub),
                                         desiredPower=0.8,
                                         audPriorMode=0, audPriorN=1,
                                         HDImass=0.95, initSampSize=SCREENED_SAMPLE_SIZE, verbose=TRUE )
  
  Study5PA_MCAIM <- read.csv(file="~/Desktop/Study5PA_MCAIM.csv")
  Study5PA_MCAIM$Rope_LB <- ROPE_lb
  Study5PA_MCAIM$Rope_UB <- ROPE_ub
  if (Study5PA_MCAIM$Power >= .80){break}
}

#Storing Power Analysis

names(Study5PA_MCAIM)[1] <- 'Study'
Study5PA_MCAIM$Study <- 5
Study5PA_MCAIM$Comparison <- "MC vs AIM"
Study5PA_MCAIM$N <- 180

# Study 6 Colorblind versus Multicultural ----------------------------------------------

##Creating Study 6 Function

Study6_CBMC_minNforHDIpower = function( genPriorMode , genPriorN ,
                                        HDImaxwid=NULL , nullVal=NULL , 
                                        ROPE=c(max(0,nullVal-.02),min(1,nullVal+.02)) ,
                                        desiredPower=0.8 , audPriorMode=0.5 , audPriorN=2 ,
                                        HDImass=0.95 , initSampSize=20 , verbose=TRUE ) {
  # Check for argument consistency:
  if ( !xor( is.null(HDImaxwid) , is.null(nullVal) ) ) {
    stop("One and only one of HDImaxwid and nullVal must be specified.")
  }
  # Load HDIofICDF function if not already present:
  if ( !exists("HDIofICDF") ) source("DBDA2E-utilities.R")
  # Convert prior mode and N to a,b parameters of beta distribution:
  genPriorA = genPriorMode * (genPriorN-2) + 1
  genPriorB = ( 1.0 - genPriorMode ) * (genPriorN-2) + 1
  audPriorA = audPriorMode * (audPriorN-2) + 1
  audPriorB = ( 1.0 - audPriorMode ) * (audPriorN-2) + 1
  # Initialize loop for incrementing sampleSize:
  sampleSize = initSampSize
  notPowerfulEnough = TRUE
  # Increment sampleSize until desired power is achieved:
  while( notPowerfulEnough ) {
    zvec = 0:sampleSize # vector of all possible z values for N flips.
    # Compute probability of each z value for data-generating prior:
    pzvec = exp( lchoose( sampleSize , zvec )
                 + lbeta( zvec + genPriorA , sampleSize-zvec + genPriorB )
                 - lbeta( genPriorA , genPriorB ) )
    # For each z value, compute posterior HDI: 
    # hdiMat will hold HDI limits for each z:
    hdiMat = matrix( 0 , nrow=length(zvec) , ncol=2 )
    for ( zIdx in 1:length(zvec) ) {
      z = zvec[zIdx]
      hdiMat[zIdx,] = HDIofICDF( qbeta , 
                                 shape1 = z + audPriorA ,
                                 shape2 = sampleSize - z + audPriorB ,
                                 credMass = HDImass )
    }
    # Compute HDI widths:
    hdiWid = hdiMat[,2] - hdiMat[,1]
    # Sum the probabilities of outcomes with satisfactory HDI widths:
    if ( !is.null( HDImaxwid ) ) {
      powerHDI = sum( pzvec[ hdiWid < HDImaxwid ] )
    }
    # Sum the probabilities of outcomes with HDI excluding ROPE:
    if ( !is.null( nullVal ) ) {
      powerHDI = sum( pzvec[ hdiMat[,1] > ROPE[2] | hdiMat[,2] < ROPE[1] ] )
    }
    if ( verbose ) {
      cat( " For sample size = ", sampleSize , ", power = " , powerHDI ,
           "\n" , sep="" ) ; flush.console()
    }
    if ( powerHDI >= desiredPower ) {  # If desired power is attained,
      notPowerfulEnough = FALSE       # set flag to stop,
    } 
    if (sampleSize == 159){
      powerHDI <- as.numeric(powerHDI)
    }
    if (sampleSize == 159){
      dftemp <- data.frame()
    }
    if (sampleSize == 159){
      dftemp <- rbind(dftemp, powerHDI)
    }
    if (sampleSize == 159){
      names(dftemp)[1] <- 'Power'
    }
    if (sampleSize == 159){
      write.csv(dftemp, file="~/Desktop/Study6PA_CBMC.csv")
    }
    if (sampleSize == 159){break}
  } # End while( notPowerfulEnough ).
  # Return the sample size that achieved the desired power:
  return( sampleSize )
} # End of function.


#Calculating Power Analysis

ROPE_lb <- -2
ROPE_ub <- 2
repeat {
  ROPE_lb <- ROPE_lb + .001
  ROPE_ub <- ROPE_ub - .001
  
  sampSize = Study6_CBMC_minNforHDIpower(genPriorMode=0, genPriorN=2,
                                         HDImaxwid=NULL, nullVal=0, ROPE=c (ROPE_lb,ROPE_ub),
                                         desiredPower=0.8,
                                         audPriorMode=0, audPriorN=1,
                                         HDImass=0.95, initSampSize=SCREENED_SAMPLE_SIZE, verbose=TRUE )
  
  Study6PA_CBMC <- read.csv(file="~/Desktop/Study6PA_CBMC.csv")
  Study6PA_CBMC$Rope_LB <- ROPE_lb
  Study6PA_CBMC$Rope_UB <- ROPE_ub
  if (Study6PA_CBMC$Power >= .80){break}
}

#Storing Power Analysis

names(Study6PA_CBMC)[1] <- 'Study'
Study6PA_CBMC$Study <- 6
Study6PA_CBMC$Comparison <- "CB vs MC"
Study6PA_CBMC$N <- 159


# Study 6 Multicultural versus AIM ----------------------------------------------

##Creating Study 6 Function

Study6_MCAIM_minNforHDIpower = function( genPriorMode , genPriorN ,
                                         HDImaxwid=NULL , nullVal=NULL , 
                                         ROPE=c(max(0,nullVal-.02),min(1,nullVal+.02)) ,
                                         desiredPower=0.8 , audPriorMode=0.5 , audPriorN=2 ,
                                         HDImass=0.95 , initSampSize=20 , verbose=TRUE ) {
  # Check for argument consistency:
  if ( !xor( is.null(HDImaxwid) , is.null(nullVal) ) ) {
    stop("One and only one of HDImaxwid and nullVal must be specified.")
  }
  # Load HDIofICDF function if not already present:
  if ( !exists("HDIofICDF") ) source("DBDA2E-utilities.R")
  # Convert prior mode and N to a,b parameters of beta distribution:
  genPriorA = genPriorMode * (genPriorN-2) + 1
  genPriorB = ( 1.0 - genPriorMode ) * (genPriorN-2) + 1
  audPriorA = audPriorMode * (audPriorN-2) + 1
  audPriorB = ( 1.0 - audPriorMode ) * (audPriorN-2) + 1
  # Initialize loop for incrementing sampleSize:
  sampleSize = initSampSize
  notPowerfulEnough = TRUE
  # Increment sampleSize until desired power is achieved:
  while( notPowerfulEnough ) {
    zvec = 0:sampleSize # vector of all possible z values for N flips.
    # Compute probability of each z value for data-generating prior:
    pzvec = exp( lchoose( sampleSize , zvec )
                 + lbeta( zvec + genPriorA , sampleSize-zvec + genPriorB )
                 - lbeta( genPriorA , genPriorB ) )
    # For each z value, compute posterior HDI: 
    # hdiMat will hold HDI limits for each z:
    hdiMat = matrix( 0 , nrow=length(zvec) , ncol=2 )
    for ( zIdx in 1:length(zvec) ) {
      z = zvec[zIdx]
      hdiMat[zIdx,] = HDIofICDF( qbeta , 
                                 shape1 = z + audPriorA ,
                                 shape2 = sampleSize - z + audPriorB ,
                                 credMass = HDImass )
    }
    # Compute HDI widths:
    hdiWid = hdiMat[,2] - hdiMat[,1]
    # Sum the probabilities of outcomes with satisfactory HDI widths:
    if ( !is.null( HDImaxwid ) ) {
      powerHDI = sum( pzvec[ hdiWid < HDImaxwid ] )
    }
    # Sum the probabilities of outcomes with HDI excluding ROPE:
    if ( !is.null( nullVal ) ) {
      powerHDI = sum( pzvec[ hdiMat[,1] > ROPE[2] | hdiMat[,2] < ROPE[1] ] )
    }
    if ( verbose ) {
      cat( " For sample size = ", sampleSize , ", power = " , powerHDI ,
           "\n" , sep="" ) ; flush.console()
    }
    if ( powerHDI >= desiredPower ) {  # If desired power is attained,
      notPowerfulEnough = FALSE       # set flag to stop,
    } 
    if (sampleSize == 167){
      powerHDI <- as.numeric(powerHDI)
    }
    if (sampleSize == 167){
      dftemp <- data.frame()
    }
    if (sampleSize == 167){
      dftemp <- rbind(dftemp, powerHDI)
    }
    if (sampleSize == 167){
      names(dftemp)[1] <- 'Power'
    }
    if (sampleSize == 167){
      write.csv(dftemp, file="~/Desktop/Study6PA_MCAIM.csv")
    }
    if (sampleSize == 167){break}
  } # End while( notPowerfulEnough ).
  # Return the sample size that achieved the desired power:
  return( sampleSize )
} # End of function.


#Calculating Power Analysis

ROPE_lb <- -2
ROPE_ub <- 2
repeat {
  ROPE_lb <- ROPE_lb + .001
  ROPE_ub <- ROPE_ub - .001
  
  sampSize = Study6_MCAIM_minNforHDIpower(genPriorMode=0, genPriorN=2,
                                          HDImaxwid=NULL, nullVal=0, ROPE=c (ROPE_lb,ROPE_ub),
                                          desiredPower=0.8,
                                          audPriorMode=0, audPriorN=1,
                                          HDImass=0.95, initSampSize=SCREENED_SAMPLE_SIZE, verbose=TRUE )
  
  Study6PA_MCAIM <- read.csv(file="~/Desktop/Study6PA_MCAIM.csv")
  Study6PA_MCAIM$Rope_LB <- ROPE_lb
  Study6PA_MCAIM$Rope_UB <- ROPE_ub
  if (Study6PA_MCAIM$Power >= .80){break}
}

#Storing Power Analysis

names(Study6PA_MCAIM)[1] <- 'Study'
Study6PA_MCAIM$Study <- 6
Study6PA_MCAIM$Comparison <- "MC vs AIM"
Study6PA_MCAIM$N <- 167

# Study 6 Multicultural versus Exclusive Multicultural ----------------------------------------------

##Creating Study 6 Function

Study6_MCEMC_minNforHDIpower = function( genPriorMode , genPriorN ,
                                         HDImaxwid=NULL , nullVal=NULL , 
                                         ROPE=c(max(0,nullVal-.02),min(1,nullVal+.02)) ,
                                         desiredPower=0.8 , audPriorMode=0.5 , audPriorN=2 ,
                                         HDImass=0.95 , initSampSize=20 , verbose=TRUE ) {
  # Check for argument consistency:
  if ( !xor( is.null(HDImaxwid) , is.null(nullVal) ) ) {
    stop("One and only one of HDImaxwid and nullVal must be specified.")
  }
  # Load HDIofICDF function if not already present:
  if ( !exists("HDIofICDF") ) source("DBDA2E-utilities.R")
  # Convert prior mode and N to a,b parameters of beta distribution:
  genPriorA = genPriorMode * (genPriorN-2) + 1
  genPriorB = ( 1.0 - genPriorMode ) * (genPriorN-2) + 1
  audPriorA = audPriorMode * (audPriorN-2) + 1
  audPriorB = ( 1.0 - audPriorMode ) * (audPriorN-2) + 1
  # Initialize loop for incrementing sampleSize:
  sampleSize = initSampSize
  notPowerfulEnough = TRUE
  # Increment sampleSize until desired power is achieved:
  while( notPowerfulEnough ) {
    zvec = 0:sampleSize # vector of all possible z values for N flips.
    # Compute probability of each z value for data-generating prior:
    pzvec = exp( lchoose( sampleSize , zvec )
                 + lbeta( zvec + genPriorA , sampleSize-zvec + genPriorB )
                 - lbeta( genPriorA , genPriorB ) )
    # For each z value, compute posterior HDI: 
    # hdiMat will hold HDI limits for each z:
    hdiMat = matrix( 0 , nrow=length(zvec) , ncol=2 )
    for ( zIdx in 1:length(zvec) ) {
      z = zvec[zIdx]
      hdiMat[zIdx,] = HDIofICDF( qbeta , 
                                 shape1 = z + audPriorA ,
                                 shape2 = sampleSize - z + audPriorB ,
                                 credMass = HDImass )
    }
    # Compute HDI widths:
    hdiWid = hdiMat[,2] - hdiMat[,1]
    # Sum the probabilities of outcomes with satisfactory HDI widths:
    if ( !is.null( HDImaxwid ) ) {
      powerHDI = sum( pzvec[ hdiWid < HDImaxwid ] )
    }
    # Sum the probabilities of outcomes with HDI excluding ROPE:
    if ( !is.null( nullVal ) ) {
      powerHDI = sum( pzvec[ hdiMat[,1] > ROPE[2] | hdiMat[,2] < ROPE[1] ] )
    }
    if ( verbose ) {
      cat( " For sample size = ", sampleSize , ", power = " , powerHDI ,
           "\n" , sep="" ) ; flush.console()
    }
    if ( powerHDI >= desiredPower ) {  # If desired power is attained,
      notPowerfulEnough = FALSE       # set flag to stop,
    } 
    if (sampleSize == 160){
      powerHDI <- as.numeric(powerHDI)
    }
    if (sampleSize == 160){
      dftemp <- data.frame()
    }
    if (sampleSize == 160){
      dftemp <- rbind(dftemp, powerHDI)
    }
    if (sampleSize == 160){
      names(dftemp)[1] <- 'Power'
    }
    if (sampleSize == 160){
      write.csv(dftemp, file="~/Desktop/Study6PA_MCEMC.csv")
    }
    if (sampleSize == 160){break}
  } # End while( notPowerfulEnough ).
  # Return the sample size that achieved the desired power:
  return( sampleSize )
} # End of function.


#Calculating Power Analysis

ROPE_lb <- -2
ROPE_ub <- 2
repeat {
  ROPE_lb <- ROPE_lb + .001
  ROPE_ub <- ROPE_ub - .001
  
  sampSize = Study6_MCEMC_minNforHDIpower(genPriorMode=0, genPriorN=2,
                                          HDImaxwid=NULL, nullVal=0, ROPE=c (ROPE_lb,ROPE_ub),
                                          desiredPower=0.8,
                                          audPriorMode=0, audPriorN=1,
                                          HDImass=0.95, initSampSize=SCREENED_SAMPLE_SIZE, verbose=TRUE )
  
  Study6PA_MCEMC <- read.csv(file="~/Desktop/Study6PA_MCEMC.csv")
  Study6PA_MCEMC$Rope_LB <- ROPE_lb
  Study6PA_MCEMC$Rope_UB <- ROPE_ub
  if (Study6PA_MCEMC$Power >= .80){break}
}

#Storing Power Analysis

names(Study6PA_MCEMC)[1] <- 'Study'
Study6PA_MCEMC$Study <- 6
Study6PA_MCEMC$Comparison <- "MC vs EMC"
Study6PA_MCEMC$N <- 160

# Study 7 Colorblind versus Multicultural ----------------------------------------------

##Creating Study 7 Function

Study7_CBMC_minNforHDIpower = function( genPriorMode , genPriorN ,
                                        HDImaxwid=NULL , nullVal=NULL , 
                                        ROPE=c(max(0,nullVal-.02),min(1,nullVal+.02)) ,
                                        desiredPower=0.8 , audPriorMode=0.5 , audPriorN=2 ,
                                        HDImass=0.95 , initSampSize=20 , verbose=TRUE ) {
  # Check for argument consistency:
  if ( !xor( is.null(HDImaxwid) , is.null(nullVal) ) ) {
    stop("One and only one of HDImaxwid and nullVal must be specified.")
  }
  # Load HDIofICDF function if not already present:
  if ( !exists("HDIofICDF") ) source("DBDA2E-utilities.R")
  # Convert prior mode and N to a,b parameters of beta distribution:
  genPriorA = genPriorMode * (genPriorN-2) + 1
  genPriorB = ( 1.0 - genPriorMode ) * (genPriorN-2) + 1
  audPriorA = audPriorMode * (audPriorN-2) + 1
  audPriorB = ( 1.0 - audPriorMode ) * (audPriorN-2) + 1
  # Initialize loop for incrementing sampleSize:
  sampleSize = initSampSize
  notPowerfulEnough = TRUE
  # Increment sampleSize until desired power is achieved:
  while( notPowerfulEnough ) {
    zvec = 0:sampleSize # vector of all possible z values for N flips.
    # Compute probability of each z value for data-generating prior:
    pzvec = exp( lchoose( sampleSize , zvec )
                 + lbeta( zvec + genPriorA , sampleSize-zvec + genPriorB )
                 - lbeta( genPriorA , genPriorB ) )
    # For each z value, compute posterior HDI: 
    # hdiMat will hold HDI limits for each z:
    hdiMat = matrix( 0 , nrow=length(zvec) , ncol=2 )
    for ( zIdx in 1:length(zvec) ) {
      z = zvec[zIdx]
      hdiMat[zIdx,] = HDIofICDF( qbeta , 
                                 shape1 = z + audPriorA ,
                                 shape2 = sampleSize - z + audPriorB ,
                                 credMass = HDImass )
    }
    # Compute HDI widths:
    hdiWid = hdiMat[,2] - hdiMat[,1]
    # Sum the probabilities of outcomes with satisfactory HDI widths:
    if ( !is.null( HDImaxwid ) ) {
      powerHDI = sum( pzvec[ hdiWid < HDImaxwid ] )
    }
    # Sum the probabilities of outcomes with HDI excluding ROPE:
    if ( !is.null( nullVal ) ) {
      powerHDI = sum( pzvec[ hdiMat[,1] > ROPE[2] | hdiMat[,2] < ROPE[1] ] )
    }
    if ( verbose ) {
      cat( " For sample size = ", sampleSize , ", power = " , powerHDI ,
           "\n" , sep="" ) ; flush.console()
    }
    if ( powerHDI >= desiredPower ) {  # If desired power is attained,
      notPowerfulEnough = FALSE       # set flag to stop,
    } 
    if (sampleSize == 166){
      powerHDI <- as.numeric(powerHDI)
    }
    if (sampleSize == 166){
      dftemp <- data.frame()
    }
    if (sampleSize == 166){
      dftemp <- rbind(dftemp, powerHDI)
    }
    if (sampleSize == 166){
      names(dftemp)[1] <- 'Power'
    }
    if (sampleSize == 166){
      write.csv(dftemp, file="~/Desktop/Study7PA_CBMC.csv")
    }
    if (sampleSize == 166){break}
  } # End while( notPowerfulEnough ).
  # Return the sample size that achieved the desired power:
  return( sampleSize )
} # End of function.


#Calculating Power Analysis

ROPE_lb <- -2
ROPE_ub <- 2
repeat {
  ROPE_lb <- ROPE_lb + .001
  ROPE_ub <- ROPE_ub - .001
  
  sampSize = Study7_CBMC_minNforHDIpower(genPriorMode=0, genPriorN=2,
                                         HDImaxwid=NULL, nullVal=0, ROPE=c (ROPE_lb,ROPE_ub),
                                         desiredPower=0.8,
                                         audPriorMode=0, audPriorN=1,
                                         HDImass=0.95, initSampSize=SCREENED_SAMPLE_SIZE, verbose=TRUE )
  
  Study7PA_CBMC <- read.csv(file="~/Desktop/Study7PA_CBMC.csv")
  Study7PA_CBMC$Rope_LB <- ROPE_lb
  Study7PA_CBMC$Rope_UB <- ROPE_ub
  if (Study7PA_CBMC$Power >= .80){break}
}

#Storing Power Analysis

names(Study7PA_CBMC)[1] <- 'Study'
Study7PA_CBMC$Study <- 7
Study7PA_CBMC$Comparison <- "CB vs MC"
Study7PA_CBMC$N <- 166


# Study 7 Multicultural versus Control ----------------------------------------------

##Creating Study 7 Function

Study7_ControlMC_minNforHDIpower = function( genPriorMode , genPriorN ,
                                        HDImaxwid=NULL , nullVal=NULL , 
                                        ROPE=c(max(0,nullVal-.02),min(1,nullVal+.02)) ,
                                        desiredPower=0.8 , audPriorMode=0.5 , audPriorN=2 ,
                                        HDImass=0.95 , initSampSize=20 , verbose=TRUE ) {
  # Check for argument consistency:
  if ( !xor( is.null(HDImaxwid) , is.null(nullVal) ) ) {
    stop("One and only one of HDImaxwid and nullVal must be specified.")
  }
  # Load HDIofICDF function if not already present:
  if ( !exists("HDIofICDF") ) source("DBDA2E-utilities.R")
  # Convert prior mode and N to a,b parameters of beta distribution:
  genPriorA = genPriorMode * (genPriorN-2) + 1
  genPriorB = ( 1.0 - genPriorMode ) * (genPriorN-2) + 1
  audPriorA = audPriorMode * (audPriorN-2) + 1
  audPriorB = ( 1.0 - audPriorMode ) * (audPriorN-2) + 1
  # Initialize loop for incrementing sampleSize:
  sampleSize = initSampSize
  notPowerfulEnough = TRUE
  # Increment sampleSize until desired power is achieved:
  while( notPowerfulEnough ) {
    zvec = 0:sampleSize # vector of all possible z values for N flips.
    # Compute probability of each z value for data-generating prior:
    pzvec = exp( lchoose( sampleSize , zvec )
                 + lbeta( zvec + genPriorA , sampleSize-zvec + genPriorB )
                 - lbeta( genPriorA , genPriorB ) )
    # For each z value, compute posterior HDI: 
    # hdiMat will hold HDI limits for each z:
    hdiMat = matrix( 0 , nrow=length(zvec) , ncol=2 )
    for ( zIdx in 1:length(zvec) ) {
      z = zvec[zIdx]
      hdiMat[zIdx,] = HDIofICDF( qbeta , 
                                 shape1 = z + audPriorA ,
                                 shape2 = sampleSize - z + audPriorB ,
                                 credMass = HDImass )
    }
    # Compute HDI widths:
    hdiWid = hdiMat[,2] - hdiMat[,1]
    # Sum the probabilities of outcomes with satisfactory HDI widths:
    if ( !is.null( HDImaxwid ) ) {
      powerHDI = sum( pzvec[ hdiWid < HDImaxwid ] )
    }
    # Sum the probabilities of outcomes with HDI excluding ROPE:
    if ( !is.null( nullVal ) ) {
      powerHDI = sum( pzvec[ hdiMat[,1] > ROPE[2] | hdiMat[,2] < ROPE[1] ] )
    }
    if ( verbose ) {
      cat( " For sample size = ", sampleSize , ", power = " , powerHDI ,
           "\n" , sep="" ) ; flush.console()
    }
    if ( powerHDI >= desiredPower ) {  # If desired power is attained,
      notPowerfulEnough = FALSE       # set flag to stop,
    } 
    if (sampleSize == 165){
      powerHDI <- as.numeric(powerHDI)
    }
    if (sampleSize == 165){
      dftemp <- data.frame()
    }
    if (sampleSize == 165){
      dftemp <- rbind(dftemp, powerHDI)
    }
    if (sampleSize == 165){
      names(dftemp)[1] <- 'Power'
    }
    if (sampleSize == 165){
      write.csv(dftemp, file="~/Desktop/Study7PA_ControlMC.csv")
    }
    if (sampleSize == 165){break}
  } # End while( notPowerfulEnough ).
  # Return the sample size that achieved the desired power:
  return( sampleSize )
} # End of function.


#Calculating Power Analysis

ROPE_lb <- -2
ROPE_ub <- 2
repeat {
  ROPE_lb <- ROPE_lb + .001
  ROPE_ub <- ROPE_ub - .001
  
  sampSize = Study7_ControlMC_minNforHDIpower(genPriorMode=0, genPriorN=2,
                                         HDImaxwid=NULL, nullVal=0, ROPE=c (ROPE_lb,ROPE_ub),
                                         desiredPower=0.8,
                                         audPriorMode=0, audPriorN=1,
                                         HDImass=0.95, initSampSize=SCREENED_SAMPLE_SIZE, verbose=TRUE )
  
  Study7PA_ControlMC <- read.csv(file="~/Desktop/Study7PA_ControlMC.csv")
  Study7PA_ControlMC$Rope_LB <- ROPE_lb
  Study7PA_ControlMC$Rope_UB <- ROPE_ub
  if (Study7PA_ControlMC$Power >= .80){break}
}

#Storing Power Analysis

names(Study7PA_ControlMC)[1] <- 'Study'
Study7PA_ControlMC$Study <- 7
Study7PA_ControlMC$Comparison <- "Control vs MC"
Study7PA_ControlMC$N <- 165


# Study 7 Control versus Status Threat Only ----------------------------------------------

##Creating Study 7 Function

Study7_ControlSTO_minNforHDIpower = function( genPriorMode , genPriorN ,
                                             HDImaxwid=NULL , nullVal=NULL , 
                                             ROPE=c(max(0,nullVal-.02),min(1,nullVal+.02)) ,
                                             desiredPower=0.8 , audPriorMode=0.5 , audPriorN=2 ,
                                             HDImass=0.95 , initSampSize=20 , verbose=TRUE ) {
  # Check for argument consistency:
  if ( !xor( is.null(HDImaxwid) , is.null(nullVal) ) ) {
    stop("One and only one of HDImaxwid and nullVal must be specified.")
  }
  # Load HDIofICDF function if not already present:
  if ( !exists("HDIofICDF") ) source("DBDA2E-utilities.R")
  # Convert prior mode and N to a,b parameters of beta distribution:
  genPriorA = genPriorMode * (genPriorN-2) + 1
  genPriorB = ( 1.0 - genPriorMode ) * (genPriorN-2) + 1
  audPriorA = audPriorMode * (audPriorN-2) + 1
  audPriorB = ( 1.0 - audPriorMode ) * (audPriorN-2) + 1
  # Initialize loop for incrementing sampleSize:
  sampleSize = initSampSize
  notPowerfulEnough = TRUE
  # Increment sampleSize until desired power is achieved:
  while( notPowerfulEnough ) {
    zvec = 0:sampleSize # vector of all possible z values for N flips.
    # Compute probability of each z value for data-generating prior:
    pzvec = exp( lchoose( sampleSize , zvec )
                 + lbeta( zvec + genPriorA , sampleSize-zvec + genPriorB )
                 - lbeta( genPriorA , genPriorB ) )
    # For each z value, compute posterior HDI: 
    # hdiMat will hold HDI limits for each z:
    hdiMat = matrix( 0 , nrow=length(zvec) , ncol=2 )
    for ( zIdx in 1:length(zvec) ) {
      z = zvec[zIdx]
      hdiMat[zIdx,] = HDIofICDF( qbeta , 
                                 shape1 = z + audPriorA ,
                                 shape2 = sampleSize - z + audPriorB ,
                                 credMass = HDImass )
    }
    # Compute HDI widths:
    hdiWid = hdiMat[,2] - hdiMat[,1]
    # Sum the probabilities of outcomes with satisfactory HDI widths:
    if ( !is.null( HDImaxwid ) ) {
      powerHDI = sum( pzvec[ hdiWid < HDImaxwid ] )
    }
    # Sum the probabilities of outcomes with HDI excluding ROPE:
    if ( !is.null( nullVal ) ) {
      powerHDI = sum( pzvec[ hdiMat[,1] > ROPE[2] | hdiMat[,2] < ROPE[1] ] )
    }
    if ( verbose ) {
      cat( " For sample size = ", sampleSize , ", power = " , powerHDI ,
           "\n" , sep="" ) ; flush.console()
    }
    if ( powerHDI >= desiredPower ) {  # If desired power is attained,
      notPowerfulEnough = FALSE       # set flag to stop,
    } 
    if (sampleSize == 156){
      powerHDI <- as.numeric(powerHDI)
    }
    if (sampleSize == 156){
      dftemp <- data.frame()
    }
    if (sampleSize == 156){
      dftemp <- rbind(dftemp, powerHDI)
    }
    if (sampleSize == 156){
      names(dftemp)[1] <- 'Power'
    }
    if (sampleSize == 156){
      write.csv(dftemp, file="~/Desktop/Study7PA_ControlSTO.csv")
    }
    if (sampleSize == 156){break}
  } # End while( notPowerfulEnough ).
  # Return the sample size that achieved the desired power:
  return( sampleSize )
} # End of function.


#Calculating Power Analysis

ROPE_lb <- -2
ROPE_ub <- 2
repeat {
  ROPE_lb <- ROPE_lb + .001
  ROPE_ub <- ROPE_ub - .001
  
  sampSize = Study7_ControlSTO_minNforHDIpower(genPriorMode=0, genPriorN=2,
                                              HDImaxwid=NULL, nullVal=0, ROPE=c (ROPE_lb,ROPE_ub),
                                              desiredPower=0.8,
                                              audPriorMode=0, audPriorN=1,
                                              HDImass=0.95, initSampSize=SCREENED_SAMPLE_SIZE, verbose=TRUE )
  
  Study7PA_ControlSTO <- read.csv(file="~/Desktop/Study7PA_ControlSTO.csv")
  Study7PA_ControlSTO$Rope_LB <- ROPE_lb
  Study7PA_ControlSTO$Rope_UB <- ROPE_ub
  if (Study7PA_ControlSTO$Power >= .80){break}
}

#Storing Power Analysis

names(Study7PA_ControlSTO)[1] <- 'Study'
Study7PA_ControlSTO$Study <- 7
Study7PA_ControlSTO$Comparison <- "Control vs STO"
Study7PA_ControlSTO$N <- 156


# Meta-Analysis Colorblind versus Multicultural ----------------------------------------------

##Creating Study 6 Function

Meta_CBMC_minNforHDIpower = function( genPriorMode , genPriorN ,
                                        HDImaxwid=NULL , nullVal=NULL , 
                                        ROPE=c(max(0,nullVal-.02),min(1,nullVal+.02)) ,
                                        desiredPower=0.8 , audPriorMode=0.5 , audPriorN=2 ,
                                        HDImass=0.95 , initSampSize=20 , verbose=TRUE ) {
  # Check for argument consistency:
  if ( !xor( is.null(HDImaxwid) , is.null(nullVal) ) ) {
    stop("One and only one of HDImaxwid and nullVal must be specified.")
  }
  # Load HDIofICDF function if not already present:
  if ( !exists("HDIofICDF") ) source("DBDA2E-utilities.R")
  # Convert prior mode and N to a,b parameters of beta distribution:
  genPriorA = genPriorMode * (genPriorN-2) + 1
  genPriorB = ( 1.0 - genPriorMode ) * (genPriorN-2) + 1
  audPriorA = audPriorMode * (audPriorN-2) + 1
  audPriorB = ( 1.0 - audPriorMode ) * (audPriorN-2) + 1
  # Initialize loop for incrementing sampleSize:
  sampleSize = initSampSize
  notPowerfulEnough = TRUE
  # Increment sampleSize until desired power is achieved:
  while( notPowerfulEnough ) {
    zvec = 0:sampleSize # vector of all possible z values for N flips.
    # Compute probability of each z value for data-generating prior:
    pzvec = exp( lchoose( sampleSize , zvec )
                 + lbeta( zvec + genPriorA , sampleSize-zvec + genPriorB )
                 - lbeta( genPriorA , genPriorB ) )
    # For each z value, compute posterior HDI: 
    # hdiMat will hold HDI limits for each z:
    hdiMat = matrix( 0 , nrow=length(zvec) , ncol=2 )
    for ( zIdx in 1:length(zvec) ) {
      z = zvec[zIdx]
      hdiMat[zIdx,] = HDIofICDF( qbeta , 
                                 shape1 = z + audPriorA ,
                                 shape2 = sampleSize - z + audPriorB ,
                                 credMass = HDImass )
    }
    # Compute HDI widths:
    hdiWid = hdiMat[,2] - hdiMat[,1]
    # Sum the probabilities of outcomes with satisfactory HDI widths:
    if ( !is.null( HDImaxwid ) ) {
      powerHDI = sum( pzvec[ hdiWid < HDImaxwid ] )
    }
    # Sum the probabilities of outcomes with HDI excluding ROPE:
    if ( !is.null( nullVal ) ) {
      powerHDI = sum( pzvec[ hdiMat[,1] > ROPE[2] | hdiMat[,2] < ROPE[1] ] )
    }
    if ( verbose ) {
      cat( " For sample size = ", sampleSize , ", power = " , powerHDI ,
           "\n" , sep="" ) ; flush.console()
    }
    if ( powerHDI >= desiredPower ) {  # If desired power is attained,
      notPowerfulEnough = FALSE       # set flag to stop,
    } 
    if (sampleSize == 1417){
      powerHDI <- as.numeric(powerHDI)
    }
    if (sampleSize == 1417){
      dftemp <- data.frame()
    }
    if (sampleSize == 1417){
      dftemp <- rbind(dftemp, powerHDI)
    }
    if (sampleSize == 1417){
      names(dftemp)[1] <- 'Power'
    }
    if (sampleSize == 1417){
      write.csv(dftemp, file="~/Desktop/MetaPA_CBMC.csv")
    }
    if (sampleSize == 1417){break}
  } # End while( notPowerfulEnough ).
  # Return the sample size that achieved the desired power:
  return( sampleSize )
} # End of function.


#Calculating Power Analysis

ROPE_lb <- -2
ROPE_ub <- 2
repeat {
  ROPE_lb <- ROPE_lb + .001
  ROPE_ub <- ROPE_ub - .001
  
  sampSize = Meta_CBMC_minNforHDIpower(genPriorMode=0, genPriorN=2,
                                         HDImaxwid=NULL, nullVal=0, ROPE=c (ROPE_lb,ROPE_ub),
                                         desiredPower=0.8,
                                         audPriorMode=0, audPriorN=1,
                                         HDImass=0.95, initSampSize=SCREENED_SAMPLE_SIZE, verbose=TRUE )
  
  MetaPA_CBMC <- read.csv(file="~/Desktop/MetaPA_CBMC.csv")
  MetaPA_CBMC$Rope_LB <- ROPE_lb
  MetaPA_CBMC$Rope_UB <- ROPE_ub
  if (MetaPA_CBMC$Power >= .80){break}
}

#Storing Power Analysis

names(MetaPA_CBMC)[1] <- 'Study'
MetaPA_CBMC$Study <- "Meta"
MetaPA_CBMC$Comparison <- "CB vs MC"
MetaPA_CBMC$N <- 1417

# Meta-Analysis Multicultural versus AIM ----------------------------------------------

##Creating Study 6 Function

source(file="~/Dropbox/Research/Research Tools and Materials/Statistics and Figures/Bayesian Analysis/DBDA2Eprograms/DBDA2E-utilities.R")

Meta_MCAIM_minNforHDIpower = function( genPriorMode , genPriorN ,
                                      HDImaxwid=NULL , nullVal=NULL , 
                                      ROPE=c(max(0,nullVal-.02),min(1,nullVal+.02)) ,
                                      desiredPower=0.8 , audPriorMode=0.5 , audPriorN=2 ,
                                      HDImass=0.95 , initSampSize=20 , verbose=TRUE ) {
  # Check for argument consistency:
  if ( !xor( is.null(HDImaxwid) , is.null(nullVal) ) ) {
    stop("One and only one of HDImaxwid and nullVal must be specified.")
  }
  # Load HDIofICDF function if not already present:
  if ( !exists("HDIofICDF") ) source("DBDA2E-utilities.R")
  # Convert prior mode and N to a,b parameters of beta distribution:
  genPriorA = genPriorMode * (genPriorN-2) + 1
  genPriorB = ( 1.0 - genPriorMode ) * (genPriorN-2) + 1
  audPriorA = audPriorMode * (audPriorN-2) + 1
  audPriorB = ( 1.0 - audPriorMode ) * (audPriorN-2) + 1
  # Initialize loop for incrementing sampleSize:
  sampleSize = initSampSize
  notPowerfulEnough = TRUE
  # Increment sampleSize until desired power is achieved:
  while( notPowerfulEnough ) {
    zvec = 0:sampleSize # vector of all possible z values for N flips.
    # Compute probability of each z value for data-generating prior:
    pzvec = exp( lchoose( sampleSize , zvec )
                 + lbeta( zvec + genPriorA , sampleSize-zvec + genPriorB )
                 - lbeta( genPriorA , genPriorB ) )
    # For each z value, compute posterior HDI: 
    # hdiMat will hold HDI limits for each z:
    hdiMat = matrix( 0 , nrow=length(zvec) , ncol=2 )
    for ( zIdx in 1:length(zvec) ) {
      z = zvec[zIdx]
      hdiMat[zIdx,] = HDIofICDF( qbeta , 
                                 shape1 = z + audPriorA ,
                                 shape2 = sampleSize - z + audPriorB ,
                                 credMass = HDImass )
    }
    # Compute HDI widths:
    hdiWid = hdiMat[,2] - hdiMat[,1]
    # Sum the probabilities of outcomes with satisfactory HDI widths:
    if ( !is.null( HDImaxwid ) ) {
      powerHDI = sum( pzvec[ hdiWid < HDImaxwid ] )
    }
    # Sum the probabilities of outcomes with HDI excluding ROPE:
    if ( !is.null( nullVal ) ) {
      powerHDI = sum( pzvec[ hdiMat[,1] > ROPE[2] | hdiMat[,2] < ROPE[1] ] )
    }
    if ( verbose ) {
      cat( " For sample size = ", sampleSize , ", power = " , powerHDI ,
           "\n" , sep="" ) ; flush.console()
    }
    if ( powerHDI >= desiredPower ) {  # If desired power is attained,
      notPowerfulEnough = FALSE       # set flag to stop,
    } 
    if (sampleSize == 408){
      powerHDI <- as.numeric(powerHDI)
    }
    if (sampleSize == 408){
      dftemp <- data.frame()
    }
    if (sampleSize == 408){
      dftemp <- rbind(dftemp, powerHDI)
    }
    if (sampleSize == 408){
      names(dftemp)[1] <- 'Power'
    }
    if (sampleSize == 408){
      write.csv(dftemp, file="~/Desktop/MetaPA_MCAIM.csv")
    }
    if (sampleSize == 408){break}
  } # End while( notPowerfulEnough ).
  # Return the sample size that achieved the desired power:
  return( sampleSize )
} # End of function.


#Calculating Power Analysis

ROPE_lb <- -2
ROPE_ub <- 2
repeat {
  ROPE_lb <- ROPE_lb + .001
  ROPE_ub <- ROPE_ub - .001
  
  sampSize = Meta_MCAIM_minNforHDIpower(genPriorMode=0, genPriorN=2,
                                       HDImaxwid=NULL, nullVal=0, ROPE=c (ROPE_lb,ROPE_ub),
                                       desiredPower=0.8,
                                       audPriorMode=0, audPriorN=1,
                                       HDImass=0.95, initSampSize=SCREENED_SAMPLE_SIZE, verbose=TRUE )
  
  MetaPA_MCAIM <- read.csv(file="~/Desktop/MetaPA_MCAIM.csv")
  MetaPA_MCAIM$Rope_LB <- ROPE_lb
  MetaPA_MCAIM$Rope_UB <- ROPE_ub
  if (MetaPA_MCAIM$Power >= .80){break}
}

#Storing Power Analysis

names(MetaPA_MCAIM)[1] <- 'Study'
MetaPA_MCAIM$Study <- "Meta"
MetaPA_MCAIM$Comparison <- "MC vs AIM"
MetaPA_MCAIM$N <- 408



#Combining Power Analyses

PA <- rbind(Study2_PA,Study3_PA,Study4_PA,Study5PA_CBMC,Study5PA_MCAIM,Study6PA_CBMC,Study6PA_MCAIM,Study6PA_MCEMC,
            Study7PA_CBMC,Study7PA_ControlMC,Study7PA_ControlSTO,MetaPA_CBMC,MetaPA_MCAIM)

#Saving Output


