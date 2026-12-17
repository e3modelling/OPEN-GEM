*######################################################################################################################*
*                                           SCENARIO REPORTING                                                         *
*######################################################################################################################*
* Main Reporting Parameters
Set
eu27(cott)
;

eu27(cott)  = cott(cott);
eu27("ROW") = no;

Alias (euc27,eu27);

Parameters
REPORT_MACRO(*,*,stime)        Macro Results
REPORT_SECTOR(*,pr,*,stime)    Sectoral Results    
;

*Macroeconomic Aggregates - GDP in b$ 2017
REPORT_MACRO("GDP",cott,an) = sum(br, P_HC.L(br,cott,byear) * A_HC.l(br,cott,an)
                                    + P_GC.l(br,cott,byear) * A_GC.L(br,cott,an)
                                    + P_INVP.l(br,cott,byear)*A_INVP.L(br,cott,an)
                                    + P_PWE.L(br,cott,byear)*A_YVTWR.L(br,cott,an)
                                    + P_PWE.l(br,cott,byear)*SUM(cutt, A_EXPO.l(br,cott,cutt,an)))
                            - sum((br,cutt), (P_PWE.l(br,cutt,byear)+cif_vtwr(br,cott,cutt,an)*P_TR.L(byear))
                                                                      *A_IMPO.L(br,cott,cutt,an));

REPORT_MACRO("GDP","EU27",an) = sum(eu27, REPORT_MACRO("GDP",eu27,an));


*Macro Results - Government Consumption - b$ 2017
REPORT_MACRO("GCVTOT",cott,an)   = sum(br, P_GC.L(br,cott,byear)*A_GC.L(br,cott,an));
REPORT_MACRO("GCVTOT","EU27",an) = sum(eu27, REPORT_MACRO("GCVTOT",eu27,an));

*Macro Results - Investment             - b$ 2017
REPORT_MACRO("INVVCO",cott,an)   = sum(br, P_INVP.L(br,cott,byear)*A_INVP.L(br,cott,an));
REPORT_MACRO("INVVCO","EU27",an) = sum(eu27, REPORT_MACRO("INVVCO",eu27,an));

*Macro Results - Household Consumption  - b$ 2017
REPORT_MACRO("RHCDTOTV",cott,an)   = sum(br, P_HC.L(br,cott,byear)*A_HC.l(br,cott,an));
REPORT_MACRO("RHCDTOTV","EU27",an) = sum(eu27, REPORT_MACRO("RHCDTOTV",eu27,an));

*Macro Results - Population -  in million of persons
REPORT_MACRO("POP",cott,an)      = TotPopulation (cott,an);
REPORT_MACRO("POP","EU27",an)    = sum(eu27, REPORT_MACRO("POP",eu27,an));

*Sectoral Results - Production - b$ 2017
REPORT_SECTOR("PROD",pr,cott,an)   = P_PD.l(pr,cott,byear) * A_XD.l(pr,cott,an);
REPORT_SECTOR("PROD",pr,"EU27",an) = sum(eu27, REPORT_SECTOR("PROD",pr,eu27,an));

*Sectoral Results - Exports - b$ 2017
REPORT_SECTOR("EXPORTS",pr,cott,an)    = P_PWE.l(pr,cott,byear)*SUM(cutt, A_EXPO.l(pr,cott,cutt,an));
REPORT_SECTOR("EXPORTS",pr,"EU27",an)  = sum(eu27, P_PWE.l(pr,eu27,byear)*SUM(cutt$(not euc27(cutt)), A_EXPO.l(pr,eu27,cutt,an)));

*Sectoral Results - Imports - b$ 2017 (incl. transport margins and duties)
REPORT_SECTOR("IMPORTS",pr,cott,an)    = sum(cutt, (P_PWE.l(pr,cutt,byear)+cif_vtwr(pr,cott,cutt,an)*P_TR.L(byear))
                                                                          *A_IMPO.L(pr,cott,cutt,an));
REPORT_SECTOR("IMPORTS",pr,"EU27",an)  = sum(eu27, sum(cutt$(not euc27(cutt)), (P_PWE.l(pr,cutt,byear)+cif_vtwr(pr,eu27,cutt,an)*P_TR.L(byear))
                                                                                                *A_IMPO.L(pr,eu27,cutt,an)));

*Sectoral Results - Exports - b$ current prices
REPORT_SECTOR("EXPORTS_V",pr,cott,an)    = P_PWE.l(pr,cott,an)*SUM(cutt, A_EXPO.l(pr,cott,cutt,an));
REPORT_SECTOR("EXPORTS_V",pr,"EU27",an)  = sum(eu27, P_PWE.l(pr,eu27,an)*SUM(cutt$(not euc27(cutt)), A_EXPO.l(pr,eu27,cutt,an)));


*Sectoral Results - Imports - b$ current prices (incl. transport margins and duties)
REPORT_SECTOR("IMPORTS_V",pr,cott,an)    = sum(cutt, (P_PWE.l(pr,cutt,an)+cif_vtwr(pr,cott,cutt,an)*P_TR.L(an))
                                                                          *A_IMPO.L(pr,cott,cutt,an));
REPORT_SECTOR("IMPORTS_V",pr,"EU27",an)  = sum(eu27, sum(cutt$(not euc27(cutt)), (P_PWE.l(pr,cutt,an)+cif_vtwr(pr,eu27,cutt,an)*P_TR.L(an))
                                                                                                *A_IMPO.L(pr,eu27,cutt,an)));

*Sectoral Results - Demand  - b$ 2017
REPORT_SECTOR("DEMAND",pr,cott,an)     = P_Y.l(pr,cott,byear)*A_Y.l(pr,cott,an);
REPORT_SECTOR("DEMAND",pr,"EU27",an)   = sum(eu27, REPORT_SECTOR("DEMAND",pr,eu27,an));

*Sectoral Results - Household Consumption  - b$ 2017
REPORT_SECTOR("RHCDTOTV",pr,cott,an)   = P_HC.L(pr,cott,byear)*A_HC.l(pr,cott,an);
REPORT_SECTOR("RHCDTOTV",pr,"EU27",an) = sum(eu27, REPORT_SECTOR("RHCDTOTV",pr,eu27,an));

