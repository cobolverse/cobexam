       IDENTIFICATION DIVISION.
       PROGRAM-ID. POSTING.
      * POSTS DEPOSITS AND WITHDRAWALS TO THREE ACCOUNTS THROUGH A
      * CALLED SUBPROGRAM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ENTRIES ASSIGN TO KEYBOARD
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  ENTRIES.
       01  ENTRY-REC.
           05  EN-ACCOUNT          PIC 9.
           05  EN-KIND             PIC X.
           05  EN-AMOUNT           PIC 9(5)V99.
       WORKING-STORAGE SECTION.
       01  WS-EOF                  PIC X VALUE "N".
       01  ACCOUNTS.
           05  ACCOUNT OCCURS 3 TIMES.
               10  AC-BALANCE      PIC S9(6)V99 COMP-3 VALUE 100.
               10  AC-ENTRIES      PIC 9(3) VALUE ZERO.
       01  WS-AMOUNT               PIC S9(5)V99.
       01  WS-RESULT               PIC X(9).
       01  WS-N                    PIC 9.
       01  ED-BALANCE              PIC ----,--9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT ENTRIES
           READ ENTRIES AT END MOVE "Y" TO WS-EOF END-READ
           PERFORM UNTIL WS-EOF = "Y"
               PERFORM POST-ENTRY
               READ ENTRIES AT END MOVE "Y" TO WS-EOF END-READ
           END-PERFORM
           CLOSE ENTRIES
           PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 3
               MOVE AC-BALANCE (WS-N) TO ED-BALANCE
               DISPLAY "ACCOUNT " WS-N ED-BALANCE
                   " ENTRIES " AC-ENTRIES (WS-N)
           END-PERFORM
           STOP RUN.
       POST-ENTRY.
           IF EN-ACCOUNT < 1 OR EN-ACCOUNT > 3
               DISPLAY "NO ACCOUNT " EN-ACCOUNT
           ELSE
               MOVE EN-AMOUNT TO WS-AMOUNT
               IF EN-KIND = "W"
                   MULTIPLY -1 BY WS-AMOUNT
               END-IF
               MOVE SPACES TO WS-RESULT
               CALL "POSTER" USING BY REFERENCE ACCOUNT (EN-ACCOUNT)
                   BY CONTENT WS-AMOUNT
                   BY REFERENCE WS-RESULT
               MOVE WS-AMOUNT TO ED-BALANCE
               DISPLAY EN-ACCOUNT " " EN-KIND ED-BALANCE " "
                   WS-RESULT
           END-IF.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. POSTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *    COUNTS ACCEPTED POSTINGS ON ALL ACCOUNTS.
       77  WS-SINCE-FEE            PIC 9 VALUE 0.
       77  WS-NEW-BALANCE          PIC S9(6)V99 COMP-3.
       LINKAGE SECTION.
       01  LK-ACCOUNT.
           05  LK-BALANCE          PIC S9(6)V99 COMP-3.
           05  LK-ENTRIES          PIC 9(3).
       01  LK-AMOUNT               PIC S9(5)V99.
       01  LK-RESULT               PIC X(9).
       PROCEDURE DIVISION USING LK-ACCOUNT LK-AMOUNT LK-RESULT.
       POST-IT.
           ADD LK-BALANCE LK-AMOUNT GIVING WS-NEW-BALANCE
           IF WS-NEW-BALANCE < -50
               MOVE "REFUSED" TO LK-RESULT
               GOBACK
           END-IF
           ADD 1 TO LK-ENTRIES
           ADD 1 TO WS-SINCE-FEE
           MOVE "OK" TO LK-RESULT
           IF WS-SINCE-FEE = 4
               SUBTRACT 1.25 FROM WS-NEW-BALANCE
               MOVE ZERO TO WS-SINCE-FEE
               MOVE "OK + FEE" TO LK-RESULT
           END-IF
           IF WS-NEW-BALANCE < ZERO
               MOVE "OVERDRAWN" TO LK-RESULT
           END-IF
           MOVE WS-NEW-BALANCE TO LK-BALANCE
      *    THE AMOUNT IS SCRATCH SPACE FROM HERE ON.
           MOVE ZERO TO LK-AMOUNT
           GOBACK.
       END PROGRAM POSTER.
       END PROGRAM POSTING.
