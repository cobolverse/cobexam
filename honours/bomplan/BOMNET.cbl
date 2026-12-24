       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOMNET.
      * PLAN ONE PART, SIX WEEKS, AND PASS ITS NEEDS TO ITS CHILDREN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY PARTTAB.
       01  WS-WEEK                 PIC 9 COMP.
       01  WS-START                PIC S9 COMP.
       01  WS-FIRST                PIC 9 COMP VALUE 1.
       01  WS-STOCK                PIC S9(6) COMP-3.
       01  WS-SHORT                PIC S9(6) COMP-3.
       01  WS-ORDER                PIC S9(6) COMP-3.
       01  WS-GOOD                 PIC S9(6) COMP-3.
       01  WS-LOTS                 PIC S9(6) COMP-3.
       01  WS-LEFT                 PIC S9(6) COMP-3.
       01  WS-KEEP                 PIC 9V999 COMP-3.
       01  WS-NEED                 PIC S9(7)V9 COMP-3.
       LINKAGE SECTION.
       01  LN-PART                 PIC 99 COMP.
       PROCEDURE DIVISION USING LN-PART.
       PLAN-PART.
           MOVE PT-ON-HAND (LN-PART) TO WS-STOCK
           COMPUTE WS-KEEP = 1 - PT-SCRAP (LN-PART) / 100
           PERFORM PLAN-WEEK THRU PLAN-WEEK-EXIT
               VARYING WS-WEEK FROM 1 BY 1 UNTIL WS-WEEK > 6
           MOVE WS-STOCK TO PT-STOCK (LN-PART)
           GOBACK.
       PLAN-WEEK.
           ADD PT-RECEIPT (LN-PART, WS-WEEK) TO WS-STOCK
           SUBTRACT PT-GROSS (LN-PART, WS-WEEK) FROM WS-STOCK
           IF WS-STOCK NOT < 0
               GO TO PLAN-WEEK-EXIT
           END-IF
           COMPUTE WS-SHORT = 0 - WS-STOCK
      *    ENOUGH TO START WITH THAT THE GOOD ONES COVER THE GAP,
      *    THEN UP TO WHOLE LOTS.
           DIVIDE WS-SHORT BY WS-KEEP GIVING WS-ORDER
           COMPUTE WS-GOOD = WS-ORDER * WS-KEEP
           IF WS-GOOD < WS-SHORT
               ADD 1 TO WS-ORDER
           END-IF
           IF PT-LOT (LN-PART) > 1
               DIVIDE WS-ORDER BY PT-LOT (LN-PART)
                   GIVING WS-LOTS REMAINDER WS-LEFT
               IF WS-LEFT > 0
                   ADD 1 TO WS-LOTS
               END-IF
               MULTIPLY WS-LOTS BY PT-LOT (LN-PART) GIVING WS-ORDER
           END-IF
           COMPUTE WS-GOOD = WS-ORDER * WS-KEEP
           ADD WS-GOOD TO WS-STOCK
           ADD 1 TO PC-ORDERS
           ADD WS-ORDER TO PC-UNITS
           COMPUTE WS-START = WS-WEEK - PT-LEAD (LN-PART)
           IF WS-START < WS-FIRST
               ADD 1 TO PC-LATE
               ADD WS-ORDER TO PT-LATE-UNITS (LN-PART)
               MOVE WS-FIRST TO WS-START
           ELSE
               ADD WS-ORDER TO PT-RELEASE (LN-PART, WS-START)
           END-IF
           PERFORM NEED-CHILDREN VARYING LX FROM 1 BY 1
               UNTIL LX > LINK-COUNT.
       PLAN-WEEK-EXIT.
           EXIT.
       NEED-CHILDREN.
           IF LK-PARENT (LX) = LN-PART
               COMPUTE WS-NEED = WS-ORDER * LK-USAGE (LX) + 0.9
               ADD WS-NEED TO PT-GROSS (LK-CHILD (LX), WS-START)
           END-IF.
