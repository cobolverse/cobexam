       IDENTIFICATION DIVISION.
       PROGRAM-ID. TRAILER.
      * BATCH BALANCING. EACH BATCH IS AN H RECORD, D RECORDS AND A T
      * RECORD THAT CARRIES THE COUNT AND THE SIGNED TOTAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BATCH-FILE ASSIGN TO KEYBOARD
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  BATCH-FILE.
       01  BATCH-REC.
           05  BR-TYPE             PIC X.
           05  BR-BODY             PIC X(15).
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  WS-TYPE             PIC X.
           05  WS-BODY             PIC X(15).
           05  WS-HEADER REDEFINES WS-BODY.
               10  HD-BATCH        PIC X(4).
               10  HD-DATE         PIC 9(6).
               10  FILLER          PIC X(5).
           05  WS-DETAIL REDEFINES WS-BODY.
               10  DT-ACCOUNT      PIC 9(6).
               10  DT-AMOUNT       PIC S9(5)V99.
               10  DT-AMOUNT-X REDEFINES DT-AMOUNT
                                   PIC X(7).
               10  FILLER          PIC XX.
           05  WS-TRAILER REDEFINES WS-BODY.
               10  TR-COUNT        PIC 9(4).
               10  TR-TOTAL        PIC S9(7)V99.
               10  FILLER          PIC XX.
       77  WS-EOF                  PIC X VALUE "N".
       77  WS-BATCH                PIC X(4).
       77  WS-OPEN-SW              PIC X VALUE "N".
           88  BATCH-OPEN          VALUE "Y".
       77  WS-COUNT                PIC 9(4).
       77  WS-REJECTS              PIC 9(4).
       77  WS-SUM                  PIC S9(7)V99.
       77  WS-DIFF                 PIC S9(7)V99.
       77  WS-HASH                 PIC 9(4).
       77  WS-GOOD-BATCHES         PIC 99 VALUE 0.
       77  WS-BAD-BATCHES          PIC 99 VALUE 0.
       77  ED-SUM                  PIC -(7)9.99.
       77  ED-DIFF                 PIC +(7)9.99.
       PROCEDURE DIVISION.
       TOP-LEVEL.
           OPEN INPUT BATCH-FILE
           PERFORM NEXT-RECORD
           PERFORM UNTIL WS-EOF = "Y"
               EVALUATE WS-TYPE ALSO WS-OPEN-SW
                   WHEN "H" ALSO "N"
                       PERFORM START-BATCH
                   WHEN "H" ALSO "Y"
                       DISPLAY "BATCH " WS-BATCH " NO TRAILER"
                       ADD 1 TO WS-BAD-BATCHES
                       PERFORM START-BATCH
                   WHEN "D" ALSO "Y"
                       PERFORM ADD-DETAIL
                   WHEN "T" ALSO "Y"
                       PERFORM BALANCE-BATCH
                   WHEN OTHER
                       DISPLAY "STRAY RECORD " WS-TYPE
               END-EVALUATE
               PERFORM NEXT-RECORD
           END-PERFORM
           IF BATCH-OPEN
               DISPLAY "BATCH " WS-BATCH " NO TRAILER"
               ADD 1 TO WS-BAD-BATCHES
           END-IF
           CLOSE BATCH-FILE
           DISPLAY "BATCHES GOOD " WS-GOOD-BATCHES
               " BAD " WS-BAD-BATCHES
           STOP RUN.
       NEXT-RECORD.
           READ BATCH-FILE INTO WS-REC
               AT END MOVE "Y" TO WS-EOF
           END-READ.
       START-BATCH.
           MOVE HD-BATCH TO WS-BATCH
           MOVE ZERO TO WS-COUNT WS-REJECTS WS-SUM WS-HASH
           SET BATCH-OPEN TO TRUE.
       ADD-DETAIL.
           ADD 1 TO WS-COUNT
           IF DT-ACCOUNT IS NOT NUMERIC OR DT-AMOUNT IS NOT NUMERIC
               ADD 1 TO WS-REJECTS
               DISPLAY "  REJECT " DT-ACCOUNT " " DT-AMOUNT-X
           ELSE
               ADD DT-AMOUNT TO WS-SUM
      *        THE HASH KEEPS ONLY ITS LOW FOUR DIGITS.
               COMPUTE WS-HASH =
                   FUNCTION MOD (WS-HASH + DT-ACCOUNT, 10000)
           END-IF.
       BALANCE-BATCH.
           MOVE WS-SUM TO ED-SUM
           DISPLAY "BATCH " WS-BATCH " COUNT " WS-COUNT
               " SUM " ED-SUM " HASH " WS-HASH
           SUBTRACT TR-TOTAL FROM WS-SUM GIVING WS-DIFF
           IF WS-DIFF = ZERO AND TR-COUNT = WS-COUNT
                   AND WS-REJECTS = ZERO
               ADD 1 TO WS-GOOD-BATCHES
           ELSE
               ADD 1 TO WS-BAD-BATCHES
               MOVE WS-DIFF TO ED-DIFF
               DISPLAY "  OUT BY " ED-DIFF
                   " EXPECTED COUNT " TR-COUNT
           END-IF
           MOVE "N" TO WS-OPEN-SW.
