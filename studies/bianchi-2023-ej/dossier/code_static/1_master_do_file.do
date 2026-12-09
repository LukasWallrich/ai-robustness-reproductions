***************
*MASTER DO-FILE
***************

*This is the master do file for the replication of the analysis of Bianchi, Giorcelli, Martino (2023)
*"The Effects of Fiscal Decentralisation onPublicly Provided Services and Labour Markets"
*published by the Economic Journal

*Please, read the Readme.pdf in the replication package for more information about the data and the analysis


*IMPORTANT!
*Change path of these globals
global directory_data "~/Dropbox/Fiscal_Decentralization/submissions/EJ/Third round/MS20210123/3 Replication package/data"
global directory_do "~/Dropbox/Fiscal_Decentralization/submissions/EJ/Third round/MS20210123/3 Replication package/do_files"
global directory_results "~/Dropbox/Fiscal_Decentralization/submissions/EJ/Third round/MS20210123/3 Replication package/results"



*Run these do files to replicate tables and figures in the paper

*Main text
*Figures
do "${directory_do}/figure_1.do"
do "${directory_do}/figure_2.do"
do "${directory_do}/figure_3.do"
*figure 4: social security data. see below and "read me"
*figure 5: social security data. see below and "read me"

*Tables
do "${directory_do}/table_1.do" // Panel D uses social security data. see below and "read me"
do "${directory_do}/table_2.do"
do "${directory_do}/table_3.do"
do "${directory_do}/table_4.do"
do "${directory_do}/table_5.do"


*Appendix Tables
do "${directory_do}/table_a1.do"
do "${directory_do}/table_a2.do"
do "${directory_do}/table_a3.do"
do "${directory_do}/table_a4.do"
do "${directory_do}/table_a5.do"
*table a6: social security data. see below and "read me"
do "${directory_do}/table_a7.do"
do "${directory_do}/table_a8.do"
do "${directory_do}/table_a9.do"
do "${directory_do}/table_a10.do"
do "${directory_do}/table_a11.do"
*table a12: social security data. see below and "read me"
*table a13: social security data. see below and "read me"
*table a14: social security data. see below and "read me"


*Appendix Figures
do "${directory_do}/figure_a1.do"
do "${directory_do}/figure_a2.do"
do "${directory_do}/figure_a3.do"
do "${directory_do}/figure_a4.do"
do "${directory_do}/figure_a5.do"
do "${directory_do}/figure_a6.do"
do "${directory_do}/figure_a7.do"
do "${directory_do}/figure_a8.do"
do "${directory_do}/figure_a9.do"
do "${directory_do}/figure_a10.do"
do "${directory_do}/figure_a11.do"
*figure a12: social security data. see below and "read me"
do "${directory_do}/figure_a13.do"
do "${directory_do}/figure_a14.do"
do "${directory_do}/figure_a15.do"
do "${directory_do}/figure_a16.do"
do "${directory_do}/figure_a17.do"


*The figures and tables created with social security data are in the results folder
*The do-files are referenced below
*The data are available for replication purposes at the central headquarters of the Italian Social Security Institute (INPS) in Rome (Via Ciro il Grande, 21, 00144 Roma RM, Italy). 
*For more information on the process to access the data, send an email to the administrators of the VisitINPS program at dcstudiericerche@inps.it. 
*The administrators will provide the bureaucratic steps required to visit the INPS headquarters and replicate our results. 
*The process should take a few weeks depending on the availability of workstations.
*do "${directory_do}/figure_4.do"
*do "${directory_do}/figure_5.do"
*do "${directory_do}/table_1d.do"
*do "${directory_do}/table_a6.do"
*do "${directory_do}/table_a12.do"
*do "${directory_do}/table_a13.do"
*do "${directory_do}/table_a14.do"
*do "${directory_do}/figure_a12.do"
