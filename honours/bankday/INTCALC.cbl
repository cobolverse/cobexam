       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTCALC.
      * INTEREST FOR ONE ACCOUNT. SAVINGS EARN, LOANS OWE, CHECKING
      * NEITHER. LOANS COUNT 30-DAY MONTHS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-DATE.
           05  WS-YEAR             PIC 9(4).
           05  WS-MONTH            PIC 99.
           05  WS-DAY              PIC 99.
       01  WS-DATE-2 REDEFINES WS-DATE PIC 9(8).
       01  WS-DAY-NO               PIC S9(7) COMP.
       01  WS-FROM-NO              PIC S9(7) COMP.
       01  WS-TO-NO                PIC S9(7) COMP.
       01  WS-Y                    PIC S9(5) COMP.
       01  WS-M                    PIC S9(3) COMP.
       01  WS-Q                    PIC S9(5) COMP.
       01  WS-SUM                  PIC S9(7) COMP.
       01  WS-TIER-1               PIC S9(7)V99 COMP-3.
       01  WS-TIER-2               PIC S9(7)V99 COMP-3.
       01  WS-YEAR-AMOUNT          PIC S9(7)V9(4) COMP-3.
       LINKAGE SECTION.
       COPY INTPARM.
       PROCEDURE DIVISION USING INT-PARM.
       CALCULATE.
           MOVE ZERO TO IP-INTEREST IP-DAYS
           IF IP-TYPE = "C"
               GOBACK
           END-IF
           MOVE IP-FROM TO WS-DATE-2
           PERFORM DAY-NUMBER
           MOVE WS-DAY-NO TO WS-FROM-NO
           MOVE IP-TO TO WS-DATE-2
           PERFORM DAY-NUMBER
           MOVE WS-DAY-NO TO WS-TO-NO
           IF WS-TO-NO > WS-FROM-NO
               COMPUTE IP-DAYS = WS-TO-NO - WS-FROM-NO
           END-IF
           EVALUATE TRUE
               WHEN IP-TYPE = "L"
                   COMPUTE IP-INTEREST ROUNDED =
                       IP-BALANCE * IP-RATE * IP-DAYS / 36000
               WHEN IP-BALANCE > 0
                   PERFORM SAVINGS-INTEREST
           END-EVALUATE
           GOBACK.
       SAVINGS-INTEREST.
      *    HALF A POINT MORE ON WHATEVER IS OVER 5,000.
           IF IP-BALANCE > 5000
               MOVE 5000 TO WS-TIER-1
               COMPUTE WS-TIER-2 = IP-BALANCE - 5000
           ELSE
               MOVE IP-BALANCE TO WS-TIER-1
               MOVE ZERO TO WS-TIER-2
           END-IF
           COMPUTE WS-YEAR-AMOUNT =
               (WS-TIER-1 * IP-RATE
                + WS-TIER-2 * (IP-RATE + 0.5)) / 100
           COMPUTE IP-INTEREST ROUNDED =
               WS-YEAR-AMOUNT * IP-DAYS / 365.
       DAY-NUMBER.
           IF IP-TYPE = "L"
               IF WS-DAY = 31
                   MOVE 30 TO WS-DAY
               END-IF
               COMPUTE WS-DAY-NO =
                   WS-YEAR * 360 + WS-MONTH * 30 + WS-DAY
           ELSE
               PERFORM ACTUAL-DAY-NUMBER
           END-IF.
       ACTUAL-DAY-NUMBER.
      *    MARCH IS MONTH 0, SO THE LEAP DAY COMES LAST.
           MOVE WS-YEAR TO WS-Y
           COMPUTE WS-M = WS-MONTH - 3
           IF WS-M < 0
               ADD 12 TO WS-M
               SUBTRACT 1 FROM WS-Y
           END-IF
           COMPUTE WS-DAY-NO = WS-Y * 365 + WS-DAY
           DIVIDE WS-Y BY 4 GIVING WS-Q
           ADD WS-Q TO WS-DAY-NO
           DIVIDE WS-Y BY 100 GIVING WS-Q
           SUBTRACT WS-Q FROM WS-DAY-NO
           DIVIDE WS-Y BY 400 GIVING WS-Q
           ADD WS-Q TO WS-DAY-NO
           COMPUTE WS-SUM = WS-M * 153 + 2
           DIVIDE WS-SUM BY 5 GIVING WS-Q
           ADD WS-Q TO WS-DAY-NO.