*Sectoral Results - Government Consumption - b$ 2017
REPORT_SECTOR("GCVTOT",pr,cott,an)     = P_GC.L(pr,cott,byear)*A_GC.L(pr,cott,an);
REPORT_SECTOR("GCVTOT",pr,"EU27",an)   = sum(eu27, REPORT_SECTOR("GCVTOT",pr,eu27,an));

*Sectoral Results - Investment             - b$ 2017
REPORT_SECTOR("INVVCO",pr,cott,an)     = P_INVP.L(pr,cott,byear)*A_INVP.L(pr,cott,an);
REPORT_SECTOR("INVVCO",pr,"EU27",an)   = sum(eu27, REPORT_SECTOR("INVVCO",pr,eu27,an));

* Uploading main reporting parameters
execute_unload    '%path%\OPEN_GEM_REPORT.gdx', REPORT_MACRO, REPORT_SECTOR;

* Extracting Results of the OPEN_GEM_REPORT excel File
* For each scenario there are two sheets: MACRO_%scen_name% and SECTOR_%scen_name%
execute "GDXXRW  i=%path%\OPEN_GEM_REPORT.gdx   o=%path%\OPEN_GEM_REPORT.xlsx    par=REPORT_MACRO     Rng=MACRO_%scen_name%!b2    RDIM=2  CDIM=1  DIM=3";
execute "GDXXRW  i=%path%\OPEN_GEM_REPORT.gdx   o=%path%\OPEN_GEM_REPORT.xlsx    par=REPORT_SECTOR    Rng=SECTOR_%scen_name%!b2   RDIM=3  CDIM=1  DIM=4";


*######################################################################################################################*
*                                           Linking with Models                                                        *
*######################################################################################################################*
Sets
remind_good
remind_ind
remind_r
remind_sec
remind_unit
;

* Load the sets
$GDXIN %path%External_Links\Remind\remind_mfa_steel_EUR_ROW_2025_2050.gdx
$LOAD remind_good = good
$LOAD remind_ind  = ind
$LOAD remind_r = r
$LOAD remind_sec = sec
$LOAD remind_unit = unit
$GDXIN

Parameters
IS_REMIND(remind_r,remind_ind,remind_sec,remind_unit,stime)
IS_DEM_REMIND(remind_r,remind_sec,remind_good,remind_unit,stime)
;

* Uploading main reporting parameters
execute_load    '%path%\External_Links\Remind\remind_mfa_steel_EUR_ROW_2025_2050.gdx',
IS_REMIND = steel
IS_DEM_REMIND = steel_end_use
;


Set
pri_is(pr) /IND17/
sec_is(pr) /IND18/
pr_is(pr)  /IND17*IND18/
cott_REM(remind_r) /ROW,EUR/
;


Parameters
Product_Markets(*,pr,*,stime)
IS_Common_Report(*,*,*,*,stime)
tgm_REMIND(pr,br,cott,stime)  Parameters for material intensity
theta_dmpr_REMIND(pr,br,cott,stime)  Parameters for material intensity
;

Product_Markets("Exports",pr,cott,an)                   = sum(cutt, P_PWE.l(pr,cott,byear) * A_EXPO.l(pr,cott,cutt,an));
Product_Markets("Exports_EU",pr,cott,an)$(euc27(cott))  = sum(cutt$(euc27(cutt)), P_PWE.l(pr,cott,byear) * A_EXPO.l(pr,cott,cutt,an));

Product_Markets("Imports",pr,cott,an)                   = sum(cutt, P_IMPO.l(pr,cott,cutt,byear) * A_EXPO.l(pr,cutt,cott,an));
Product_Markets("Imports_PWE",pr,cott,an)               = sum(cutt, P_PWE.l(pr,cutt,byear)  * A_EXPO.l(pr,cutt,cott,an));
Product_Markets("Imports_CIF",pr,cott,an)               = sum(cutt, cif_vtwr(pr,cott,cutt,byear) * A_EXPO.l(pr,cutt,cott,an));
Product_Markets("Imports_DUT",pr,cott,an)               = sum(cutt, txduto(pr,cott,cutt,byear)   * A_EXPO.l(pr,cutt,cott,an));

Product_Markets("Imports_EU",pr,cott,an)$(euc27(cott))  = sum(cutt$(euc27(cutt)), P_IMPO.l(pr,cott,cutt,byear) * A_EXPO.l(pr,cutt,cott,an));

Product_Markets("Production",pr,cott,an)                = P_XD.l(pr,cott,byear) * A_XD.l(pr,cott,an);

Product_Markets("Demand",pr,cott,an)                    = P_Y.l(pr,cott,byear)  * A_Y.l(pr,cott,an);




* REMIND - MFA
IS_Common_Report("REMIND","Production","IND17",cott_REM,an) = IS_REMIND(cott_REM,"Production","IND17","Mt",an);
IS_Common_Report("REMIND","Production","IND18",cott_REM,an) = IS_REMIND(cott_REM,"Production","IND18","Mt",an);
IS_Common_Report("REMIND","Production","Total",cott_REM,an) = IS_Common_Report("REMIND","Production","IND17",cott_REM,an)
                                                            + IS_Common_Report("REMIND","Production","IND18",cott_REM,an);

IS_Common_Report("REMIND","Imports","Share",cott_REM,an)$(IS_Common_Report("REMIND","Production","Total",cott_REM,an))
                                                      = IS_REMIND(cott_REM,"IMPORTS","IND17_18","Mt",an)
                                                      /(IS_REMIND(cott_REM,"IMPORTS","IND17_18","Mt",an)
                                                       +IS_Common_Report("REMIND","Production","Total",cott_REM,an));
IS_Common_Report("REMIND","Imports","IND17",cott_REM,an) = IS_Common_Report("REMIND","Imports","Share",cott_REM,an)
                                                      /(1 - IS_Common_Report("REMIND","Imports","Share",cott_REM,an))
                                                      * IS_Common_Report("REMIND","Production","IND17",cott_REM,an);  
