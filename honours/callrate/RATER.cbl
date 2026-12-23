       IDENTIFICATION DIVISION.
       PROGRAM-ID. RATER.
      * ONE CALL: WHERE TO, HOW MUCH OF IT AT PEAK, WHAT IT COSTS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY RATES.
       01  WS-BEST                 PIC 99 COMP.
       01  WS-BEST-LEN             PIC 9 COMP.
       01  WS-CLOCK.
           05  WS-HH               PIC 99.
           05  WS-MM               PIC 99.
           05  WS-SS               PIC 99.
       01  WS-FROM                 PIC S9(6) COMP.
       01  WS-TO                   PIC S9(6) COMP.
       01  WS-BILLED               PIC S9(6) COMP.
       01  WS-LEFT                 PIC S9(6) COMP.
       01  WS-OVERLAP              PIC S9(6) COMP.
       01  WS-LOW                  PIC S9(6) COMP.
       01  WS-HIGH                 PIC S9(6) COMP.
       01  WS-DAY                  PIC S9(6) COMP.
       LINKAGE SECTION.
       COPY CALLPARM.
       PROCEDURE DIVISION USING CALL-PARM.
       RATE-CALL.
           MOVE ZERO TO CP-ZONE CP-PEAK CP-OFF-PEAK CP-FREE-USED
                        CP-CHARGE
           PERFORM FIND-ZONE
           IF WS-BEST = 0
               GOBACK
           END-IF
           MOVE RT-ZONE (WS-BEST) TO CP-ZONE
           SET ZX TO CP-ZONE
           MOVE ZT-NAME (ZX) TO CP-ZONE-NAME
           PERFORM ROUND-SECONDS
           PERFORM SPLIT-PEAK
           IF CP-ZONE < 3
               PERFORM USE-FREE-SECONDS
           END-IF
           COMPUTE CP-CHARGE ROUNDED =
               (CP-PEAK * ZT-PEAK-RATE (ZX)
                + CP-OFF-PEAK * ZT-OFF-RATE (ZX)) / 60
           IF CP-PEAK + CP-OFF-PEAK > 0
               ADD ZT-CONNECT (ZX) TO CP-CHARGE
           END-IF
           GOBACK.
       FIND-ZONE.
      *    THE LONGEST PREFIX WINS.
           MOVE 0 TO WS-BEST WS-BEST-LEN
           PERFORM VARYING RX FROM 1 BY 1 UNTIL RX > 12
               IF RT-LEN (RX) > WS-BEST-LEN
                 AND CP-DIALLED (1:RT-LEN (RX)) =
                     RT-PREFIX (RX) (1:RT-LEN (RX))
                   SET WS-BEST TO RX
                   MOVE RT-LEN (RX) TO WS-BEST-LEN
               END-IF
           END-PERFORM.
       ROUND-SECONDS.
      *    THIRTY SECONDS AT LEAST, THEN BY SIXES.
           MOVE CP-SECONDS TO WS-BILLED
           IF WS-BILLED = 0
               EXIT PARAGRAPH
           END-IF
           IF WS-BILLED < 30
               MOVE 30 TO WS-BILLED
           ELSE
               COMPUTE WS-BILLED = (WS-BILLED + 5) / 6
               MULTIPLY 6 BY WS-BILLED
           END-IF.
       SPLIT-PEAK.
      *    PEAK IS 08:00 TO 18:00. A CALL MAY RUN INTO ANOTHER DAY.
           MOVE CP-START TO WS-CLOCK
           COMPUTE WS-FROM = WS-HH * 3600 + WS-MM * 60 + WS-SS
           COMPUTE WS-TO = WS-FROM + WS-BILLED
           PERFORM VARYING WS-DAY FROM 0 BY 86400
                   UNTIL WS-DAY > WS-TO
               COMPUTE WS-LOW = WS-DAY + 28800
               COMPUTE WS-HIGH = WS-DAY + 64800
               IF WS-FROM > WS-LOW
                   MOVE WS-FROM TO WS-LOW
               END-IF
               IF WS-TO < WS-HIGH
                   MOVE WS-TO TO WS-HIGH
               END-IF
               COMPUTE WS-OVERLAP = WS-HIGH - WS-LOW
               IF WS-OVERLAP > 0
                   ADD WS-OVERLAP TO CP-PEAK
               END-IF
           END-PERFORM
           COMPUTE CP-OFF-PEAK = WS-BILLED - CP-PEAK.
       USE-FREE-SECONDS.
      *    FREE SECONDS GO TO THE PEAK PART FIRST.
           MOVE CP-FREE-LEFT TO WS-LEFT
           IF WS-LEFT > CP-PEAK
               ADD CP-PEAK TO CP-FREE-USED
               SUBTRACT CP-PEAK FROM WS-LEFT
               MOVE ZERO TO CP-PEAK
           ELSE
               ADD WS-LEFT TO CP-FREE-USED
               SUBTRACT WS-LEFT FROM CP-PEAK
               MOVE ZERO TO WS-LEFT
           END-IF
           IF WS-LEFT > CP-OFF-PEAK
               MOVE CP-OFF-PEAK TO WS-LEFT
           END-IF
           ADD WS-LEFT TO CP-FREE-USED
           SUBTRACT WS-LEFT FROM CP-OFF-PEAK
           SUBTRACT CP-FREE-USED FROM CP-FREE-LEFT.
