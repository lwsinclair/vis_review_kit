/* Adapted from vis_review_kit/06_macros/upset_plot.sas
 *
 * The data-prep half of %upset_plot. The macro:
 *   1. dedupes input rows on (personID, itemnum)
 *   2. counts how often each item appears (single_count)
 *   3. transposes long -> wide so each ID becomes one row
 *      with one column per item code
 *   4. concatenates the non-missing slots into a combination
 *      string (the "set" that ID belongs to in UpSet terms)
 *   5. counts how often each combination occurs
 *
 * Step (4) uses `do over` in the upstream macro; here we use the
 * explicit dim(ar) form so the script parses on Jenner.
 *
 * The seeded test dataset the macro generates with rand("integer")
 * is replaced with a hand-shaped equivalent so the bundle is
 * deterministic.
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
6 1 Rhinorrhoea
6 2 Fatigue
7 4 Cough
8 1 Rhinorrhoea
8 3 Sore_throat
8 5 Fever
9 4 Cough
9 5 Fever
10 1 Rhinorrhoea
10 2 Fatigue
10 4 Cough
;
run;

proc sort data=testdata_upset out=upset2 nodupkey;
  by ID itemnum;
run;

proc freq data=upset2 noprint;
  tables itemnum*itemname / out=single_count(drop=percent rename=(count=single_count));
run;

proc print data=single_count;
  title "single_count — how many subjects had each item";
run;

proc transpose data=upset2 out=upset3 prefix=item_;
  by ID;
  id itemnum;
  var itemnum;
run;

data upset4;
  length comb $200.;
  set upset3;
  array ar(5) item_1 item_2 item_3 item_4 item_5;
  do i = 1 to dim(ar);
    if not missing(ar(i)) then comb = catx("/", comb, ar(i));
  end;
  count = 1;
  drop i;
run;

proc print data=upset4;
  var ID comb;
  title "upset4 — each subject's combination string";
run;

proc freq data=upset4 noprint;
  tables comb / out=comb_count(drop=percent rename=(count=comb_count));
run;

proc sort data=comb_count;
  by descending comb_count;
run;

proc print data=comb_count;
  title "comb_count — frequency of each combination, descending";
run;
