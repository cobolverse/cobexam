       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAYROLL.
      * WEEKLY PAY REGISTER. ONE TIME CARD PER LINE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TIME-CARDS ASSIGN TO KEYBOARD
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TIME-CARDS.
       01  TIME-CARD.
           05  TC-EMP-NO           PIC 9(4).
           05  TC-NAME             PIC X(12).
           05  TC-HOURS            PIC 99V9.
           05  TC-RATE             PIC 99V99.
           05  TC-STATUS           PIC X.
               88  TC-EXEMPT       VALUE "E".
       WORKING-STORAGE SECTION.
       01  WS-SWITCHES.
           05  WS-EOF              PIC X VALUE "N".
               88  END-OF-CARDS    VALUE "Y".
       01  WS-AMOUNTS              COMP-3.
           05  WS-BASE-PAY         PIC S9(5)V99.
           05  WS-OT-HOURS         PIC S99V9.
           05  WS-OT-PAY           PIC S9(5)V99.
           05  WS-GROSS            PIC S9(5)V99.
           05  WS-TAX              PIC S9(5)V99.
           05  WS-NET              PIC S9(5)V99.
       01  WS-TOTALS               COMP-3.
           05  WS-TOT-GROSS        PIC S9(7)V99 VALUE ZERO.
           05  WS-TOT-TAX          PIC S9(7)V99 VALUE ZERO.
           05  WS-TOT-NET          PIC S9(7)V99 VALUE ZERO.
       01  WS-CARD-COUNT           PIC 9(3) VALUE ZERO.
       01  PAY-LINE.
           05  PL-EMP-NO           PIC 9(4).
           05  FILLER              PIC X VALUE SPACE.
           05  PL-NAME             PIC X(12).
           05  FILLER              PIC X VALUE SPACE.
           05  PL-GROSS            PIC ZZ,ZZ9.99.
           05  FILLER              PIC X VALUE SPACE.
           05  PL-TAX              PIC ZZ,ZZ9.99.
           05  FILLER              PIC X VALUE SPACE.
           05  PL-NET              PIC ZZ,ZZ9.99.
           05  PL-FLAG             PIC X(3).
       01  TOTAL-LINE.
           05  FILLER              PIC X(7) VALUE "TOTALS ".
           05  TL-COUNT            PIC ZZ9.
           05  FILLER              PIC X VALUE SPACE.
           05  TL-GROSS            PIC $$,$$$,$$9.99.
           05  FILLER              PIC X VALUE SPACE.
           05  TL-TAX              PIC $$,$$$,$$9.99.
           05  FILLER              PIC X VALUE SPACE.
           05  TL-NET              PIC $$,$$$,$$9.99.
       PROCEDURE DIVISION.
       MAIN-LINE.
           OPEN INPUT TIME-CARDS
           PERFORM READ-CARD
           PERFORM UNTIL END-OF-CARDS
               PERFORM PAY-EMPLOYEE
               PERFORM READ-CARD
           END-PERFORM
           CLOSE TIME-CARDS
           MOVE WS-CARD-COUNT TO TL-COUNT
           MOVE WS-TOT-GROSS TO TL-GROSS
           MOVE WS-TOT-TAX TO TL-TAX
           MOVE WS-TOT-NET TO TL-NET
           DISPLAY TOTAL-LINE
           STOP RUN.
       READ-CARD.
           READ TIME-CARDS
               AT END SET END-OF-CARDS TO TRUE
           END-READ.
       PAY-EMPLOYEE.
           ADD 1 TO WS-CARD-COUNT
           MOVE ZERO TO WS-OT-HOURS WS-OT-PAY
           MOVE SPACES TO PL-FLAG
           IF TC-HOURS > 40 AND NOT TC-EXEMPT
               COMPUTE WS-OT-HOURS = TC-HOURS - 40
               COMPUTE WS-BASE-PAY ROUNDED = 40 * TC-RATE
               COMPUTE WS-OT-PAY ROUNDED =
                   WS-OT-HOURS * TC-RATE * 1.5
               MOVE " OT" TO PL-FLAG
           ELSE
               COMPUTE WS-BASE-PAY ROUNDED = TC-HOURS * TC-RATE
           END-IF
           ADD WS-BASE-PAY WS-OT-PAY GIVING WS-GROSS
           PERFORM FIGURE-TAX
           SUBTRACT WS-TAX FROM WS-GROSS GIVING WS-NET
           ADD WS-GROSS TO WS-TOT-GROSS
           ADD WS-TAX TO WS-TOT-TAX
           ADD WS-NET TO WS-TOT-NET
           MOVE TC-EMP-NO TO PL-EMP-NO
           MOVE TC-NAME TO PL-NAME
           MOVE WS-GROSS TO PL-GROSS
           MOVE WS-TAX TO PL-TAX
           MOVE WS-NET TO PL-NET
           DISPLAY PAY-LINE.
       FIGURE-TAX.
           EVALUATE TRUE
               WHEN WS-GROSS <= 500
                   COMPUTE WS-TAX = WS-GROSS * 0.10
               WHEN WS-GROSS <= 1500
                   COMPUTE WS-TAX = 50 + (WS-GROSS - 500) * 0.15
               WHEN OTHER
                   COMPUTE WS-TAX = 200 + (WS-GROSS - 1500) * 0.25
           END-EVALUATE.
