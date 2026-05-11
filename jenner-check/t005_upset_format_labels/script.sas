/* Adapted from vis_review_kit/06_macros/upset_plot.sas
 *
 * %upset_plot derives an itemnum -> itemname format on the fly
 * with PROC FORMAT CNTLIN= so the rendered UpSet plot can label
 * its tick marks with the friendly item names. The control
 * dataset is shaped explicitly: FMTNAME / START / LABEL columns.
 *
 * This bundle reproduces that pattern: build a deduplicated
 * itemlist from a fixed source dataset, derive the cntlin control
 * dataset, load the format, and apply it to a downstream PROC
 * FREQ.
 */

data testdata_upset;
  length itemname $20;
  input ID itemnum itemname $;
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
;
run;

/* Step 1: distinct (itemnum, itemname) rows. */
proc sort data=testdata_upset(keep=itemnum itemname) out=itemlist nodupkey;
  by itemnum;
run;

proc print data=itemlist;
  title "itemlist — distinct items";
run;

/* Step 2: shape itemlist as a PROC FORMAT control dataset. */
data itemformat;
  set itemlist;
  FMTNAME = "itemformat";
  START   = itemnum;
  LABEL   = itemname;
run;

proc print data=itemformat;
  title "itemformat — CNTLIN control dataset";
run;

/* Step 3: register the format. */
proc format lib=work cntlin=itemformat;
run;

/* Step 4: use it. */
proc freq data=testdata_upset;
  tables itemnum;
  format itemnum itemformat.;
  title "Per-item frequency, formatted with itemformat.";
run;