IS_Common_Report("REMIND","Imports","IND18",cott_REM,an) = IS_Common_Report("REMIND","Imports","Share",cott_REM,an)
                                                      /(1 - IS_Common_Report("REMIND","Imports","Share",cott_REM,an))
                                                      * IS_Common_Report("REMIND","Production","IND18",cott_REM,an);
IS_Common_Report("REMIND","Imports","Total",cott_REM,an) = IS_Common_Report("REMIND","Imports","IND17",cott_REM,an)
                                                      + IS_Common_Report("REMIND","Imports","IND18",cott_REM,an);
IS_Common_Report("REMIND","TS","Total",cott_REM,an)      = IS_Common_Report("REMIND","Production","Total",cott_REM,an)
                                                      + IS_Common_Report("REMIND","Imports","Total",cott_REM,an);
IS_Common_Report("REMIND","TS","IND17",cott_REM,an)      = IS_Common_Report("REMIND","Production","IND17",cott_REM,an)
                                                      + IS_Common_Report("REMIND","Imports","IND17",cott_REM,an);
IS_Common_Report("REMIND","TS","IND18",cott_REM,an)      = IS_Common_Report("REMIND","Production","IND18",cott_REM,an)
                                                      + IS_Common_Report("REMIND","Imports","IND18",cott_REM,an);
IS_Common_Report("REMIND","TD","Total",cott_REM,an)      = IS_Common_Report("REMIND","TS","Total",cott_REM,an);
IS_Common_Report("REMIND","TD","IND17",cott_REM,an)      = IS_Common_Report("REMIND","TS","IND17",cott_REM,an);
IS_Common_Report("REMIND","TD","IND18",cott_REM,an)      = IS_Common_Report("REMIND","TS","IND18",cott_REM,an);

IS_Common_Report("REMIND","Own","Share",cott_REM,an)    $(IS_Common_Report("REMIND","Production","Total",cott_REM,an))
                                                      = ( IS_REMIND(cott_REM,"Forming losses","IND17_18","Mt",an)
                                                        + IS_REMIND(cott_REM,"Forming scrap","IND17_18","Mt",an))
                                                        / IS_Common_Report("REMIND","Production","Total",cott_REM,an);

IS_Common_Report("REMIND","Own","IND17",cott_REM,an)     = IS_Common_Report("REMIND","Own","Share",cott_REM,an)
                                                         * IS_Common_Report("REMIND","Production","IND17",cott_REM,an);
IS_Common_Report("REMIND","Own","IND18",cott_REM,an)     = IS_Common_Report("REMIND","Own","Share",cott_REM,an)
                                                         * IS_Common_Report("REMIND","Production","IND18",cott_REM,an);
IS_Common_Report("REMIND","Own","Total",cott_REM,an)     = IS_Common_Report("REMIND","Own","IND17",cott_REM,an)
                                                      + IS_Common_Report("REMIND","Own","IND18",cott_REM,an);


IS_Common_Report("REMIND","Exports","Share",cott_REM,an) $ (IS_Common_Report("REMIND","TD","Total",cott_REM,an))
                                                      = (IS_REMIND(cott_REM,"EXPORTS","IND17_18","Mt",an))
                                                        /IS_Common_Report("REMIND","TD","Total",cott_REM,an);

IS_Common_Report("REMIND","Exports","IND17",cott_REM,an) = IS_Common_Report("REMIND","Exports","Share",cott_REM,an)
                                                      * IS_Common_Report("REMIND","TD","IND17",cott_REM,an);
IS_Common_Report("REMIND","Exports","IND18",cott_REM,an) = IS_Common_Report("REMIND","Exports","Share",cott_REM,an)
                                                      * IS_Common_Report("REMIND","TD","IND18",cott_REM,an);
IS_Common_Report("REMIND","Exports","Total",cott_REM,an) = IS_Common_Report("REMIND","Exports","IND17",cott_REM,an)
                                                      + IS_Common_Report("REMIND","Exports","IND18",cott_REM,an);


IS_Common_Report("REMIND","Domestic","IND17",cott_REM,an) = IS_Common_Report("REMIND","TD","IND17",cott_REM,an)
                                                       - IS_Common_Report("REMIND","Exports","IND17",cott_REM,an)
                                                       - IS_Common_Report("REMIND","Own","IND17",cott_REM,an);
                                                       
IS_Common_Report("REMIND","Domestic","IND18",cott_REM,an) = IS_Common_Report("REMIND","TD","IND18",cott_REM,an)
                                                       - IS_Common_Report("REMIND","Exports","IND18",cott_REM,an)
                                                       - IS_Common_Report("REMIND","Own","IND18",cott_REM,an);
                                                       
IS_Common_Report("REMIND","Domestic","Total",cott_REM,an) = IS_Common_Report("REMIND","Domestic","IND17",cott_REM,an)
                                                       + IS_Common_Report("REMIND","Domestic","IND18",cott_REM,an);


IS_Common_Report("REMIND","IND35","Share",cott_REM,an) $(IS_Common_Report("REMIND","Domestic","Total",cott_REM,an))
                                                    = IS_DEM_REMIND(cott_REM,"IND17_18","Construction","Mt",an)
                                                    / IS_Common_Report("REMIND","Domestic","Total",cott_REM,an);
IS_Common_Report("REMIND","IND33","Share",cott_REM,an) $(IS_Common_Report("REMIND","Domestic","Total",cott_REM,an))
                                                    = ( IS_DEM_REMIND(cott_REM,"IND17_18","Machinery","Mt",an)
                                                      + IS_DEM_REMIND(cott_REM,"IND17_18","Transport","Mt",an))
                                                      / IS_Common_Report("REMIND","Domestic","Total",cott_REM,an);
