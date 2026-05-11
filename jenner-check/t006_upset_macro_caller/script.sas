/* Adapted from vis_review_kit/06_macros/upset_plot.sas
 *
 * %upset_plot takes (data=, personID=, itemnum=, itemname=) plus
 * width/height and emits an UpSet plot. This bundle exercises the
 * macro-parameter binding portion of that contract: a smaller
 * %upset_summary macro that takes the same caller signature and
 * produces the two summary datasets the plot ultimately consumes
 * (per-item counts and per-subject combination strings).
 *
 * The caller substitutes real variable names from a small AE-like
 * dataset, mirroring how the upstream macro would be invoked from
 * production code:
 *   %upset_plot(data=demodata, personID=SUBJID, itemnum=symptom_code, itemname=symptom_label);
 */

%macro upset_summary(data=, personID=, itemnum=, itemname=);
  /* normalise the user's column names into the canonical
   * (ID, itemnum, itemname) shape, just like upset_plot does. */
  data __upset1;
    set &data;
    ID       = &personID;
    itemnum  = &itemnum;
    itemname = &itemname;
    keep ID itemnum itemname;
  run;

  proc sort data=__upset1 out=__upset2 nodupkey;
    by ID itemnum;
  run;

  proc freq data=__upset2 noprint;
    tables itemnum*itemname / out=single_count(drop=percent);
  run;

  proc transpose data=__upset2 out=__upset3 prefix=item_;
    by ID;
    id itemnum;
    var itemnum;
  run;

  data __upset4;
    length comb $200;
    set __upset3;
    array ar(5) item_1 item_2 item_3 item_4 item_5;
    do i = 1 to dim(ar);
      if not missing(ar(i)) then comb = catx("/", comb, ar(i));
    end;
    drop i _NAME_;
  run;

  proc freq data=__upset4 noprint;
    tables comb / out=comb_count(drop=percent);
  run;

  proc sort data=comb_count;
    by descending count;
  run;
%mend upset_summary;

/* A small symptom-tracking dataset; column names match what the
 * upstream macro's parameters expect when invoked with the
 * demodata example shown in the README. */
data demodata;
  length symptom_label $20;
  input SUBJID symptom_code symptom_label $;
  datalines;
1 1 Rhinorrhoea
1 4 Cough
1 5 Fever
2 1 Rhinorrhoea
2 2 Fatigue
3 3 Sore_throat
3 4 Cough
4 1 Rhinorrhoea
4 5 Fever
5 2 Fatigue
5 3 Sore_throat
5 4 Cough
6 1 Rhinorrhoea
6 2 Fatigue
7 4 Cough
;
run;

%upset_summary(
  data=demodata,
  personID=SUBJID,
  itemnum=symptom_code,
  itemname=symptom_label
);

proc print data=single_count;
  title "single_count — per-symptom subject counts";
run;

proc print data=comb_count;
  title "comb_count — per-combination subject counts (descending)";
run;
