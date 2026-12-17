*######################################################################################################################*
*                                           SCENARIO ASSUMPTIONS                                                       *
*######################################################################################################################*
*  Load Exogenous Assumptions
Parameters
exo_tgk(pr,cott,stime)           Technical progress - Capital
exo_tgl(pr,cott,stime)           Technical progress - Labour
exo_tge(pr,br,cott,stime)        Technical progress - Energy
exo_tgm(pr,br,cott,stime)        Technical progress - Material
exo_tfp(pr,cott,stime)           Total factor productivity
exo_stp(cott,stime)              Social Time Preference
exo_TotPopulation(cott,stime)    Total Population
exo_investments(cott,stime)      Exogenous Investment 
exo_gctv(cott,stime)             Governement Expenditures
exo_txem(br,cott,stime)          Exogenous Carbon Tax on Firms  
exo_txemh(cott,stime)            Exogenous Carbon Tax on Households
OECD_GDP(cott,stime)             GDP Targets
;

$if %sw_CHM_REC% == "0"   EXECUTE  "GDXXRW I=%path%\Exogenous_Assumptions.xlsx  O=%path%\Exogenous_Assumptions.gdx    index=INDEX!a1:f100  rwait = 1000";
$if %sw_CHM_REC% == "1"   EXECUTE  "GDXXRW I=%path%\Exogenous_Assumptions_REC.xlsx  O=%path%\Exogenous_Assumptions_REC.gdx    index=INDEX!a1:f100  rwait = 1000";

$if %sw_CHM_REC% == "0"   execute_load      '%path%\Exogenous_Assumptions.gdx',
$if %sw_CHM_REC% == "1"   execute_load      '%path%\Exogenous_Assumptions_REC.gdx',
* Technical progress - Capital
exo_tgk
* Technical progress - Labour
exo_tgl
* Technical progress - Energy
exo_tge
* Technical progress - Material
exo_tgm
* Total factor productivity
exo_tfp
* Social Time Preference
exo_stp
* Population
exo_TotPopulation
* Exogenous investments
exo_investments
* Governement Expenditures
exo_gctv
* Environmental Taxes
exo_txem
exo_txemh
* GDP Targets
OECD_GDP
;

tgk(pr,cott,an)                   = exo_tgk(pr,cott,an) ;
tgl(pr,cott,an)                   = exo_tgl(pr,cott,an) ;
tge(prfuel,pr,cott,an)            = exo_tge(prfuel,pr,cott,an) ;
tgm(pr,br,cott,an)                = exo_tgm(pr,br,cott,an);
tfp(pr,cott,an)                   = 1;
tfpexo(pr,cott,an)                = exo_tfp(pr,cott,an);

* Social Time Preference
stp(cott,an)                      = exo_stp(cott,an);

* Population
TotPopulation(cott,an)            = exo_TotPopulation(cott,an)   ;

* Investments
investments(cott,an)              = exo_investments(cott,an);

* Governement Expenditures
gctv(cott,an)                     = exo_gctv(cott,an);

* Environmental Taxes
txem(br,cott,an)                  = exo_txem(br,cott,an);
txemh(cott,an)                    = exo_txemh(cott,an) ;

* External links with Models
$setglobal sw_REMIND "1";

Parameters
base_tgm_REMIND(pr,br,cott,stime)
base_theta_dmpr_REMIND(pr,br,cott,stime)
base_beta_share_REMIND(pr,cott,cutt,stime)
base_delta_share_REMIND(pr,cott,stime)
;

$if %sw_REMIND% == "1"  execute_load    '%path%\External_Links\Remind\OPENGEM_REMIND_input.gdx', base_theta_dmpr_REMIND = theta_dmpr_REMIND, base_beta_share_REMIND = beta_share_REMIND, base_delta_share_REMIND = delta_share_REMIND;
$if %sw_REMIND% == "1"  theta_dmpr(pr,br,cott,an)$sum(pr1, base_theta_dmpr_REMIND(pr1,br,cott,an)) = base_theta_dmpr_REMIND(pr,br,cott,an);
$if %sw_REMIND% == "1"  betashare(br,cott,cutt,an)$((an.val >= 2025) and base_beta_share_REMIND(br,cott,cutt,an)) = base_beta_share_REMIND(br,cott,cutt,an)**(1/sigmai(br,cott,an));
$if %sw_REMIND% == "1"  deltashare(pr,cott,an)$((an.val >= 2025) and base_delta_share_REMIND(pr,cott,an)) = base_delta_share_REMIND(pr,cott,an);
$if %sw_REMIND% == "1"  ac(br,cott,an)$((an.val >= 2025) and base_delta_share_REMIND(br,cott,an)) = ((deltashare(br,cott,an)**sigmax(br,cott,byear)*P_IMP.l(br,cott,byear)**(1-sigmax(br,cott,byear)) + (1-deltashare(br,cott,an))**(sigmax(br,cott,byear))*P_XD.l(br,cott,byear)**(1-sigmax(br,cott,byear)))**(1/(1-sigmax(br,cott,byear))) )/P_Y.l(br,cott,byear);