IS_Common_Report("REMIND","IND31","Share",cott_REM,an) $(IS_Common_Report("REMIND","Domestic","Total",cott_REM,an))
                                                    =(IS_DEM_REMIND(cott_REM,"IND17_18","Products","Mt",an)
                                                     +IS_DEM_REMIND(cott_REM,"IND17_18","Fabrication losses","Mt",an)
                                                     +IS_DEM_REMIND(cott_REM,"IND17_18","Fabrication scrap","Mt",an))
                                                    / IS_Common_Report("REMIND","Domestic","Total",cott_REM,an);

IS_Common_Report("REMIND","IND35","IND17",cott_REM,an) = IS_Common_Report("REMIND","IND35","Share",cott_REM,an) 
                                                    * IS_Common_Report("REMIND","Domestic","IND17",cott_REM,an);
IS_Common_Report("REMIND","IND33","IND17",cott_REM,an) = IS_Common_Report("REMIND","IND33","Share",cott_REM,an) 
                                                    * IS_Common_Report("REMIND","Domestic","IND17",cott_REM,an);
IS_Common_Report("REMIND","IND31","IND17",cott_REM,an) = IS_Common_Report("REMIND","IND31","Share",cott_REM,an) 
                                                    * IS_Common_Report("REMIND","Domestic","IND17",cott_REM,an);

IS_Common_Report("REMIND","IND35","IND18",cott_REM,an) = IS_Common_Report("REMIND","IND35","Share",cott_REM,an) 
                                                    * IS_Common_Report("REMIND","Domestic","IND18",cott_REM,an);
IS_Common_Report("REMIND","IND33","IND18",cott_REM,an) = IS_Common_Report("REMIND","IND33","Share",cott_REM,an) 
                                                    * IS_Common_Report("REMIND","Domestic","IND18",cott_REM,an);
IS_Common_Report("REMIND","IND31","IND18",cott_REM,an) = IS_Common_Report("REMIND","IND31","Share",cott_REM,an) 
                                                    * IS_Common_Report("REMIND","Domestic","IND18",cott_REM,an);


IS_Common_Report("REMIND","IND35","Total",cott_REM,an) = IS_Common_Report("REMIND","IND35","IND17",cott_REM,an) 
                                                       + IS_Common_Report("REMIND","IND35","IND18",cott_REM,an) ;
IS_Common_Report("REMIND","IND33","Total",cott_REM,an) = IS_Common_Report("REMIND","IND33","IND17",cott_REM,an) 
                                                       + IS_Common_Report("REMIND","IND33","IND18",cott_REM,an) ;
IS_Common_Report("REMIND","IND31","Total",cott_REM,an) = IS_Common_Report("REMIND","IND31","IND17",cott_REM,an) 
                                                       + IS_Common_Report("REMIND","IND31","IND18",cott_REM,an) ;

IS_Common_Report("REMIND","IND35","Total",cott_REM,an) = IS_Common_Report("REMIND","IND35","Total",cott_REM,an)
                                                       / IS_Common_Report("REMIND","IND35","Total",cott_REM,"2025");
IS_Common_Report("REMIND","IND33","Total",cott_REM,an) = IS_Common_Report("REMIND","IND33","Total",cott_REM,an)
                                                       / IS_Common_Report("REMIND","IND33","Total",cott_REM,"2025");
IS_Common_Report("REMIND","IND31","Total",cott_REM,an) = IS_Common_Report("REMIND","IND31","Total",cott_REM,an)
                                                       / IS_Common_Report("REMIND","IND31","Total",cott_REM,"2025");

* OPEN-GEM
* Production
IS_Common_Report("OPEN-GEM","Production","IND17","ROW",an) = P_XD.l("IND17","ROW",byear) * A_XD.l("IND17","ROW",an);
IS_Common_Report("OPEN-GEM","Production","IND18","ROW",an) = P_XD.l("IND18","ROW",byear) * A_XD.l("IND18","ROW",an);

IS_Common_Report("OPEN-GEM","Production","IND17","EUR",an) = sum(euc27, P_XD.l("IND17",euc27,byear) * A_XD.l("IND17",euc27,an));
IS_Common_Report("OPEN-GEM","Production","IND18","EUR",an) = sum(euc27, P_XD.l("IND18",euc27,byear) * A_XD.l("IND18",euc27,an));

IS_Common_Report("OPEN-GEM","Production","Total",cott_REM,an) = IS_Common_Report("OPEN-GEM","Production","IND17",cott_REM,an)
                                                              + IS_Common_Report("OPEN-GEM","Production","IND18",cott_REM,an);

* Imports
IS_Common_Report("OPEN-GEM","Imports","IND17","ROW",an) = sum(cutt, P_IMPO.l("IND17","ROW",cutt,byear) * A_EXPO.l("IND17",cutt,"ROW",an));
IS_Common_Report("OPEN-GEM","Imports","IND18","ROW",an) = sum(cutt, P_IMPO.l("IND18","ROW",cutt,byear) * A_EXPO.l("IND18",cutt,"ROW",an));

IS_Common_Report("OPEN-GEM","Imports","IND17","EUR",an) = sum(cutt, P_IMPO.l("IND17",cutt,"ROW",byear) * A_EXPO.l("IND17","ROW",cutt,an));
IS_Common_Report("OPEN-GEM","Imports","IND18","EUR",an) = sum(cutt, P_IMPO.l("IND18",cutt,"ROW",byear) * A_EXPO.l("IND18","ROW",cutt,an));

IS_Common_Report("OPEN-GEM","Imports","Total",cott_REM,an) = IS_Common_Report("OPEN-GEM","Imports","IND17",cott_REM,an)
                                                           + IS_Common_Report("OPEN-GEM","Imports","IND18",cott_REM,an);

IS_Common_Report("OPEN-GEM","Imports","Share",cott_REM,an)$(IS_Common_Report("OPEN-GEM","Production","Total",cott_REM,an))
                                                          = IS_Common_Report("OPEN-GEM","Imports","Total",cott_REM,an)
                                                          /(IS_Common_Report("OPEN-GEM","Imports","Total",cott_REM,an)
                                                           +IS_Common_Report("OPEN-GEM","Production","Total",cott_REM,an));

