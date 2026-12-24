       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAYRUN.
      * WEEKLY PAY, BY DEPARTMENT. SEE THE MANUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PAY-FILE ASSIGN TO KEYBOARD
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PAY-FILE.
       COPY PAYREC.
       WORKING-STORAGE SECTION.
       01  WS-SWITCHES.
           05  WS-EOF              PIC X VALUE "N".
               88  END-OF-PAY      VALUE "Y".
           05  WS-ACTIVE           PIC X VALUE "N".
               88  EMPLOYEE-OPEN   VALUE "Y".
               88  NO-EMPLOYEE     VALUE "N".
       COPY EMPLOYEE.
       COPY TAXPARM.
       01  WS-DAY                  PIC 9.
       01  WS-SLOT                 PIC 9.
       01  WS-HOURS                COMP-3.
           05  WS-REGULAR          PIC S9(3)V9.
           05  WS-OVERTIME         PIC S9(3)V9.
           05  WS-DOUBLE           PIC S9(3)V9.
           05  WS-EXTRA            PIC S9(3)V9.
       01  WS-MONEY                COMP-3.
           05  WS-GROSS            PIC S9(5)V99.
           05  WS-PENSION          PIC S9(5)V99.
           05  WS-ROOM             PIC S9(7)V99.
           05  WS-DISPOSABLE       PIC S9(5)V99.
           05  WS-LIMIT            PIC S9(5)V99.
           05  WS-TAKE             PIC S9(5)V99.
           05  WS-TAKEN            PIC S9(5)V99.
           05  WS-NET              PIC S9(5)V99.
       01  WS-TOTALS               COMP-3.
           05  WS-DEPT-GROSS       PIC S9(6)V99 VALUE ZERO.
           05  WS-DEPT-NET         PIC S9(6)V99 VALUE ZERO.
           05  WS-DEPT-HEADS       PIC 9(3) VALUE ZERO.
           05  WS-ALL-GROSS        PIC S9(7)V99 VALUE ZERO.
           05  WS-ALL-NET          PIC S9(7)V99 VALUE ZERO.
           05  WS-ALL-HEADS        PIC 9(3) VALUE ZERO.
       01  WS-LAST-DEPT            PIC XX VALUE SPACES.
       01  WS-ORPHANS              PIC 9(3) VALUE ZERO.
       01  WS-LAST-NAME            PIC X(12).
       01  WS-FIRST-NAME           PIC X(12).
       01  WS-PTR                  PIC 99.
       01  PAY-LINE.
           05  PL-ID               PIC X(4).
           05  FILLER              PIC X VALUE SPACE.
           05  PL-NAME             PIC X(14).
           05  PL-REGULAR          PIC ZZ9.9.
           05  PL-OVERTIME         PIC ZZ9.9.
           05  PL-DOUBLE           PIC ZZ9.9.
           05  PL-GROSS            PIC ZZ,ZZ9.99.
           05  PL-PENSION          PIC ZZZ9.99.
           05  PL-TAX              PIC ZZZZ9.99.
           05  PL-TAKEN            PIC ZZZ9.99.
           05  FILLER              PIC X VALUE SPACE.
           05  PL-NET              PIC $**,**9.99.
           05  PL-FLAG             PIC X(2).
       01  ORDER-LINE.
           05  FILLER              PIC X(11) VALUE "     ORDER ".
           05  OL-PRIORITY         PIC 9.
           05  FILLER              PIC X VALUE SPACE.
           05  OL-KIND             PIC X.
           05  OL-AMOUNT           PIC ZZZ9.99.
           05  OL-TAKEN            PIC ZZZ9.99.
       01  SUM-LINE.
           05  SL-LABEL            PIC X(5).
           05  SL-DEPT             PIC X(3).
           05  SL-HEADS            PIC ZZ9.
           05  SL-GROSS            PIC Z,ZZZ,ZZ9.99.
           05  SL-NET              PIC Z,ZZZ,ZZ9.99.
       PROCEDURE DIVISION.
       MAIN-LINE.
           OPEN INPUT PAY-FILE
           PERFORM READ-PAY
           PERFORM UNTIL END-OF-PAY
               EVALUATE TRUE
                   WHEN PR-IS-EMPLOYEE
                       PERFORM CLOSE-EMPLOYEE
                       PERFORM OPEN-EMPLOYEE
                   WHEN NO-EMPLOYEE
                       ADD 1 TO WS-ORPHANS
                   WHEN PR-ID NOT = EM-ID
                       ADD 1 TO WS-ORPHANS
                   WHEN PR-IS-TIME
                       PERFORM ADD-TIME
                   WHEN PR-IS-ORDER
                       PERFORM ADD-ORDER
               END-EVALUATE
               PERFORM READ-PAY
           END-PERFORM
           PERFORM CLOSE-EMPLOYEE
           PERFORM CLOSE-DEPARTMENT
           CLOSE PAY-FILE
           MOVE "TOTAL" TO SL-LABEL
           MOVE SPACES TO SL-DEPT
           MOVE WS-ALL-HEADS TO SL-HEADS
           MOVE WS-ALL-GROSS TO SL-GROSS
           MOVE WS-ALL-NET TO SL-NET
           DISPLAY SUM-LINE
           DISPLAY "ORPHANS " WS-ORPHANS
           STOP RUN.
       READ-PAY.
           READ PAY-FILE
               AT END SET END-OF-PAY TO TRUE
           END-READ.
       OPEN-EMPLOYEE.
           IF PE-DEPT NOT = WS-LAST-DEPT
               PERFORM CLOSE-DEPARTMENT
               MOVE PE-DEPT TO WS-LAST-DEPT
           END-IF
           INITIALIZE EMPLOYEE
           MOVE PR-ID TO EM-ID
           MOVE PE-RATE TO EM-RATE
           MOVE PE-STATUS TO EM-STATUS
           MOVE PE-ALLOWANCES TO EM-ALLOWANCES
           MOVE PE-YEAR-TO-DATE TO EM-YEAR-TO-DATE
           PERFORM SET-NAME
           SET EMPLOYEE-OPEN TO TRUE.
       SET-NAME.
      *    "LAST,FIRST" IS PRINTED "F. LAST".
           MOVE SPACES TO WS-LAST-NAME WS-FIRST-NAME
           UNSTRING PE-NAME DELIMITED BY ","
               INTO WS-LAST-NAME WS-FIRST-NAME
           END-UNSTRING
           MOVE 1 TO WS-PTR
           IF WS-FIRST-NAME NOT = SPACES
               STRING WS-FIRST-NAME (1:1) ". " DELIMITED BY SIZE
                   INTO EM-NAME WITH POINTER WS-PTR
               END-STRING
           END-IF
           STRING WS-LAST-NAME DELIMITED BY SPACE
               INTO EM-NAME WITH POINTER WS-PTR
           END-STRING.
       ADD-TIME.
           IF PT-DAY < 1 OR PT-DAY > 7
               ADD 1 TO WS-ORPHANS
           ELSE
               EVALUATE PT-CODE
                   WHEN "W"
                       ADD PT-HOURS TO EM-WORKED (PT-DAY)
                   WHEN "V"
                       ADD PT-HOURS TO EM-LEAVE
                   WHEN OTHER
                       ADD 1 TO WS-ORPHANS
               END-EVALUATE
           END-IF.
       ADD-ORDER.
      *    FOUR AT MOST, KEPT IN ORDER OF PRIORITY.
           IF EM-ORDER-COUNT = 4
               ADD 1 TO WS-ORPHANS
           ELSE
               ADD 1 TO EM-ORDER-COUNT
               MOVE EM-ORDER-COUNT TO WS-SLOT
               PERFORM UNTIL WS-SLOT = 1
                   IF EO-PRIORITY (WS-SLOT - 1) <= PO-PRIORITY
                       EXIT PERFORM
                   END-IF
                   MOVE EM-ORDER (WS-SLOT - 1) TO EM-ORDER (WS-SLOT)
                   SUBTRACT 1 FROM WS-SLOT
               END-PERFORM
               MOVE PO-PRIORITY TO EO-PRIORITY (WS-SLOT)
               MOVE PO-KIND TO EO-KIND (WS-SLOT)
               MOVE PO-AMOUNT TO EO-AMOUNT (WS-SLOT)
           END-IF.
       CLOSE-EMPLOYEE.
           IF EMPLOYEE-OPEN
               PERFORM SPLIT-HOURS
               PERFORM WORK-OUT-PAY
               PERFORM PRINT-EMPLOYEE
               SET NO-EMPLOYEE TO TRUE
           END-IF.
       SPLIT-HOURS.
      *    BY THE DAY FIRST, THEN BY THE WEEK. AN HOUR COUNTS ONCE.
           MOVE ZERO TO WS-REGULAR WS-OVERTIME WS-DOUBLE
           PERFORM VARYING WS-DAY FROM 1 BY 1 UNTIL WS-DAY > 7
               EVALUATE TRUE
                   WHEN WS-DAY = 7
                       ADD EM-WORKED (WS-DAY) TO WS-DOUBLE
                   WHEN EM-WORKED (WS-DAY) > 12
                       ADD 8 TO WS-REGULAR
                       ADD 4 TO WS-OVERTIME
                       COMPUTE WS-DOUBLE = WS-DOUBLE
                           + EM-WORKED (WS-DAY) - 12
                   WHEN EM-WORKED (WS-DAY) > 8
                       ADD 8 TO WS-REGULAR
                       COMPUTE WS-OVERTIME = WS-OVERTIME
                           + EM-WORKED (WS-DAY) - 8
                   WHEN OTHER
                       ADD EM-WORKED (WS-DAY) TO WS-REGULAR
               END-EVALUATE
           END-PERFORM
           IF WS-REGULAR > 40
               COMPUTE WS-EXTRA = WS-REGULAR - 40
               ADD WS-EXTRA TO WS-OVERTIME
               MOVE 40 TO WS-REGULAR
           END-IF
           ADD EM-LEAVE TO WS-REGULAR.
       WORK-OUT-PAY.
           COMPUTE WS-GROSS ROUNDED = EM-RATE *
               (WS-REGULAR + 1.5 * WS-OVERTIME + 2 * WS-DOUBLE)
      *    PENSION: 6% UNTIL THE YEAR'S PAY REACHES 60,000.
           COMPUTE WS-ROOM = 60000 - EM-YEAR-TO-DATE
           IF WS-ROOM < 0
               MOVE ZERO TO WS-ROOM
           END-IF
           IF WS-GROSS < WS-ROOM
               MOVE WS-GROSS TO WS-ROOM
           END-IF
           COMPUTE WS-PENSION ROUNDED = WS-ROOM * 0.06
           COMPUTE TP-TAXABLE = WS-GROSS - WS-PENSION
           MOVE EM-STATUS TO TP-STATUS
           MOVE EM-ALLOWANCES TO TP-ALLOWANCES
           CALL "TAXCALC" USING TAX-PARM
           COMPUTE WS-DISPOSABLE = WS-GROSS - WS-PENSION - TP-TAX
           PERFORM TAKE-ORDERS
           COMPUTE WS-NET = WS-DISPOSABLE - WS-TAKEN.
       TAKE-ORDERS.
      *    COURT ORDERS: A QUARTER OF WHAT IS LEFT, AT MOST.
           MOVE ZERO TO WS-TAKEN
           COMPUTE WS-LIMIT = WS-DISPOSABLE / 4
           PERFORM VARYING WS-SLOT FROM 1 BY 1
                   UNTIL WS-SLOT > EM-ORDER-COUNT
               IF EO-KIND (WS-SLOT) = "P"
                   COMPUTE WS-TAKE ROUNDED =
                       WS-DISPOSABLE * EO-AMOUNT (WS-SLOT) / 100
               ELSE
                   MOVE EO-AMOUNT (WS-SLOT) TO WS-TAKE
               END-IF
               IF WS-TAKEN + WS-TAKE > WS-LIMIT
                   COMPUTE WS-TAKE = WS-LIMIT - WS-TAKEN
               END-IF
               MOVE WS-TAKE TO EO-TAKEN (WS-SLOT)
               ADD WS-TAKE TO WS-TAKEN
           END-PERFORM.
       PRINT-EMPLOYEE.
           MOVE EM-ID TO PL-ID
           MOVE EM-NAME TO PL-NAME
           MOVE WS-REGULAR TO PL-REGULAR
           MOVE WS-OVERTIME TO PL-OVERTIME
           MOVE WS-DOUBLE TO PL-DOUBLE
           MOVE WS-GROSS TO PL-GROSS
           MOVE WS-PENSION TO PL-PENSION
           MOVE TP-TAX TO PL-TAX
           MOVE WS-TAKEN TO PL-TAKEN
           MOVE WS-NET TO PL-NET
           MOVE SPACES TO PL-FLAG
           IF WS-TAKEN = WS-LIMIT AND EM-ORDER-COUNT > 0
               MOVE " L" TO PL-FLAG
           END-IF
           DISPLAY PAY-LINE
           PERFORM VARYING WS-SLOT FROM 1 BY 1
                   UNTIL WS-SLOT > EM-ORDER-COUNT
               MOVE EO-PRIORITY (WS-SLOT) TO OL-PRIORITY
               MOVE EO-KIND (WS-SLOT) TO OL-KIND
               MOVE EO-AMOUNT (WS-SLOT) TO OL-AMOUNT
               MOVE EO-TAKEN (WS-SLOT) TO OL-TAKEN
               DISPLAY ORDER-LINE
           END-PERFORM
           ADD 1 TO WS-DEPT-HEADS
           ADD WS-GROSS TO WS-DEPT-GROSS
           ADD WS-NET TO WS-DEPT-NET.
       CLOSE-DEPARTMENT.
           IF WS-DEPT-HEADS > 0
               MOVE "DEPT " TO SL-LABEL
               MOVE WS-LAST-DEPT TO SL-DEPT
               MOVE WS-DEPT-HEADS TO SL-HEADS
               MOVE WS-DEPT-GROSS TO SL-GROSS
               MOVE WS-DEPT-NET TO SL-NET
               DISPLAY SUM-LINE
               ADD WS-DEPT-HEADS TO WS-ALL-HEADS
               ADD WS-DEPT-GROSS TO WS-ALL-GROSS
               ADD WS-DEPT-NET TO WS-ALL-NET
               MOVE ZERO TO WS-DEPT-HEADS WS-DEPT-GROSS WS-DEPT-NET
           END-IF.
