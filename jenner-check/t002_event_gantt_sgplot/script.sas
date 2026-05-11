/* Adapted from vis_review_kit/06_macros/event_gant_excel.sas
 *
 * %event_gant_excel renders an Excel Gantt chart via ODS EXCEL
 * with the SAS Report Writing Interface (dcl odsout ob()). The
 * core insight of the macro is that each AE row is a horizontal
 * timeline span between AESTDY and AEENDY.
 *
 * This bundle keeps the same dummy AE dataset the macro creates
 * internally and renders the same horizontal-span concept as a
 * native ODS SVG chart via PROC SGPLOT HIGHLOW. The resulting
 * SVG sits in files[].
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

/* Build a per-row label combining subject + event so the y-axis
 * is unambiguous (the upstream Excel rendering uses one row per
 * AE record). */
data plot_data;
 set dummy;
 length label $40;
 label = catx(" - ", SUBJID, AETERM);
run;

proc sgplot data=plot_data;
 highlow y=label low=AESTDY high=AEENDY / group=SUBJID type=bar;
 xaxis label="Study Day";
 yaxis label="Subject - Event";
 title "AE Gantt: timeline per subject-event row";
 title2 "Source data: dummy dataset built inside %event_gant_excel";
run;
