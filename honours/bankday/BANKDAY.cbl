       IDENTIFICATION DIVISION.
       PROGRAM-ID. BANKDAY.
      * DAY-END POSTING. SEE THE MANUAL FOR THE RULES.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DAY-FILE ASSIGN TO KEYBOARD
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT SORT-WORK ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       FD  DAY-FILE.
       COPY DAYREC.
       SD  SORT-WORK.
       COPY TXNREC REPLACING ==:TAG:== BY ==SW==.
       WORKING-STORAGE SECTION.
       COPY TXNREC REPLACING ==:TAG:== BY ==WT==.
       COPY ACCTTAB.
       01  WS-SWITCHES.
           05  WS-EOF              PIC X VALUE "N".
               88  END-OF-DAY      VALUE "Y".
           05  WS-SORT-EOF         PIC X VALUE "N".
               88  END-OF-SORT     VALUE "Y".
           05  WS-FOUND            PIC X.
               88  FOUND           VALUE "Y".
       01  WS-TODAY                PIC 9(8).
       01  WS-WORK                 COMP-3.
           05  WS-AVAILABLE        PIC S9(9)V99.
           05  WS-INTEREST         PIC S9(7)V99.
           05  WS-TOTAL-DEBITS     PIC S9(9)V99 VALUE ZERO.
           05  WS-TOTAL-CREDITS    PIC S9(9)V99 VALUE ZERO.
           05  WS-TOTAL-FEES       PIC S9(5)V99 VALUE ZERO.
       01  WS-COUNTS.
           05  WS-REJECTS          PIC 9(3) VALUE ZERO.
           05  WS-HASH             PIC 9(6) VALUE ZERO.
           05  WS-HASH-WORK        PIC 9(9).
       01  WS-SRC                  PIC 99 COMP.
       01  WS-DST                  PIC 99 COMP.
       01  WS-WANTED               PIC X(4).
       01  WS-HIT                  PIC 99 COMP.
       01  WS-REASON               PIC X(12).
       01  JOURNAL-LINE.
           05  JL-SEQ              PIC 9(3).
           05  FILLER              PIC X VALUE SPACE.
           05  JL-ACCT             PIC X(4).
           05  FILLER              PIC X VALUE SPACE.
           05  JL-CODE             PIC XX.
           05  JL-AMOUNT           PIC ZZZ,ZZ9.99.
           05  JL-BALANCE          PIC Z,ZZZ,ZZ9.99-.
           05  FILLER              PIC X VALUE SPACE.
           05  JL-NOTE             PIC X(12).
       01  ACCOUNT-LINE.
           05  AL-ID               PIC X(4).
           05  FILLER              PIC X VALUE SPACE.
           05  AL-TYPE             PIC X.
           05  AL-DAYS             PIC ZZZ9.
           05  AL-INTEREST         PIC -(6)9.99.
           05  AL-BALANCE          PIC Z,ZZZ,ZZ9.99CR.
           05  AL-NSF              PIC BZ9.
       01  TOTAL-LINE.
           05  FILLER              PIC X(7) VALUE "DEBITS ".
           05  TL-DEBITS           PIC Z,ZZZ,ZZ9.99.
           05  FILLER              PIC X(9) VALUE " CREDITS ".
           05  TL-CREDITS          PIC Z,ZZZ,ZZ9.99.
           05  FILLER              PIC X(6) VALUE " FEES ".
           05  TL-FEES             PIC ZZ9.99.
       COPY INTPARM.
       PROCEDURE DIVISION.
       0000-MAIN SECTION.
       0000-START.
           SORT SORT-WORK
               ON ASCENDING KEY SW-ACCT
               ON ASCENDING KEY SW-CLASS
               ON ASCENDING KEY SW-SEQ
               INPUT PROCEDURE IS 1000-LOAD
               OUTPUT PROCEDURE IS 2000-POST
           PERFORM 3000-CLOSE-ACCOUNT VARYING AX FROM 1 BY 1
               UNTIL AX > ACCT-COUNT
           MOVE WS-TOTAL-DEBITS TO TL-DEBITS
           MOVE WS-TOTAL-CREDITS TO TL-CREDITS
           MOVE WS-TOTAL-FEES TO TL-FEES
           DISPLAY TOTAL-LINE
           DISPLAY "REJECTS " WS-REJECTS " HASH " WS-HASH
           STOP RUN.
       1000-LOAD SECTION.
       1000-START.
           OPEN INPUT DAY-FILE
           PERFORM 1900-READ
           PERFORM UNTIL END-OF-DAY
               EVALUATE DR-TYPE
                   WHEN "C"
                       MOVE DC-DATE TO WS-TODAY
                   WHEN "A"
                       PERFORM 1100-ADD-ACCOUNT
                   WHEN "H"
                       PERFORM 1200-ADD-HOLD
                   WHEN "T"
                       PERFORM 1300-RELEASE-TXN
               END-EVALUATE
               PERFORM 1900-READ
           END-PERFORM
           CLOSE DAY-FILE
           GO TO 1999-EXIT.
       1100-ADD-ACCOUNT.
           ADD 1 TO ACCT-COUNT
           SET AX TO ACCT-COUNT
           MOVE DA-ID TO AT-ID (AX)
           MOVE DA-TYPE TO AT-TYPE (AX)
           MOVE DA-BALANCE TO AT-BALANCE (AX)
           MOVE DA-RATE TO AT-RATE (AX)
           MOVE DA-SINCE TO AT-SINCE (AX)
           MOVE ZERO TO AT-HOLD (AX) AT-NSF (AX).
       1200-ADD-HOLD.
           MOVE DH-ACCT TO WS-WANTED
           PERFORM 8000-FIND
           IF FOUND
               ADD DH-AMOUNT TO AT-HOLD (WS-HIT)
           ELSE
               ADD 1 TO WS-REJECTS
           END-IF.
       1300-RELEASE-TXN.
           MOVE DT-SEQ TO SW-SEQ
           MOVE DT-ACCT TO SW-ACCT
           MOVE DT-CODE TO SW-CODE
           MOVE DT-AMOUNT TO SW-AMOUNT
           MOVE DT-TO TO SW-TO
           IF DT-CODE = "DP"
               MOVE 1 TO SW-CLASS
           ELSE
               MOVE 2 TO SW-CLASS
           END-IF
           RELEASE SW-RECORD.
       1900-READ.
           READ DAY-FILE
               AT END SET END-OF-DAY TO TRUE
           END-READ.
       1999-EXIT.
           EXIT.
       2000-POST SECTION.
       2000-START.
           RETURN SORT-WORK INTO WT-RECORD
               AT END SET END-OF-SORT TO TRUE
           END-RETURN
           PERFORM UNTIL END-OF-SORT
               PERFORM 2100-ONE-TXN
               RETURN SORT-WORK INTO WT-RECORD
                   AT END SET END-OF-SORT TO TRUE
               END-RETURN
           END-PERFORM
           GO TO 2999-EXIT.
       2100-ONE-TXN.
           MOVE SPACES TO WS-REASON
           MOVE WT-ACCT TO WS-WANTED
           PERFORM 8000-FIND
           IF NOT FOUND
               MOVE "NO ACCOUNT" TO WS-REASON
           ELSE
               MOVE WS-HIT TO WS-SRC
               EVALUATE WT-CODE ALSO AT-TYPE (WS-SRC)
                   WHEN "DP" ALSO ANY
                       PERFORM 2200-DEPOSIT
                   WHEN "WD" ALSO "L"
                   WHEN "XF" ALSO "L"
                       MOVE "LOAN" TO WS-REASON
                   WHEN "WD" ALSO ANY
                       PERFORM 2300-WITHDRAW
                   WHEN "XF" ALSO ANY
                       PERFORM 2400-TRANSFER
                   WHEN OTHER
                       MOVE "BAD CODE" TO WS-REASON
               END-EVALUATE
           END-IF
           IF WS-REASON NOT = SPACES AND NOT = "NSF"
               ADD 1 TO WS-REJECTS
           END-IF
           PERFORM 2900-JOURNAL.
       2200-DEPOSIT.
           ADD WT-AMOUNT TO AT-BALANCE (WS-SRC) WS-TOTAL-CREDITS.
       2300-WITHDRAW.
           PERFORM 2500-CHECK-FUNDS
           IF WS-REASON = SPACES
               SUBTRACT WT-AMOUNT FROM AT-BALANCE (WS-SRC)
               ADD WT-AMOUNT TO WS-TOTAL-DEBITS
           END-IF.
       2400-TRANSFER.
           MOVE WT-TO TO WS-WANTED
           PERFORM 8000-FIND
           IF NOT FOUND OR WS-HIT = WS-SRC
               MOVE "BAD TARGET" TO WS-REASON
           ELSE
               MOVE WS-HIT TO WS-DST
               PERFORM 2500-CHECK-FUNDS
               IF WS-REASON = SPACES
                   SUBTRACT WT-AMOUNT FROM AT-BALANCE (WS-SRC)
                   ADD WT-AMOUNT TO AT-BALANCE (WS-DST)
                   ADD WT-AMOUNT TO WS-TOTAL-DEBITS
                                    WS-TOTAL-CREDITS
               END-IF
           END-IF.
       2500-CHECK-FUNDS.
           COMPUTE WS-AVAILABLE =
               AT-BALANCE (WS-SRC) - AT-HOLD (WS-SRC)
           IF AT-CHECKING (WS-SRC)
               ADD 200 TO WS-AVAILABLE
           END-IF
           IF WT-AMOUNT > WS-AVAILABLE
               MOVE "NSF" TO WS-REASON
               ADD 1 TO AT-NSF (WS-SRC)
               IF AT-NSF (WS-SRC) > 1
                       AND AT-BALANCE (WS-SRC) < 1000
                   SUBTRACT 25 FROM AT-BALANCE (WS-SRC)
                   ADD 25 TO WS-TOTAL-FEES
               END-IF
           END-IF.
       2900-JOURNAL.
           MOVE WT-SEQ TO JL-SEQ
           MOVE WT-ACCT TO JL-ACCT
           MOVE WT-CODE TO JL-CODE
           MOVE WT-AMOUNT TO JL-AMOUNT
           MOVE WS-REASON TO JL-NOTE
           IF WS-REASON = "NO ACCOUNT"
               MOVE ZERO TO JL-BALANCE
           ELSE
               MOVE AT-BALANCE (WS-SRC) TO JL-BALANCE
           END-IF
           DISPLAY JOURNAL-LINE
           COMPUTE WS-HASH-WORK =
               WS-HASH * 7 + WT-AMOUNT-DIGITS + WT-SEQ
           MOVE WS-HASH-WORK TO WS-HASH.
       2999-EXIT.
           EXIT.
       3000-CLOSING SECTION.
       3000-CLOSE-ACCOUNT.
           MOVE AT-TYPE (AX) TO IP-TYPE
           MOVE AT-BALANCE (AX) TO IP-BALANCE
           MOVE AT-RATE (AX) TO IP-RATE
           MOVE AT-SINCE (AX) TO IP-FROM
           MOVE WS-TODAY TO IP-TO
           CALL "INTCALC" USING INT-PARM
           MOVE IP-INTEREST TO WS-INTEREST
           ADD WS-INTEREST TO AT-BALANCE (AX)
           MOVE AT-ID (AX) TO AL-ID
           MOVE AT-TYPE (AX) TO AL-TYPE
           MOVE IP-DAYS TO AL-DAYS
           MOVE WS-INTEREST TO AL-INTEREST
           MOVE AT-BALANCE (AX) TO AL-BALANCE
           MOVE AT-NSF (AX) TO AL-NSF
           DISPLAY ACCOUNT-LINE.
       8000-LOOKUP SECTION.
       8000-FIND.
           MOVE "N" TO WS-FOUND
           SET AX TO 1
           SEARCH AT-ENTRY
               AT END CONTINUE
               WHEN AT-ID (AX) = WS-WANTED
                   SET FOUND TO TRUE
                   SET WS-HIT TO AX
           END-SEARCH.
