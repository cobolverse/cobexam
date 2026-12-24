       IDENTIFICATION DIVISION.
       PROGRAM-ID. TAXCALC.
      * TAX FOR A WEEK, WORKED OUT FROM A WHOLE YEAR'S BRACKETS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY TAXTAB.
       01  WS-YEAR                 PIC S9(7)V99 COMP-3.
       01  WS-YEAR-TAX             PIC S9(7)V99 COMP-3.
       01  WS-FIRST                PIC 9 COMP.
       01  WS-LAST                 PIC 9 COMP.
       LINKAGE SECTION.
       COPY TAXPARM.
       PROCEDURE DIVISION USING TAX-PARM.
       CALCULATE.
           MOVE ZERO TO TP-TAX
           COMPUTE WS-YEAR = TP-TAXABLE * 52 - TP-ALLOWANCES * 4300
           IF WS-YEAR NOT > 0
               GOBACK
           END-IF
           IF TP-STATUS = "M"
               MOVE 5 TO WS-FIRST
           ELSE
               MOVE 1 TO WS-FIRST
           END-IF
           COMPUTE WS-LAST = WS-FIRST + 3
           PERFORM VARYING TX FROM WS-LAST BY -1
                   UNTIL TX = WS-FIRST OR TT-OVER (TX) < WS-YEAR
               CONTINUE
           END-PERFORM
           COMPUTE WS-YEAR-TAX = TT-BASE (TX)
               + (WS-YEAR - TT-OVER (TX)) * TT-PERCENT (TX) / 100
           COMPUTE TP-TAX ROUNDED = WS-YEAR-TAX / 52
           GOBACK.
