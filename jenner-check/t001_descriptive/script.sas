/*************************************************
Title: 1.Descriptive
Authors: Thea Bourdeau, 
Date: 3.22.2023
*************************************************/

/*setup*/
OPTIONS FORMCHAR="|----|+|---+=|-/\<>*";
ods graphics on  / attrpriority = none;
ods trace on;

/*filepaths*/
%let user = abourdea;
%put &user;

libname dropbox ".";

/*mock rows standing in for dropbox.cabg*/
data dropbox.cabg;
input id hosp_cntrl hosp_teach hospN dshospid $ age female los wcharlsum cm_obese pay1 race;
datalines;
1 1 1 120 1001 64 1 5 2 0 1 1
2 1 1 120 1001 71 0 9 3 1 1 2
3 2 2 80 1002 58 1 4 1 0 3 1
4 2 2 80 1002 66 0 12 4 1 2 3
5 3 1 200 1003 73 1 7 2 0 1 1
6 3 1 200 1003 49 0 3 0 0 3 4
7 1 2 95 1004 62 1 6 1 1 4 1
8 2 1 150 1005 69 0 15 5 1 1 2
9 3 2 60 1006 55 1 2 0 0 3 6
10 1 1 120 1001 77 0 8 3 1 2 1
11 2 2 80 1002 60 1 5 2 0 3 5
12 3 1 200 1003 68 0 10 4 1 1 1
13 1 2 95 1004 52 1 4 1 0 6 3
14 2 1 150 1005 74 0 11 3 1 1 1
15 3 2 60 1006 63 1 6 2 0 3 2
16 1 1 120 1001 59 0 3 0 0 3 1
;
run;


/*formats*/
proc format;
value hosp_cntrl	1="government, nonfederal" 
					2="nongovernment, nonprofit"
					3="investor owned, for profit";
value hosp_teach	1="teaching"
					2="nonteaching";
value female		0="male"
					1="female";
value cm_obese		0="not present"
					1="present";
value pay			1="medicare"
					2="medicaid"
					3="private inc. HMO"
					4="self pay"
					5="no charge"
					6="other";
value race			1="white"
					2="black"
					3="hispanic"
					4="asian or pacific islander"
					5="native american"
					6="other";
run;

/*import data*/
data cabg;
set dropbox.cabg;
/*add formats*/
format 	hosp_cntrl hosp_cntrl.
		hosp_teach hosp_teach.
		female female.
		cm_obese cm_obese.
		pay1 pay.
		race race.;
/*make dhospid numeric*/
new = input(dshospid, 8.);
   drop dshospid;
   rename new=dshospid;
/*binary variabe for median LOS*/
if 2 <= los <= 8 then los_c=0;
else los_c = 1;
/*log-transform LOS for later modeling*/
log_los = log(los);
run;

/*look at data*/
proc contents data = cabg;
run;

/*macros for descriptive analytics*/
/*full dataset*/
ods html file = "./descriptive_anlaytics_26MAR2023.html";

/*categorical*/
%macro cat(var);
proc freq data = cabg;
tables &var;
run;
%mend;

/*numeric*/
%macro num(var);
proc means data = cabg;
var &var;
run;
%mend;

/*hosp level*/
%cat(hosp_cntrl);
%cat(hosp_teach);
%num(hospN);
%num(dshospid);

/*patient level*/
%num(id);
%num(age);
%cat(female);
%num(los);
%num(wcharlsum);
%cat(cm_obese);
%cat(pay1);
%cat(race);

ods html close;

/*by los*/

ods html file = "./descriptive_by_los_28MAR2023.html";

/*categorical vars*/
%macro cat2(var);
proc freq data = cabg;
tables &var*los_c/nopercent norow;
run;
%mend;

/*numeric vars*/
%macro num2(var);
proc means data = cabg;
var &var;
class los_c;
run;
%mend;

/*hosp level*/
%cat2(hosp_cntrl);
%cat2(hosp_teach);
%num2(hospN);
%num2(dshospid);

/*patient level*/
%num2(id);
%num2(age);
%cat2(female);
%num2(los);
%num2(wcharlsum);
%cat2(cm_obese);
%cat2(pay1);
%cat2(race);

ods html close;


/*output processed dataset to DropBox*/
data dropbox.cabg_fmt;
set cabg;
run;