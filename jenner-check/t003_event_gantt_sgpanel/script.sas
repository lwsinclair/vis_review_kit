/* Adapted from vis_review_kit/06_macros/event_gant_excel.sas
 *
 * The upstream macro lays out the Gantt grid with one row per
 * (subject, event) pair and a horizontal day-axis across the
 * top. PROC SGPANEL with PANELBY SUBJID gives exactly the same
 * shape: one mini-Gantt per subject, stacked vertically, sharing
 * the same study-day x-axis.
 *
 * The dummy AE dataset is identical to the one the macro builds
 * inside its body. Output is an SVG panel in files[].
 */

data dummy;
   length AETERM $20;
   SUBJID="AAA"; AETERM="Adverse Event1"; AESTDY=1;  AEENDY=5;  output;
   SUBJID="AAA"; AETERM="Adverse Event2"; AESTDY=3;  AEENDY=8;  output;
   SUBJID="BBB"; AETERM="Adverse Event1"; AESTDY=2;  AEENDY=30; output;
   SUBJID="BBB"; AETERM="Adverse Event2"; AESTDY=-2; AEENDY=3;  output;
   SUBJID="BBB"; AETERM="Adverse Event3"; AESTDY=4;  AEENDY=15; output;
   SUBJID="CCC"; AETERM="Adverse Event1"; AESTDY=15; AEENDY=20; output;
run;

proc sgpanel data=dummy;
 panelby SUBJID / columns=1 rows=3;
 highlow y=AETERM low=AESTDY high=AEENDY / type=bar;
 colaxis label="Study Day";
 rowaxis label="Event";
 title "AE timeline panel — one row per subject";
 title2 "Same data shape as %event_gant_excel; rendered as a panel";
run;
