       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLRATE.
      * PRICES A DAY OF TELEPHONE CALLS. SEE THE MANUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CALL-FILE ASSIGN TO KEYBOARD
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  CALL-FILE.
       01  CALL-RECORD             PIC X(60).
       WORKING-STORAGE SECTION.
       01  WS-EOF                  PIC X VALUE "N".
           88  END-OF-CALLS        VALUE "Y".
       01  WS-FIELDS.
           05  WS-F                PIC X(20) OCCURS 5 TIMES.
       01  WS-FIELD-COUNT          PIC 99.
       01  WS-REST                 PIC X(20).
       01  WS-LEN                  PIC 99.
       COPY SUBTAB.
       COPY CALLPARM.
       01  WS-HIT                  PIC 99 COMP.
       01  WS-DAY-TOTAL            PIC S9(7)V99 COMP-3 VALUE ZERO.
       01  WS-BILL-WORK            COMP-3.
           05  WS-NET              PIC S9(6)V9(4).
           05  WS-DISCOUNT         PIC S9(6)V99.
           05  WS-TAX              PIC S9(6)V99.
       01  WS-ZONE                 PIC 9.
       01  WS-ZONE-TOTALS.
           05  WS-ZONE-SECONDS     PIC 9(7) COMP-3 OCCURS 4 TIMES.
       01  WS-SKIPPED              PIC 9(3) VALUE ZERO.
       01  CALL-LINE.
           05  CL-NUMBER           PIC X(6).
           05  FILLER              PIC X VALUE SPACE.
           05  CL-START            PIC 99B99B99.
           05  FILLER              PIC X VALUE SPACE.
           05  CL-ZONE             PIC X(8).
           05  CL-PEAK             PIC ZZZZ9.
           05  CL-OFF              PIC ZZZZ9.
           05  CL-FREE             PIC ZZZZ9.
           05  CL-CHARGE           PIC ZZZ9.9999.
       01  BILL-LINE.
           05  BL-NAME             PIC X(12).
           05  BL-CALLS            PIC ZZ9.
           05  BL-GROSS            PIC $$,$$9.99.
           05  BL-DISCOUNT         PIC $$$9.99-.
           05  BL-TAX              PIC $$$9.99.
           05  BL-TOTAL            PIC $$,$$9.99.
       PROCEDURE DIVISION.
       MAIN-LINE.
           INITIALIZE WS-ZONE-TOTALS
           OPEN INPUT CALL-FILE
           PERFORM READ-CALLS
           PERFORM UNTIL END-OF-CALLS
               PERFORM SPLIT-RECORD
               EVALUATE WS-F (1) ALSO WS-FIELD-COUNT
                   WHEN "S" ALSO 4
                       PERFORM ADD-SUBSCRIBER
                   WHEN "C" ALSO 5
                       PERFORM RATE-ONE-CALL
                   WHEN OTHER
                       ADD 1 TO WS-SKIPPED
               END-EVALUATE
               PERFORM READ-CALLS
           END-PERFORM
           CLOSE CALL-FILE
           PERFORM BILL-ONE VARYING SX FROM 1 BY 1
               UNTIL SX > SUB-COUNT
           PERFORM VARYING WS-ZONE FROM 1 BY 1 UNTIL WS-ZONE > 4
               DISPLAY "ZONE " WS-ZONE " " WS-ZONE-SECONDS (WS-ZONE)
           END-PERFORM
           DISPLAY "SKIPPED " WS-SKIPPED
           STOP RUN.
       READ-CALLS.
           READ CALL-FILE
               AT END SET END-OF-CALLS TO TRUE
           END-READ.
       SPLIT-RECORD.
           MOVE SPACES TO WS-FIELDS WS-REST
           MOVE ZERO TO WS-FIELD-COUNT
           UNSTRING CALL-RECORD DELIMITED BY "," OR ALL SPACES
               INTO WS-F (1) WS-F (2) WS-F (3) WS-F (4) WS-F (5)
               TALLYING IN WS-FIELD-COUNT
           END-UNSTRING.
       ADD-SUBSCRIBER.
           ADD 1 TO SUB-COUNT
           SET SX TO SUB-COUNT
           MOVE WS-F (2) TO ST-NUMBER (SX)
           MOVE WS-F (3) TO ST-PLAN (SX)
           MOVE WS-F (4) TO ST-NAME (SX)
           INSPECT ST-NAME (SX) REPLACING ALL "_" BY SPACE
           MOVE ZERO TO ST-CALLS (SX) ST-GROSS (SX)
           IF ST-PLAN (SX) = "B"
               MOVE 600 TO ST-FREE (SX)
           ELSE
               MOVE 120 TO ST-FREE (SX)
           END-IF.
       RATE-ONE-CALL.
           MOVE 0 TO WS-HIT
           PERFORM VARYING SX FROM 1 BY 1 UNTIL SX > SUB-COUNT
               IF ST-NUMBER (SX) = WS-F (2) AND WS-HIT = 0
                   SET WS-HIT TO SX
               END-IF
           END-PERFORM
           IF WS-HIT = 0
               ADD 1 TO WS-SKIPPED
           ELSE
               MOVE WS-F (3) TO CP-START
               MOVE FUNCTION NUMVAL (WS-F (4)) TO CP-SECONDS
               MOVE ST-FREE (WS-HIT) TO CP-FREE-LEFT
               MOVE ST-PLAN (WS-HIT) TO CP-PLAN
               PERFORM CLEAN-DIALLED
               CALL "RATER" USING CALL-PARM
               IF CP-UNKNOWN
                   ADD 1 TO WS-SKIPPED
               ELSE
                   MOVE CP-FREE-LEFT TO ST-FREE (WS-HIT)
                   ADD 1 TO ST-CALLS (WS-HIT)
                   ADD CP-CHARGE TO ST-GROSS (WS-HIT)
                   PERFORM PRINT-CALL
               END-IF
           END-IF.
       CLEAN-DIALLED.
      *    "+" IS SHORT FOR "00"; DASHES ARE FOR PEOPLE.
           MOVE SPACES TO CP-DIALLED
           IF WS-F (5) (1:1) = "+"
               STRING "00" WS-F (5) (2:) DELIMITED BY SIZE
                   INTO CP-DIALLED
               END-STRING
           ELSE
               MOVE WS-F (5) TO CP-DIALLED
           END-IF
           MOVE CP-DIALLED TO WS-REST
           MOVE SPACES TO CP-DIALLED
           MOVE 1 TO WS-LEN
           UNSTRING WS-REST DELIMITED BY ALL "-"
               INTO WS-F (1) WS-F (2) WS-F (3) WS-F (4)
           END-UNSTRING
           MOVE SPACES TO CP-DIALLED
           STRING WS-F (1) DELIMITED BY SPACE
                  WS-F (2) DELIMITED BY SPACE
                  WS-F (3) DELIMITED BY SPACE
                  WS-F (4) DELIMITED BY SPACE
               INTO CP-DIALLED WITH POINTER WS-LEN
           END-STRING.
       PRINT-CALL.
           MOVE ST-NUMBER (WS-HIT) TO CL-NUMBER
           MOVE CP-START TO CL-START
           INSPECT CL-START REPLACING ALL " " BY ":"
           MOVE CP-ZONE-NAME TO CL-ZONE
           MOVE CP-PEAK TO CL-PEAK
           MOVE CP-OFF-PEAK TO CL-OFF
           MOVE CP-FREE-USED TO CL-FREE
           MOVE CP-CHARGE TO CL-CHARGE
           DISPLAY CALL-LINE
           ADD CP-PEAK CP-OFF-PEAK CP-FREE-USED
               TO WS-ZONE-SECONDS (CP-ZONE).
       BILL-ONE.
      *    10% OFF WHAT IS OVER 20.00, 25% OFF WHAT IS OVER 50.00.
           MOVE ST-GROSS (SX) TO WS-NET
           MOVE ZERO TO WS-DISCOUNT
           EVALUATE TRUE
               WHEN WS-NET > 50
                   COMPUTE WS-DISCOUNT ROUNDED =
                       3 + (WS-NET - 50) * 0.25
               WHEN WS-NET > 20
                   COMPUTE WS-DISCOUNT ROUNDED =
                       (WS-NET - 20) * 0.1
           END-EVALUATE
           SUBTRACT WS-DISCOUNT FROM WS-NET
           IF ST-PLAN (SX) NOT = "X"
               COMPUTE WS-TAX ROUNDED = WS-NET * 0.0825
           ELSE
               MOVE ZERO TO WS-TAX
           END-IF
           ADD WS-TAX TO WS-NET
           MOVE ST-NAME (SX) TO BL-NAME
           MOVE ST-CALLS (SX) TO BL-CALLS
           MOVE ST-GROSS (SX) TO BL-GROSS
           COMPUTE BL-DISCOUNT = 0 - WS-DISCOUNT
           MOVE WS-TAX TO BL-TAX
           COMPUTE BL-TOTAL ROUNDED = WS-NET
           DISPLAY BILL-LINE.
