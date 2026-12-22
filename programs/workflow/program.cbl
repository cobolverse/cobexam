       IDENTIFICATION DIVISION.
       PROGRAM-ID. WORKFLOW.
      * ORDER LIFE CYCLE, 1974 STYLE. EACH LINE IS AN ORDER AND ITS
      * EVENTS: P PAY, K PICK, S SHIP, R RETURN, C CANCEL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ORDERS ASSIGN TO KEYBOARD
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  ORDERS.
       01  ORDER-REC.
           05  OR-ID               PIC X(4).
           05  OR-EVENTS           PIC X(12).
           05  OR-EVENT REDEFINES OR-EVENTS
                                   PIC X OCCURS 12 TIMES.
       WORKING-STORAGE SECTION.
       77  STATE-NO                PIC 9 COMP.
       77  SUB                     PIC 99 COMP.
       77  ILLEGAL                 PIC 99.
       77  REFUNDS                 PIC 9(3) VALUE 0.
       77  SHIPMENTS               PIC 9(3) VALUE 0.
       77  TRAIL-PTR               PIC 99.
       77  TRAIL                   PIC X(12).
       01  STATE-NAMES.
           05  FILLER              PIC X(9) VALUE "NEW".
           05  FILLER              PIC X(9) VALUE "PAID".
           05  FILLER              PIC X(9) VALUE "PICKED".
           05  FILLER              PIC X(9) VALUE "SHIPPED".
           05  FILLER              PIC X(9) VALUE "CANCELLED".
       01  STATE-TABLE REDEFINES STATE-NAMES.
           05  STATE-NAME          PIC X(9) OCCURS 5 TIMES.
       PROCEDURE DIVISION.
       START-UP.
           OPEN INPUT ORDERS.
       NEXT-ORDER.
           READ ORDERS AT END GO TO WRAP-UP.
           MOVE 1 TO STATE-NO TRAIL-PTR.
           MOVE 0 TO SUB ILLEGAL.
           MOVE SPACES TO TRAIL.
       NEXT-EVENT.
           ADD 1 TO SUB.
           IF SUB > 12 GO TO ORDER-DONE.
           IF OR-EVENT (SUB) = SPACE GO TO ORDER-DONE.
           GO TO IN-NEW IN-PAID IN-PICKED IN-SHIPPED IN-CANCELLED
               DEPENDING ON STATE-NO.
       IN-NEW.
           IF OR-EVENT (SUB) = "P" MOVE 2 TO STATE-NO
               GO TO LEGAL.
           IF OR-EVENT (SUB) = "C" MOVE 5 TO STATE-NO
               GO TO LEGAL.
           GO TO NOT-LEGAL.
       IN-PAID.
           IF OR-EVENT (SUB) = "K" MOVE 3 TO STATE-NO
               GO TO LEGAL.
           IF OR-EVENT (SUB) NOT = "C" GO TO NOT-LEGAL.
           ADD 1 TO REFUNDS.
           MOVE 5 TO STATE-NO.
           GO TO LEGAL.
       IN-PICKED.
           IF OR-EVENT (SUB) = "S" ADD 1 TO SHIPMENTS
               MOVE 4 TO STATE-NO
               GO TO LEGAL.
      *    CANCELLING A PICKED ORDER PUTS IT BACK TO PAID.
           IF OR-EVENT (SUB) = "C" MOVE 2 TO STATE-NO
               GO TO LEGAL.
           GO TO NOT-LEGAL.
       IN-SHIPPED.
           IF OR-EVENT (SUB) = "R" ADD 1 TO REFUNDS
               MOVE 1 TO STATE-NO
               GO TO LEGAL.
       IN-CANCELLED.
           NEXT SENTENCE.
       NOT-LEGAL.
           ADD 1 TO ILLEGAL.
           IF ILLEGAL = 3 GO TO ORDER-DONE.
           GO TO NEXT-EVENT.
       LEGAL.
           STRING OR-EVENT (SUB) DELIMITED BY SIZE
               INTO TRAIL WITH POINTER TRAIL-PTR.
           GO TO NEXT-EVENT.
       ORDER-DONE.
           DISPLAY OR-ID " " STATE-NAME (STATE-NO) " " TRAIL
               " ILLEGAL " ILLEGAL.
           GO TO NEXT-ORDER.
       WRAP-UP.
           CLOSE ORDERS.
           DISPLAY "SHIPMENTS " SHIPMENTS " REFUNDS " REFUNDS.
           STOP RUN.
