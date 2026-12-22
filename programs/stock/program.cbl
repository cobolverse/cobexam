       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOCK.
      * STOCK LEDGER. M LINES LOAD THE ITEM TABLE (SKUS ASCENDING),
      * R AND I LINES RECEIVE AND ISSUE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT STOCK-IN ASSIGN TO KEYBOARD
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  STOCK-IN.
       01  STOCK-REC.
           05  SR-TYPE             PIC X.
           05  SR-SKU              PIC X(5).
           05  SR-QTY              PIC 9(4).
           05  SR-REORDER          PIC 9(4).
           05  SR-DESC             PIC X(10).
       WORKING-STORAGE SECTION.
       77  WS-EOF                  PIC 9 VALUE 0.
       77  WS-ITEM-COUNT           PIC 99 COMP VALUE 0.
       77  WS-BAD-COUNT            PIC 99 VALUE 0.
       01  ITEM-TABLE.
           05  ITEM OCCURS 1 TO 20 TIMES
                   DEPENDING ON WS-ITEM-COUNT
                   ASCENDING KEY IS IT-SKU
                   INDEXED BY IX.
               10  IT-SKU          PIC X(5).
               10  IT-DESC         PIC X(10).
               10  IT-ON-HAND      PIC S9(5) COMP-3.
               10  IT-REORDER      PIC 9(4).
               10  IT-SHORT        PIC S9(5) COMP-3.
       01  WS-SHIP                 PIC S9(5) COMP-3.
       01  OUT-LINE.
           05  OL-SKU              PIC X(5).
           05  FILLER              PIC X VALUE SPACE.
           05  OL-DESC             PIC X(10).
           05  OL-ON-HAND          PIC ----,--9.
           05  OL-NOTE             PIC X(20).
       01  ED-QTY                  PIC Z(4)9.
       PROCEDURE DIVISION.
       0000-MAIN.
           OPEN INPUT STOCK-IN
           READ STOCK-IN AT END MOVE 1 TO WS-EOF END-READ
           PERFORM 1000-HANDLE-LINE UNTIL WS-EOF = 1
           CLOSE STOCK-IN
           PERFORM 3000-REPORT-ITEM VARYING IX FROM 1 BY 1
               UNTIL IX > WS-ITEM-COUNT
           DISPLAY "REJECTED " WS-BAD-COUNT
           STOP RUN.
       1000-HANDLE-LINE.
           EVALUATE SR-TYPE
               WHEN "M"
                   PERFORM 1100-LOAD-ITEM
               WHEN "R"
               WHEN "I"
                   PERFORM 2000-POST
               WHEN OTHER
                   ADD 1 TO WS-BAD-COUNT
           END-EVALUATE
           READ STOCK-IN AT END MOVE 1 TO WS-EOF END-READ.
       1100-LOAD-ITEM.
           ADD 1 TO WS-ITEM-COUNT
           SET IX TO WS-ITEM-COUNT
           MOVE SR-SKU TO IT-SKU (IX)
           MOVE SR-DESC TO IT-DESC (IX)
           MOVE SR-QTY TO IT-ON-HAND (IX)
           MOVE SR-REORDER TO IT-REORDER (IX)
           MOVE ZERO TO IT-SHORT (IX).
       2000-POST.
           SEARCH ALL ITEM
               AT END
                   ADD 1 TO WS-BAD-COUNT
                   DISPLAY "NO SUCH ITEM " SR-SKU
               WHEN IT-SKU (IX) = SR-SKU
                   IF SR-TYPE = "R"
                       PERFORM 2100-RECEIVE
                   ELSE
                       PERFORM 2200-ISSUE
                   END-IF
           END-SEARCH.
       2100-RECEIVE.
      *    OLD SHORTAGES ARE FILLED BEFORE ANYTHING GOES ON THE SHELF.
           IF IT-SHORT (IX) >= SR-QTY
               SUBTRACT SR-QTY FROM IT-SHORT (IX)
           ELSE
               COMPUTE IT-ON-HAND (IX) =
                   IT-ON-HAND (IX) + SR-QTY - IT-SHORT (IX)
               MOVE ZERO TO IT-SHORT (IX)
           END-IF.
       2200-ISSUE.
           IF SR-QTY > IT-ON-HAND (IX)
               MOVE IT-ON-HAND (IX) TO WS-SHIP
               COMPUTE IT-SHORT (IX) =
                   IT-SHORT (IX) + SR-QTY - WS-SHIP
               MOVE WS-SHIP TO ED-QTY
               DISPLAY "PARTIAL " SR-SKU ED-QTY " OF " SR-QTY
           ELSE
               MOVE SR-QTY TO WS-SHIP
           END-IF
           SUBTRACT WS-SHIP FROM IT-ON-HAND (IX).
       3000-REPORT-ITEM.
           MOVE IT-SKU (IX) TO OL-SKU
           MOVE IT-DESC (IX) TO OL-DESC
           COMPUTE OL-ON-HAND = IT-ON-HAND (IX) - IT-SHORT (IX)
           EVALUATE TRUE
               WHEN IT-SHORT (IX) > 0
                   MOVE " BACKORDER" TO OL-NOTE
               WHEN IT-ON-HAND (IX) <= IT-REORDER (IX)
                   MOVE " REORDER" TO OL-NOTE
               WHEN OTHER
                   MOVE SPACES TO OL-NOTE
           END-EVALUATE
           DISPLAY OUT-LINE.