* Total Supply
IS_Common_Report("OPEN-GEM","TS","Total",cott_REM,an)   = IS_Common_Report("OPEN-GEM","Production","Total",cott_REM,an)
                                                        + IS_Common_Report("OPEN-GEM","Imports","Total",cott_REM,an);
IS_Common_Report("OPEN-GEM","TS","IND17",cott_REM,an)   = IS_Common_Report("OPEN-GEM","Production","IND17",cott_REM,an)
                                                        + IS_Common_Report("OPEN-GEM","Imports","IND17",cott_REM,an);
IS_Common_Report("OPEN-GEM","TS","IND18",cott_REM,an)   = IS_Common_Report("OPEN-GEM","Production","IND18",cott_REM,an)
                                                        + IS_Common_Report("OPEN-GEM","Imports","IND18",cott_REM,an);

* Total Demand
IS_Common_Report("OPEN-GEM","TD","Total",cott_REM,an)   = IS_Common_Report("OPEN-GEM","TS","Total",cott_REM,an);
IS_Common_Report("OPEN-GEM","TD","IND17",cott_REM,an)   = IS_Common_Report("OPEN-GEM","TS","IND17",cott_REM,an);
IS_Common_Report("OPEN-GEM","TD","IND18",cott_REM,an)   = IS_Common_Report("OPEN-GEM","TS","IND18",cott_REM,an);



* Own Use
IS_Common_Report("OPEN-GEM","Own","IND17","ROW",an)        = P_IO.l("IND17","ROW",byear) * A_IO.l("IND17","IND17","ROW",an);
IS_Common_Report("OPEN-GEM","Own","IND18","ROW",an)        = P_IO.l("IND18","ROW",byear) * A_IO.l("IND18","IND18","ROW",an);

IS_Common_Report("OPEN-GEM","Own","IND17","EUR",an)        = sum(euc27, P_IO.l("IND17",euc27,byear) * A_IO.l("IND17","IND17",euc27,an));
IS_Common_Report("OPEN-GEM","Own","IND18","EUR",an)        = sum(euc27, P_IO.l("IND18",euc27,byear) * A_IO.l("IND18","IND18",euc27,an));

IS_Common_Report("OPEN-GEM","Own","Total",cott_REM,an)     = IS_Common_Report("OPEN-GEM","Own","IND17",cott_REM,an)
                                                           + IS_Common_Report("OPEN-GEM","Own","IND18",cott_REM,an);
IS_Common_Report("OPEN-GEM","Own","Share",cott_REM,an)     $(IS_Common_Report("OPEN-GEM","Production","Total",cott_REM,an))
                                                           = IS_Common_Report("OPEN-GEM","Own","Total",cott_REM,an)
                                                           / IS_Common_Report("OPEN-GEM","Production","Total",cott_REM,an);

IS_Common_Report("OPEN-GEM","Exports","IND17","ROW",an) = sum(cutt, P_PWE.l("IND17","ROW",byear) * A_EXPO.l("IND17","ROW",cutt,an));
IS_Common_Report("OPEN-GEM","Exports","IND18","ROW",an) = sum(cutt, P_PWE.l("IND18","ROW",byear) * A_EXPO.l("IND18","ROW",cutt,an));

IS_Common_Report("OPEN-GEM","Exports","IND17","EUR",an) = sum(euc27, P_PWE.l("IND17",euc27,byear) * A_EXPO.l("IND17",euc27,"ROW",an));
IS_Common_Report("OPEN-GEM","Exports","IND18","EUR",an) = sum(euc27, P_PWE.l("IND18",euc27,byear) * A_EXPO.l("IND18",euc27,"ROW",an));

IS_Common_Report("OPEN-GEM","Exports","Total",cott_REM,an) = IS_Common_Report("OPEN-GEM","Exports","IND17",cott_REM,an)
                                                           + IS_Common_Report("OPEN-GEM","Exports","IND18",cott_REM,an);

IS_Common_Report("OPEN-GEM","Domestic","IND17",cott_REM,an)= IS_Common_Report("OPEN-GEM","TD","IND17",cott_REM,an)
                                                           - IS_Common_Report("OPEN-GEM","Exports","IND17",cott_REM,an)
                                                           - IS_Common_Report("OPEN-GEM","Own","IND17",cott_REM,an);
IS_Common_Report("OPEN-GEM","Domestic","IND18",cott_REM,an)= IS_Common_Report("OPEN-GEM","TD","IND18",cott_REM,an)
                                                           - IS_Common_Report("OPEN-GEM","Exports","IND18",cott_REM,an)
                                                           - IS_Common_Report("OPEN-GEM","Own","IND18",cott_REM,an);

IS_Common_Report("OPEN-GEM","Domestic","Total",cott_REM,an)= IS_Common_Report("OPEN-GEM","Domestic","IND17",cott_REM,an)
                                                           + IS_Common_Report("OPEN-GEM","Domestic","IND18",cott_REM,an);
                                                             
IS_Common_Report("OPEN-GEM","Exports","Share",cott_REM,an) $ (IS_Common_Report("OPEN-GEM","TD","Total",cott_REM,an))
                                                           =  IS_Common_Report("OPEN-GEM","Exports","Total",cott_REM,an)
                                                             /IS_Common_Report("OPEN-GEM","TD","Total",cott_REM,an);

*Demand - Construction, Equipment, Metal Products
IS_Common_Report("OPEN-GEM","IND35","IND17","ROW",an) = P_IO.l("IND17","ROW",byear) * A_IO.l("IND17","IND35","ROW",an);
IS_Common_Report("OPEN-GEM","IND33","IND17","ROW",an) = P_IO.l("IND17","ROW",byear) * A_IO.l("IND17","IND33","ROW",an);
IS_Common_Report("OPEN-GEM","IND31","IND17","ROW",an) = P_IO.l("IND17","ROW",byear) * A_IO.l("IND17","IND31","ROW",an);

