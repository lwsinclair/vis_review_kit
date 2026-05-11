/* Adapted from vis_review_kit/06_macros/event_gant_excel.sas
 *
 * %event_gant_excel takes seven configurable parameters that map
 * a caller's column names onto the macro's internal pipeline:
 *
 *   outpath / outfile         — output destination
 *   target_dataest            — input dataset
 *   target_id                 — subject ID column
 *   target_event_name         — event-name column
 *   target_st  / target_en    — start / end day columns
 *
 * This bundle exercises that parameter-binding contract via a
 * smaller %event_table macro with the same configurable column
 * names, then renders the same kind of horizontal-span timeline
 * the Excel output would show — using a native ODS SVG SGPLOT
 * instead of ODS EXCEL + RWI.
 *
 * Caller plugs in a small AE-shaped dataset that mirrors what
 * Pharma SDTM AE domains look like (USUBJID/AETERM/AESTDY/AEENDY).
 */

%macro event_table(
   target_dataest=
  ,target_id=
  ,target_event_name=
  ,target_st=
  ,target_en=
);

  /* Compute the per-row timeline coordinates and a sortable
   * combined label, exactly the shape %event_gant_excel feeds to
   * its ODS EXCEL renderer. */
  proc sql noprint;
    select min(&target_st) into :min_st trimmed from &target_dataest;
    select max(&target_en) into :max_en trimmed from &target_dataest;
  quit;

  %put NOTE: timeline window = &min_st .. &max_en;

  data wk1;
    set &target_dataest;
    length label $60;
    label = catx(" / ", &target_id, &target_event_name);
    st_shift = &target_st - &min_st + 1;
    if not missing(&target_en) then en_shift = &target_en - &min_st + 1;
    keep label &target_id &target_event_name &target_st &target_en st_shift en_shift;
  run;

  proc print data=wk1;
    title "wk1 — per-row coordinates after parameter binding";
  run;

  proc sgplot data=wk1;
    highlow y=label low=&target_st high=&target_en / group=&target_id type=bar;
    xaxis label="Study Day";
    yaxis label="Subject / Event";
    title "AE timeline rendered from event_table caller binding";
  run;

%mend event_table;

/* Caller signature mirrors the README example for %event_gant_excel:
 *   target_id = SUBJID, target_event_name = AETERM,
 *   target_st = AESTDY, target_en = AEENDY. */
data ae;
  length AETERM $20;
  SUBJID="AAA"; AETERM="Adverse Event1"; AESTDY=1;  AEENDY=5;  output;
  SUBJID="AAA"; AETERM="Adverse Event2"; AESTDY=3;  AEENDY=8;  output;
  SUBJID="BBB"; AETERM="Adverse Event1"; AESTDY=2;  AEENDY=30; output;
  SUBJID="BBB"; AETERM="Adverse Event2"; AESTDY=-2; AEENDY=3;  output;
  SUBJID="BBB"; AETERM="Adverse Event3"; AESTDY=4;  AEENDY=15; output;
  SUBJID="CCC"; AETERM="Adverse Event1"; AESTDY=15; AEENDY=20; output;
run;

%event_table(
   target_dataest    = ae
  ,target_id         = SUBJID
  ,target_event_name = AETERM
  ,target_st         = AESTDY
  ,target_en         = AEENDY
);
