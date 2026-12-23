      * SHARED BY ALL THREE PROGRAMS.
       01  PART-TABLE EXTERNAL.
           05  PART-COUNT          PIC 99 COMP.
           05  LINK-COUNT          PIC 99 COMP.
           05  PT-ENTRY OCCURS 20 TIMES INDEXED BY PX.
               10  PT-ID           PIC X(4).
               10  PT-LEVEL        PIC 99.
               10  PT-ON-HAND      PIC 9(4).
               10  PT-LOT          PIC 9(3).
               10  PT-LEAD         PIC 9.
               10  PT-SCRAP        PIC 99V9.
               10  PT-STOCK        PIC S9(6) COMP-3.
               10  PT-LATE-UNITS   PIC 9(6) COMP-3.
               10  PT-WEEK OCCURS 6 TIMES.
                   15  PT-GROSS    PIC 9(6) COMP-3.
                   15  PT-RECEIPT  PIC 9(6) COMP-3.
                   15  PT-RELEASE  PIC 9(6) COMP-3.
           05  LK-ENTRY OCCURS 40 TIMES INDEXED BY LX.
               10  LK-PARENT       PIC 99 COMP.
               10  LK-CHILD        PIC 99 COMP.
               10  LK-USAGE        PIC 99V9.
           05  PLAN-COUNTS.
               10  PC-ORDERS       PIC 9(3).
               10  PC-UNITS        PIC 9(6).
               10  PC-LATE         PIC 9(3).
               10  PC-LOOP         PIC X.
                   88  PC-HAS-LOOP VALUE "Y".
               10  PC-LOOP-PART    PIC X(4).