IS_Common_Report("OPEN-GEM","IND35","IND18","ROW",an) = P_IO.l("IND18","ROW",byear) * A_IO.l("IND18","IND35","ROW",an);
IS_Common_Report("OPEN-GEM","IND33","IND18","ROW",an) = P_IO.l("IND18","ROW",byear) * A_IO.l("IND18","IND33","ROW",an);
IS_Common_Report("OPEN-GEM","IND31","IND18","ROW",an) = P_IO.l("IND18","ROW",byear) * A_IO.l("IND18","IND31","ROW",an);

IS_Common_Report("OPEN-GEM","IND35","IND17","EUR",an) = sum(euc27, P_IO.l("IND17",euc27,byear) * A_IO.l("IND17","IND35",euc27,an));
IS_Common_Report("OPEN-GEM","IND33","IND17","EUR",an) = sum(euc27, P_IO.l("IND17",euc27,byear) * A_IO.l("IND17","IND33",euc27,an));
IS_Common_Report("OPEN-GEM","IND31","IND17","EUR",an) = sum(euc27, P_IO.l("IND17",euc27,byear) * A_IO.l("IND17","IND31",euc27,an));

IS_Common_Report("OPEN-GEM","IND35","IND18","EUR",an) = sum(euc27, P_IO.l("IND18",euc27,byear) * A_IO.l("IND18","IND35",euc27,an));
IS_Common_Report("OPEN-GEM","IND33","IND18","EUR",an) = sum(euc27, P_IO.l("IND18",euc27,byear) * A_IO.l("IND18","IND33",euc27,an));
IS_Common_Report("OPEN-GEM","IND31","IND18","EUR",an) = sum(euc27, P_IO.l("IND18",euc27,byear) * A_IO.l("IND18","IND31",euc27,an));



IS_Common_Report("OPEN-GEM","IND35","Total",cott_REM,an) = IS_Common_Report("OPEN-GEM","IND35","IND17",cott_REM,an) 
                                                         + IS_Common_Report("OPEN-GEM","IND35","IND18",cott_REM,an) ;
IS_Common_Report("OPEN-GEM","IND33","Total",cott_REM,an) = IS_Common_Report("OPEN-GEM","IND33","IND17",cott_REM,an) 
                                                         + IS_Common_Report("OPEN-GEM","IND33","IND18",cott_REM,an) ;
IS_Common_Report("OPEN-GEM","IND31","Total",cott_REM,an) = IS_Common_Report("OPEN-GEM","IND31","IND17",cott_REM,an) 
                                                         + IS_Common_Report("OPEN-GEM","IND31","IND18",cott_REM,an) ;

IS_Common_Report("OPEN-GEM","IND35","Share",cott_REM,an) =( IS_Common_Report("OPEN-GEM","IND35","IND17",cott_REM,an)
                                                          + IS_Common_Report("OPEN-GEM","IND35","IND18",cott_REM,an))
                                                         /( IS_Common_Report("OPEN-GEM","Domestic","IND17",cott_REM,an)
                                                          + IS_Common_Report("OPEN-GEM","Domestic","IND18",cott_REM,an));
IS_Common_Report("OPEN-GEM","IND33","Share",cott_REM,an) =( IS_Common_Report("OPEN-GEM","IND33","IND17",cott_REM,an)
                                                         + IS_Common_Report("OPEN-GEM","IND33","IND18",cott_REM,an))
                                                         /( IS_Common_Report("OPEN-GEM","Domestic","IND17",cott_REM,an)
                                                         + IS_Common_Report("OPEN-GEM","Domestic","IND18",cott_REM,an));
IS_Common_Report("OPEN-GEM","IND31","Share",cott_REM,an) =( IS_Common_Report("OPEN-GEM","IND31","IND17",cott_REM,an)
                                                         + IS_Common_Report("OPEN-GEM","IND31","IND18",cott_REM,an))
                                                         /( IS_Common_Report("OPEN-GEM","Domestic","IND17",cott_REM,an)
                                                         + IS_Common_Report("OPEN-GEM","Domestic","IND18",cott_REM,an));

IS_Common_Report("OPEN-GEM","IND35","Total",cott_REM,an) = IS_Common_Report("OPEN-GEM","IND35","Total",cott_REM,an)
                                                         / IS_Common_Report("OPEN-GEM","IND35","Total",cott_REM,"2025");
IS_Common_Report("OPEN-GEM","IND33","Total",cott_REM,an) = IS_Common_Report("OPEN-GEM","IND33","Total",cott_REM,an)
                                                         / IS_Common_Report("OPEN-GEM","IND33","Total",cott_REM,"2025");
IS_Common_Report("OPEN-GEM","IND31","Total",cott_REM,an) = IS_Common_Report("OPEN-GEM","IND31","Total",cott_REM,an)
                                                         / IS_Common_Report("OPEN-GEM","IND31","Total",cott_REM,"2025");


* Own Use
theta_dmpr_REMIND("IND17","IND17","ROW",an)$(an.val >= 2025) = theta_dmpr("IND17","IND17","ROW",an)
                                                             * IS_Common_Report("REMIND","Own","Share","ROW","2025")
                                                             / IS_Common_Report("OPEN-GEM","Own","Share","ROW","2025");

theta_dmpr_REMIND("IND18","IND18","ROW",an)$(an.val >= 2025) = theta_dmpr("IND18","IND18","ROW",an)
                                                             * IS_Common_Report("REMIND","Own","Share","ROW","2025")
                                                             / IS_Common_Report("OPEN-GEM","Own","Share","ROW","2025");


theta_dmpr_REMIND("IND17","IND17",euc27,an)$(an.val >= 2025) = theta_dmpr("IND17","IND17",euc27,an)
                                                             * IS_Common_Report("REMIND","Own","Share","EUR","2025")
                                                             / IS_Common_Report("OPEN-GEM","Own","Share","EUR","2025");

theta_dmpr_REMIND("IND18","IND18",euc27,an)$(an.val >= 2025) = theta_dmpr("IND18","IND18",euc27,an)
                                                             * IS_Common_Report("REMIND","Own","Share","EUR","2025")
                                                             / IS_Common_Report("OPEN-GEM","Own","Share","EUR","2025");


