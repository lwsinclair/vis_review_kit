/* Adapted from vis_review_kit/06_macros/event_gant_excel.sas
 *
 * This bundle exercises the day-wise array construction at the
 * heart of %event_gant_excel — building an integer-shifted timeline
 * grid for each subject/event row and marking active vs. ongoing
 * days. The original macro then renders this grid through ODS EXCEL
 * with RWI; here we keep the data step and inspect the resulting
 * grid columns directly.
 *
 * The dummy AE dataset is the same one the upstream macro builds
 * inside its body for self-testing.
 */

data dummy;
   SUBJID="AAA"; AETERM="Adverse Event1"; AESTDY=1;  AEENDY=5;  output;
   SUBJID="AAA"; AETERM="Adverse Event2"; AESTDY=3;  AEENDY=8;  output;
   SUBJID="BBB"; AETERM="Adverse Event1"; AESTDY=2;  AEENDY=30; output;
   SUBJID="BBB"; AETERM="Adverse Event2"; AESTDY=-2; AEENDY=3;  output;
   SUBJID="BBB"; AETERM="Adverse Event3"; AESTDY=4;  AEENDY=.;  output;
   SUBJID="CCC"; AETERM="Adverse Event1"; AESTDY=15; AEENDY=20; output;
run;

/* Compute the time-range bounds. The upstream macro composes
 * min/max via a nested two-arg form; here we use the single-arg
 * aggregate form and then derive the bound in macro logic. */
proc sql noprint;
 select min(AESTDY) into :min_st trimmed from dummy;
 select max(AEENDY) into :max_en trimmed from dummy;
quit;

%put NOTE: min_st = &min_st;
%put NOTE: max_en = &max_en;

%let range = %eval(&max_en - &min_st + 1);
%put NOTE: range  = &range;

/* Day-wise array: 1..range cells, "Y" for active days,
 * "O" for ongoing-past-known-end, blank otherwise. */
data wk1;
 set dummy;
 array ar{40} $1.;
 st = AESTDY - &min_st + 1;
 if not missing(AEENDY) then en = AEENDY - &min_st + 1;
 do i = 1 to 40;
    if st <= i <= en then ar{i} = "Y";
    else if st = i and missing(en) then ar{i} = "Y";
    else if st <= i and missing(en) then ar{i} = "O";
 end;
 drop i;
run;

proc print data=wk1;
 var SUBJID AETERM AESTDY AEENDY st en;
 title "Event timeline coordinates (shifted to 1..N grid)";
run;

proc freq data=wk1;
 tables AETERM SUBJID;
 title "Event-type and per-subject counts";
run;
