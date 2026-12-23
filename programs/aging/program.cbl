       IDENTIFICATION DIVISION.
       PROGRAM-ID. AGING.
      * AGED RECEIVABLES. FIRST LINE IS THE STATEMENT DATE, THE REST
      * ARE INVOICES. TERMS ARE NET 30.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INVOICES ASSIGN TO KEYBOARD
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  INVOICES.
       01  DATE-REC.
           05  DR-DATE             PIC 9(8).
       01  INVOICE-REC.
           05  IN-NUMBER           PIC 9(5).
           05  IN-DATE             PIC 9(8).
           05  IN-DATE-PARTS REDEFINES IN-DATE.
               10  IN-YEAR         PIC 9(4).
               10  IN-MONTH        PIC 99.
               10  IN-DAY          PIC 99.
           05  IN-AMOUNT           PIC 9(5)V99.
       WORKING-STORAGE SECTION.
       01  WS-EOF-SW               PIC X VALUE "N".
           88  AT-EOF              VALUE "Y".
       01  WS-TODAY                PIC 9(8) COMP.
       01  WS-DUE                  PIC 9(8) COMP.
       01  WS-DAYS-LATE            PIC S9(6) COMP.
       01  WS-WEEKDAY              PIC 9.
       01  WS-DUE-DATE             PIC 9(8).
       01  WS-CHARGE               PIC 9(5)V99.
       01  WS-MONTHS               PIC 9(3).
       01  WS-B                    PIC 9.
       01  DAY-NAMES               PIC X(21)
                                   VALUE "SUNMONTUEWEDTHUFRISAT".
       01  DAY-TABLE REDEFINES DAY-NAMES.
           05  DAY-NAME            PIC X(3) OCCURS 7 TIMES.
       01  BUCKET-NAMES.
           05  FILLER              PIC X(8) VALUE "CURRENT ".
           05  FILLER              PIC X(8) VALUE "1-30    ".
           05  FILLER              PIC X(8) VALUE "31-60   ".
           05  FILLER              PIC X(8) VALUE "OVER 60 ".
       01  BUCKET-NAME-TABLE REDEFINES BUCKET-NAMES.
           05  BUCKET-NAME         PIC X(8) OCCURS 4 TIMES.
       01  BUCKETS.
           05  BUCKET              PIC 9(7)V99 OCCURS 4 TIMES
                                   VALUE ZERO.
       01  ED-AMOUNT               PIC ZZZ,ZZ9.99.
       01  ED-CHARGE               PIC ZZ9.99.
       01  ED-DAYS                 PIC Z(4)9.
       01  ED-DATE                 PIC 9999/99/99.
       PROCEDURE DIVISION.
       MAIN-RTN.
           OPEN INPUT INVOICES
           READ INVOICES
               AT END
                   DISPLAY "NO STATEMENT DATE"
                   STOP RUN
           END-READ
           COMPUTE WS-TODAY = FUNCTION INTEGER-OF-DATE (DR-DATE)
           READ INVOICES AT END SET AT-EOF TO TRUE END-READ
           PERFORM UNTIL AT-EOF
               PERFORM AGE-INVOICE
               READ INVOICES AT END SET AT-EOF TO TRUE END-READ
           END-PERFORM
           CLOSE INVOICES
           PERFORM VARYING WS-B FROM 1 BY 1 UNTIL WS-B > 4
               MOVE BUCKET (WS-B) TO ED-AMOUNT
               DISPLAY BUCKET-NAME (WS-B) ED-AMOUNT
           END-PERFORM
           STOP RUN.
       AGE-INVOICE.
           IF IN-MONTH = 0 OR IN-MONTH > 12
               DISPLAY IN-NUMBER " BAD DATE"
           ELSE
               COMPUTE WS-DUE =
                   FUNCTION INTEGER-OF-DATE (IN-DATE) + 30
               MOVE FUNCTION DATE-OF-INTEGER (WS-DUE)
                   TO WS-DUE-DATE
               COMPUTE WS-WEEKDAY = FUNCTION MOD (WS-DUE 7) + 1
               COMPUTE WS-DAYS-LATE = WS-TODAY - WS-DUE
               PERFORM PUT-IN-BUCKET
               PERFORM PRINT-INVOICE
           END-IF.
       PUT-IN-BUCKET.
           MOVE ZERO TO WS-CHARGE
           EVALUATE WS-DAYS-LATE
               WHEN -999999 THRU 0
                   ADD IN-AMOUNT TO BUCKET (1)
               WHEN 1 THRU 30
                   ADD IN-AMOUNT TO BUCKET (2)
               WHEN 31 THRU 60
                   ADD IN-AMOUNT TO BUCKET (3)
               WHEN OTHER
                   ADD IN-AMOUNT TO BUCKET (4)
           END-EVALUATE
           IF WS-DAYS-LATE > 30
               DIVIDE WS-DAYS-LATE BY 30 GIVING WS-MONTHS
               COMPUTE WS-CHARGE ROUNDED =
                   IN-AMOUNT * 0.015 * WS-MONTHS
           END-IF.
       PRINT-INVOICE.
           MOVE WS-DUE-DATE TO ED-DATE
           MOVE IN-AMOUNT TO ED-AMOUNT
           MOVE WS-CHARGE TO ED-CHARGE
           IF WS-DAYS-LATE > 0
               MOVE WS-DAYS-LATE TO ED-DAYS
               DISPLAY IN-NUMBER " " DAY-NAME (WS-WEEKDAY) " "
                   ED-DATE ED-AMOUNT ED-DAYS " LATE" ED-CHARGE
           ELSE
               DISPLAY IN-NUMBER " " DAY-NAME (WS-WEEKDAY) " "
                   ED-DATE ED-AMOUNT
           END-IF.