* Primary IS
theta_dmpr_REMIND(pr,"IND17","ROW",an)$(an.val >= 2025 and (not pri_is(pr)))
                                                             = theta_dmpr(pr,"IND17","ROW",an)
                                                             * (1 - theta_dmpr_REMIND("IND17","IND17","ROW",an))
                                                             / (1 - theta_dmpr("IND17","IND17","ROW",an));
                                                                                          
theta_dmpr_REMIND(pr,"IND17",euc27,an)$(an.val >= 2025 and (not pri_is(pr)))
                                                             = theta_dmpr(pr,"IND17",euc27,an)
                                                             * (1 - theta_dmpr_REMIND("IND17","IND17",euc27,an))
                                                             / (1 - theta_dmpr("IND17","IND17",euc27,an));
                                                                                          
* Secondary IS
theta_dmpr_REMIND(pr,"IND18","ROW",an)$(an.val >= 2025 and (not sec_is(pr)))
                                                             = theta_dmpr(pr,"IND18","ROW",an)
                                                             * (1 - theta_dmpr_REMIND("IND18","IND18","ROW",an))
                                                             / (1 - theta_dmpr("IND18","IND18","ROW",an));

theta_dmpr_REMIND(pr,"IND18",euc27,an)$(an.val >= 2025 and (not sec_is(pr)))
                                                             = theta_dmpr(pr,"IND18",euc27,an)
                                                             * (1 - theta_dmpr_REMIND("IND18","IND18",euc27,an))
                                                             / (1 - theta_dmpr("IND18","IND18",euc27,an));


* Construction
theta_dmpr_REMIND("IND17","IND35","ROW",an)$(an.val >= 2025) = theta_dmpr("IND17","IND35","ROW",an)
                                                             * IS_Common_Report("REMIND","IND35","Total","ROW",an)
                                                             / IS_Common_Report("OPEN-GEM","IND35","Total","ROW",an);

theta_dmpr_REMIND("IND18","IND35","ROW",an)$(an.val >= 2025) = theta_dmpr("IND18","IND35","ROW",an)
                                                             * IS_Common_Report("REMIND","IND35","Total","ROW",an)
                                                             / IS_Common_Report("OPEN-GEM","IND35","Total","ROW",an);

theta_dmpr_REMIND(pr,"IND35","ROW",an)$(an.val >= 2025 and (not pr_is(pr)))
                                                             = theta_dmpr(pr,"IND35","ROW",an)
                                                             * (1 - theta_dmpr_REMIND("IND17","IND35","ROW",an)
                                                                  - theta_dmpr_REMIND("IND18","IND35","ROW",an))
                                                             / (1 - theta_dmpr("IND17","IND35","ROW",an)
                                                                  - theta_dmpr("IND18","IND35","ROW",an));


theta_dmpr_REMIND("IND17","IND35",euc27,an)$(an.val >= 2025) = theta_dmpr("IND17","IND35",euc27,an)
                                                             * IS_Common_Report("REMIND","IND35","Total","EUR",an)
                                                             / IS_Common_Report("OPEN-GEM","IND35","Total","EUR",an);

theta_dmpr_REMIND("IND18","IND35",euc27,an)$(an.val >= 2025) = theta_dmpr("IND18","IND35",euc27,an)
                                                             * IS_Common_Report("REMIND","IND35","Total","EUR",an)
                                                             / IS_Common_Report("OPEN-GEM","IND35","Total","EUR",an);

theta_dmpr_REMIND(pr,"IND35",euc27,an)$(an.val >= 2025 and (not pr_is(pr)))
                                                             = theta_dmpr(pr,"IND35",euc27,an)
                                                             * (1 - theta_dmpr_REMIND("IND17","IND35",euc27,an)
                                                                  - theta_dmpr_REMIND("IND18","IND35",euc27,an))
                                                             / (1 - theta_dmpr("IND17","IND35",euc27,an)
                                                                  - theta_dmpr("IND18","IND35",euc27,an));

* Equipment
theta_dmpr_REMIND("IND17","IND33","ROW",an)$(an.val >= 2025) = theta_dmpr("IND17","IND33","ROW",an)
                                                             * IS_Common_Report("REMIND","IND33","Total","ROW",an)
                                                             / IS_Common_Report("OPEN-GEM","IND33","Total","ROW",an);

theta_dmpr_REMIND("IND18","IND33","ROW",an)$(an.val >= 2025) = theta_dmpr("IND18","IND33","ROW",an)
                                                             * IS_Common_Report("REMIND","IND33","Total","ROW",an)
                                                             / IS_Common_Report("OPEN-GEM","IND33","Total","ROW",an);

theta_dmpr_REMIND(pr,"IND33","ROW",an)$(an.val >= 2025 and (not pr_is(pr)))
                                                             = theta_dmpr(pr,"IND33","ROW",an)
                                                             * (1 - theta_dmpr_REMIND("IND17","IND33","ROW",an)
                                                                  - theta_dmpr_REMIND("IND18","IND33","ROW",an))
                                                             / (1 - theta_dmpr("IND17","IND33","ROW",an)
                                                                  - theta_dmpr("IND18","IND33","ROW",an));


theta_dmpr_REMIND("IND17","IND33",euc27,an)$(an.val >= 2025) = theta_dmpr("IND17","IND33",euc27,an)
                                                             * IS_Common_Report("REMIND","IND33","Total","EUR",an)
                                                             / IS_Common_Report("OPEN-GEM","IND33","Total","EUR",an);

theta_dmpr_REMIND("IND18","IND33",euc27,an)$(an.val >= 2025) = theta_dmpr("IND18","IND33",euc27,an)
                                                             * IS_Common_Report("REMIND","IND33","Total","EUR",an)
                                                             / IS_Common_Report("OPEN-GEM","IND33","Total","EUR",an);

