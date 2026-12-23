       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOMPLAN.
      * WHAT TO MAKE, AND WHEN TO START IT. SEE THE MANUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PLAN-FILE ASSIGN TO KEYBOARD
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PLAN-FILE.
       COPY PLANREC.
       WORKING-STORAGE SECTION.
       COPY PARTTAB.
       01  WS-SWITCHES.
           05  WS-EOF              PIC X VALUE "N".
               88  END-OF-PLAN     VALUE "Y".
       01  WS-WANTED               PIC X(4).
       01  WS-HIT                  PIC 99 COMP.
       01  WS-PARENT               PIC 99 COMP.
       01  WS-WEEK                 PIC 9.
       01  WS-DEPTH                PIC 99 COMP.
       01  WS-LEVEL                PIC 99 COMP.
       01  WS-PART                 PIC 99 COMP.
       01  WS-IGNORED              PIC 9(3) VALUE ZERO.
       01  PLAN-LINE.
           05  PL-ID               PIC X(4).
           05  PL-LEVEL            PIC Z9.
           05  PL-WEEKS OCCURS 7 TIMES PIC Z(5)9.
           05  PL-STOCK            PIC -(6)9.
           05  FILLER              PIC X VALUE SPACE.
           05  PL-FLAG             PIC X(5).
       01  COUNT-LINE.
           05  FILLER              PIC X(7) VALUE "ORDERS ".
           05  CL-ORDERS           PIC ZZ9.
           05  FILLER              PIC X(7) VALUE " UNITS ".
           05  CL-UNITS            PIC ZZZ,ZZ9.
           05  FILLER              PIC X(6) VALUE " LATE ".
           05  CL-LATE             PIC ZZ9.
           05  FILLER              PIC X(9) VALUE " IGNORED ".
           05  CL-IGNORED          PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-LINE.
           MOVE ZERO TO PART-COUNT LINK-COUNT
           MOVE ZERO TO PC-ORDERS PC-UNITS PC-LATE
           MOVE "N" TO PC-LOOP
           OPEN INPUT PLAN-FILE
           PERFORM READ-PLAN
           PERFORM UNTIL END-OF-PLAN
               EVALUATE TRUE
                   WHEN PR-IS-PART
                       PERFORM ADD-PART
                   WHEN PR-IS-LINK
                       PERFORM ADD-LINK
                   WHEN PR-IS-RECEIPT
                   WHEN PR-IS-DEMAND
                       PERFORM ADD-QUANTITY
               END-EVALUATE
               PERFORM READ-PLAN
           END-PERFORM
           CLOSE PLAN-FILE
           MOVE 1 TO WS-DEPTH
           PERFORM VARYING WS-PART FROM 1 BY 1
                   UNTIL WS-PART > PART-COUNT OR PC-HAS-LOOP
               CALL "BOMLEVEL" USING WS-PART WS-DEPTH
           END-PERFORM
           IF PC-HAS-LOOP
               DISPLAY "LOOP AT " PC-LOOP-PART
           ELSE
               PERFORM VARYING WS-LEVEL FROM 1 BY 1 UNTIL WS-LEVEL > 9
                       AFTER WS-PART FROM 1 BY 1
                       UNTIL WS-PART > PART-COUNT
                   IF PT-LEVEL (WS-PART) = WS-LEVEL
                       CALL "BOMNET" USING WS-PART
                       PERFORM PRINT-PART
                   END-IF
               END-PERFORM
           END-IF
           MOVE PC-ORDERS TO CL-ORDERS
           MOVE PC-UNITS TO CL-UNITS
           MOVE PC-LATE TO CL-LATE
           MOVE WS-IGNORED TO CL-IGNORED
           DISPLAY COUNT-LINE
           STOP RUN.
       READ-PLAN.
           READ PLAN-FILE
               AT END SET END-OF-PLAN TO TRUE
           END-READ.
       ADD-PART.
           MOVE PP-ID TO WS-WANTED
           PERFORM FIND-PART
           IF WS-HIT = 0
               ADD 1 TO PART-COUNT
               MOVE PART-COUNT TO WS-HIT
               INITIALIZE PT-ENTRY (WS-HIT)
               MOVE PP-ID TO PT-ID (WS-HIT)
           END-IF
           MOVE PP-ON-HAND TO PT-ON-HAND (WS-HIT)
           MOVE PP-LOT TO PT-LOT (WS-HIT)
           MOVE PP-LEAD TO PT-LEAD (WS-HIT)
           MOVE PP-SCRAP TO PT-SCRAP (WS-HIT).
       ADD-LINK.
           MOVE PB-PARENT TO WS-WANTED
           PERFORM FIND-PART
           MOVE WS-HIT TO WS-PARENT
           MOVE PB-CHILD TO WS-WANTED
           PERFORM FIND-PART
           IF WS-HIT = 0 OR WS-PARENT = 0
               ADD 1 TO WS-IGNORED
           ELSE
               ADD 1 TO LINK-COUNT
               MOVE WS-PARENT TO LK-PARENT (LINK-COUNT)
               MOVE WS-HIT TO LK-CHILD (LINK-COUNT)
               MOVE PB-USAGE TO LK-USAGE (LINK-COUNT)
           END-IF.
       ADD-QUANTITY.
           MOVE PQ-ID TO WS-WANTED
           PERFORM FIND-PART
           MOVE PQ-WEEK TO WS-WEEK
           IF WS-HIT = 0 OR WS-WEEK = 0 OR WS-WEEK > 6
               ADD 1 TO WS-IGNORED
           ELSE
               IF PR-IS-DEMAND
                   ADD PQ-QTY TO PT-GROSS (WS-HIT, WS-WEEK)
               ELSE
                   ADD PQ-QTY TO PT-RECEIPT (WS-HIT, WS-WEEK)
               END-IF
           END-IF.
       FIND-PART.
           MOVE 0 TO WS-HIT
           PERFORM VARYING PX FROM 1 BY 1
                   UNTIL PX > PART-COUNT OR WS-HIT > 0
               IF PT-ID (PX) = WS-WANTED
                   SET WS-HIT TO PX
               END-IF
           END-PERFORM.
       PRINT-PART.
           MOVE PT-ID (WS-PART) TO PL-ID
           MOVE PT-LEVEL (WS-PART) TO PL-LEVEL
           MOVE PT-LATE-UNITS (WS-PART) TO PL-WEEKS (1)
           PERFORM VARYING WS-WEEK FROM 1 BY 1 UNTIL WS-WEEK > 6
               MOVE PT-RELEASE (WS-PART, WS-WEEK)
                   TO PL-WEEKS (WS-WEEK + 1)
           END-PERFORM
           MOVE PT-STOCK (WS-PART) TO PL-STOCK
           IF PT-LATE-UNITS (WS-PART) > 0
               MOVE "LATE" TO PL-FLAG
           ELSE
               MOVE SPACES TO PL-FLAG
           END-IF
           DISPLAY PLAN-LINE.
