       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOAN.
      * PAY-DOWN SCHEDULE FOR FIXED PAYMENTS. ONE LOAN PER LINE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LOAN-FILE ASSIGN TO KEYBOARD
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  LOAN-FILE.
       01  LOAN-REC.
           05  LN-ID               PIC X(4).
           05  LN-PRINCIPAL        PIC 9(6)V99.
           05  LN-RATE             PIC 99V999.
           05  LN-PAYMENT          PIC 9(5)V99.
       WORKING-STORAGE SECTION.
       01  WS-EOF                  PIC X VALUE "N".
       01  WS-CALC                 USAGE COMP-3.
           05  WS-BALANCE          PIC S9(7)V99.
           05  WS-MONTH-RATE       PIC S9V9(6).
           05  WS-INTEREST         PIC S9(5)V99.
           05  WS-TOWARD           PIC S9(7)V99.
           05  WS-PAID             PIC S9(7)V99.
           05  WS-YEAR-INTEREST    PIC S9(7)V99.
           05  WS-ALL-INTEREST     PIC S9(7)V99.
       01  WS-MONTH                PIC 9(4) COMP.
       01  WS-YEAR                 PIC 9(4) COMP.
       01  WS-IN-YEAR              PIC 9(4) COMP.
       01  WS-STATE                PIC X.
           88  PAYING              VALUE "P".
           88  PAID-OFF            VALUE "D".
           88  HOPELESS            VALUE "H".
       01  ED-YEAR                 PIC Z9.
       01  ED-MONTH                PIC ZZ9.
       01  ED-MONEY-1              PIC Z,ZZZ,ZZ9.99.
       01  ED-MONEY-2              PIC Z,ZZZ,ZZ9.99.
       PROCEDURE DIVISION.
       0000-MAIN.
           OPEN INPUT LOAN-FILE
           PERFORM 0100-READ
           PERFORM 1000-ONE-LOAN THRU 1000-EXIT UNTIL WS-EOF = "Y"
           CLOSE LOAN-FILE
           STOP RUN.
       0100-READ.
           READ LOAN-FILE AT END MOVE "Y" TO WS-EOF END-READ.
       1000-ONE-LOAN.
           MOVE LN-PRINCIPAL TO WS-BALANCE
           COMPUTE WS-MONTH-RATE = LN-RATE / 1200
           MOVE ZERO TO WS-YEAR-INTEREST WS-ALL-INTEREST
                        WS-MONTH WS-YEAR
           SET PAYING TO TRUE
           DISPLAY "LOAN " LN-ID
           PERFORM 2000-ONE-MONTH UNTIL NOT PAYING
           IF HOPELESS
               DISPLAY "  NEVER PAID OFF"
           ELSE
               MOVE WS-MONTH TO ED-MONTH
               MOVE WS-PAID TO ED-MONEY-1
               MOVE WS-ALL-INTEREST TO ED-MONEY-2
               DISPLAY "  MONTHS " ED-MONTH " LAST " ED-MONEY-1
                   " INTEREST " ED-MONEY-2
           END-IF.
           PERFORM 0100-READ.
       1000-EXIT.
           EXIT.
       2000-ONE-MONTH.
           ADD 1 TO WS-MONTH
           COMPUTE WS-INTEREST ROUNDED = WS-BALANCE * WS-MONTH-RATE
           IF LN-PAYMENT <= WS-INTEREST
               SET HOPELESS TO TRUE
           ELSE
               PERFORM 2100-APPLY-PAYMENT
           END-IF.
       2100-APPLY-PAYMENT.
           IF WS-BALANCE + WS-INTEREST <= LN-PAYMENT
               COMPUTE WS-PAID = WS-BALANCE + WS-INTEREST
               SET PAID-OFF TO TRUE
           ELSE
               MOVE LN-PAYMENT TO WS-PAID
           END-IF
           COMPUTE WS-TOWARD = WS-PAID - WS-INTEREST
           SUBTRACT WS-TOWARD FROM WS-BALANCE
           ADD WS-INTEREST TO WS-YEAR-INTEREST WS-ALL-INTEREST
           DIVIDE WS-MONTH BY 12 GIVING WS-YEAR
               REMAINDER WS-IN-YEAR
           IF WS-IN-YEAR = 0 OR PAID-OFF
               IF WS-IN-YEAR NOT = 0
                   ADD 1 TO WS-YEAR
               END-IF
               MOVE WS-YEAR TO ED-YEAR
               MOVE WS-YEAR-INTEREST TO ED-MONEY-1
               MOVE WS-BALANCE TO ED-MONEY-2
               DISPLAY "  YEAR " ED-YEAR " INTEREST " ED-MONEY-1
                   " OWED " ED-MONEY-2
               MOVE ZERO TO WS-YEAR-INTEREST
           END-IF.