theta_dmpr_REMIND(pr,"IND33",euc27,an)$(an.val >= 2025 and (not pr_is(pr)))
                                                             = theta_dmpr(pr,"IND33",euc27,an)
                                                             * (1 - theta_dmpr_REMIND("IND17","IND33",euc27,an)
                                                                  - theta_dmpr_REMIND("IND18","IND33",euc27,an))
                                                             / (1 - theta_dmpr("IND17","IND33",euc27,an)
                                                                  - theta_dmpr("IND18","IND33",euc27,an));

* Metals
theta_dmpr_REMIND("IND17","IND31","ROW",an)$(an.val >= 2025) = theta_dmpr("IND17","IND31","ROW",an)
                                                             * IS_Common_Report("REMIND","IND31","Total","ROW",an)
                                                             / IS_Common_Report("OPEN-GEM","IND31","Total","ROW",an);

theta_dmpr_REMIND("IND18","IND31","ROW",an)$(an.val >= 2025) = theta_dmpr("IND18","IND31","ROW",an)
                                                             * IS_Common_Report("REMIND","IND31","Total","ROW",an)
                                                             / IS_Common_Report("OPEN-GEM","IND31","Total","ROW",an);

theta_dmpr_REMIND(pr,"IND31","ROW",an)$(an.val >= 2025 and (not pr_is(pr)))
                                                             = theta_dmpr(pr,"IND31","ROW",an)
                                                             * (1 - theta_dmpr_REMIND("IND17","IND31","ROW",an)
                                                                  - theta_dmpr_REMIND("IND18","IND31","ROW",an))
                                                             / (1 - theta_dmpr("IND17","IND31","ROW",an)
                                                                  - theta_dmpr("IND18","IND31","ROW",an));


theta_dmpr_REMIND("IND17","IND31",euc27,an)$(an.val >= 2025) = theta_dmpr("IND17","IND31",euc27,an)
                                                             * IS_Common_Report("REMIND","IND31","Total","EUR",an)
                                                             / IS_Common_Report("OPEN-GEM","IND31","Total","EUR",an);

theta_dmpr_REMIND("IND18","IND31",euc27,an)$(an.val >= 2025) = theta_dmpr("IND18","IND31",euc27,an)
                                                             * IS_Common_Report("REMIND","IND31","Total","EUR",an)
                                                             / IS_Common_Report("OPEN-GEM","IND31","Total","EUR",an);

theta_dmpr_REMIND(pr,"IND31",euc27,an)$(an.val >= 2025 and (not pr_is(pr)))
                                                             = theta_dmpr(pr,"IND31",euc27,an)
                                                             * (1 - theta_dmpr_REMIND("IND17","IND31",euc27,an)
                                                                  - theta_dmpr_REMIND("IND18","IND31",euc27,an))
                                                             / (1 - theta_dmpr("IND17","IND31",euc27,an)
                                                                  - theta_dmpr("IND18","IND31",euc27,an));

parameter
beta_share_REMIND(pr,cott,cutt,stime)
delta_share_REMIND(pr,cott,stime)
;

* Imports of EU from ROW or Exports ROW to EU
beta_share_REMIND("IND17",euc27,"ROW",an)$(an.val >= 2025) = betashare("IND17",euc27,"ROW",an)**(sigmai("IND17",euc27,an))
                                                           * ( IS_Common_Report("REMIND","Imports","Total","EUR",an)
                                                              /IS_Common_Report("REMIND","Imports","Total","EUR","2025"))
                                                           / ( IS_Common_Report("OPEN-GEM","Imports","Total","EUR",an)
                                                              /IS_Common_Report("OPEN-GEM","Imports","Total","EUR","2025"));

beta_share_REMIND("IND18",euc27,"ROW",an)$(an.val >= 2025) = betashare("IND18",euc27,"ROW",an)**(sigmai("IND18",euc27,an))
                                                           * ( IS_Common_Report("REMIND","Imports","Total","EUR",an)
                                                              /IS_Common_Report("REMIND","Imports","Total","EUR","2025"))
                                                           / ( IS_Common_Report("OPEN-GEM","Imports","Total","EUR",an)
                                                              /IS_Common_Report("OPEN-GEM","Imports","Total","EUR","2025"));

beta_share_REMIND("IND17",euc27,eu27,an)$(an.val >= 2025)   = betashare("IND17",euc27,eu27,an)**(sigmai("IND17",euc27,an))
                                                             * (1 - beta_share_REMIND("IND17",euc27,"ROW",an))
                                                             / (1 - betashare("IND17",euc27,"ROW",an)**(sigmai("IND17",euc27,an)));


beta_share_REMIND("IND18",euc27,eu27,an)$(an.val >= 2025)   = betashare("IND18",euc27,eu27,an)**(sigmai("IND18",euc27,an))
                                                             * (1 - beta_share_REMIND("IND18",euc27,"ROW",an))
                                                             / (1 - betashare("IND18",euc27,"ROW",an)**(sigmai("IND18",euc27,an)));


* Imports of ROW from EU or Exports EU to ROW
delta_share_REMIND("IND17","ROW",an)$(an.val >= 2025)        = deltashare("IND17","ROW",an)
                                                           * (( IS_Common_Report("REMIND","Imports","Total","ROW",an)
                                                              /IS_Common_Report("REMIND","Imports","Total","ROW","2025"))
                                                           / ( IS_Common_Report("OPEN-GEM","Imports","Total","ROW",an)
                                                              /IS_Common_Report("OPEN-GEM","Imports","Total","ROW","2025")))**(0.10);


delta_share_REMIND("IND18","ROW",an)$(an.val >= 2025)        = deltashare("IND18","ROW",an)
                                                           * (( IS_Common_Report("REMIND","Imports","Total","ROW",an)
                                                              /IS_Common_Report("REMIND","Imports","Total","ROW","2025"))
                                                           / ( IS_Common_Report("OPEN-GEM","Imports","Total","ROW",an)
                                                              /IS_Common_Report("OPEN-GEM","Imports","Total","ROW","2025")))**(0.10);

* Unloading main parameters for the Link
$if %sw_REMIND% == "0"     execute_unload    '%path%\External_Links\Remind\OPENGEM_REMIND_input.gdx',  theta_dmpr_REMIND, beta_share_REMIND, delta_share_REMIND;









