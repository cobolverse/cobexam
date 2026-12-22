       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLBREAK.
      * SALES BY REGION AND STORE, WITH CONTROL BREAKS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SALES-FILE ASSIGN TO KEYBOARD
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SALES-FILE.
       01  SALES-REC.
           05  SA-REGION           PIC X(5).
           05  SA-STORE            PIC 9(3).
           05  SA-AMOUNT           PIC S9(5)V99
                                   SIGN IS LEADING SEPARATE.
       WORKING-STORAGE SECTION.
       01  WS-FLAGS.
           05  WS-MORE             PIC X VALUE "Y".
               88  NO-MORE         VALUE "N".
           05  WS-FIRST            PIC X VALUE "Y".
               88  FIRST-RECORD    VALUE "Y".
       01  WS-HOLD.
           05  WS-HOLD-REGION      PIC X(5).
           05  WS-HOLD-STORE       PIC 9(3).
       01  WS-SUMS.
           05  WS-STORE-SUM        PIC S9(7)V99 VALUE ZERO.
           05  WS-REGION-SUM       PIC S9(7)V99 VALUE ZERO.
           05  WS-GRAND-SUM        PIC S9(7)V99 VALUE ZERO.
           05  WS-STORE-RETURNS    PIC 9(3) VALUE ZERO.
           05  WS-REGION-STORES    PIC 9(3) VALUE ZERO.
       01  STORE-LINE.
           05  FILLER              PIC X(8) VALUE "  STORE ".
           05  SL-STORE            PIC ZZ9.
           05  SL-SUM              PIC Z,ZZZ,ZZ9.99-.
           05  FILLER              PIC X(9) VALUE " RETURNS ".
           05  SL-RETURNS          PIC Z9.
       01  REGION-LINE.
           05  FILLER              PIC X(7) VALUE "REGION ".
           05  RL-REGION           PIC X(5).
           05  RL-STORES           PIC ZZ9.
           05  FILLER              PIC X(9) VALUE " STORE(S)".
           05  RL-SUM              PIC Z,ZZZ,ZZ9.99CR.
       01  GRAND-LINE.
           05  FILLER              PIC X(10) VALUE "ALL SALES ".
           05  GL-SUM              PIC $$,$$$,$$9.99DB.
       PROCEDURE DIVISION.
       BEGIN-REPORT.
           OPEN INPUT SALES-FILE
           PERFORM GET-SALE
           PERFORM PROCESS-SALE UNTIL NO-MORE
           IF NOT FIRST-RECORD
               PERFORM REGION-BREAK
           END-IF
           MOVE WS-GRAND-SUM TO GL-SUM
           DISPLAY GRAND-LINE
           CLOSE SALES-FILE
           STOP RUN.
       GET-SALE.
           READ SALES-FILE
               AT END MOVE "N" TO WS-MORE
           END-READ.
       PROCESS-SALE.
           IF FIRST-RECORD
               MOVE "N" TO WS-FIRST
               MOVE SA-REGION TO WS-HOLD-REGION
               MOVE SA-STORE TO WS-HOLD-STORE
           END-IF
           IF SA-REGION NOT = WS-HOLD-REGION
               PERFORM REGION-BREAK
           ELSE
               IF SA-STORE NOT = WS-HOLD-STORE
                   PERFORM STORE-BREAK
               END-IF
           END-IF
           ADD SA-AMOUNT TO WS-STORE-SUM
           IF SA-AMOUNT < ZERO
               ADD 1 TO WS-STORE-RETURNS
           END-IF
           PERFORM GET-SALE.
       REGION-BREAK.
           PERFORM STORE-BREAK
           MOVE WS-HOLD-REGION TO RL-REGION
           MOVE WS-REGION-STORES TO RL-STORES
           MOVE WS-REGION-SUM TO RL-SUM
           DISPLAY REGION-LINE
           ADD WS-REGION-SUM TO WS-GRAND-SUM
           MOVE ZERO TO WS-REGION-SUM WS-REGION-STORES
           MOVE SA-REGION TO WS-HOLD-REGION.
       STORE-BREAK.
           MOVE WS-HOLD-STORE TO SL-STORE
           MOVE WS-STORE-SUM TO SL-SUM
           MOVE WS-STORE-RETURNS TO SL-RETURNS
           DISPLAY STORE-LINE
           ADD WS-STORE-SUM TO WS-REGION-SUM
           ADD 1 TO WS-REGION-STORES
           MOVE ZERO TO WS-STORE-SUM WS-STORE-RETURNS
           MOVE SA-STORE TO WS-HOLD-STORE.
