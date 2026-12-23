      * ONE LINE OF THE PLAN FILE.
       01  PLAN-RECORD.
           05  PR-TYPE             PIC X.
               88  PR-IS-PART      VALUE "P".
               88  PR-IS-LINK      VALUE "B".
               88  PR-IS-RECEIPT   VALUE "R".
               88  PR-IS-DEMAND    VALUE "D".
           05  PR-BODY             PIC X(15).
           05  PR-PART REDEFINES PR-BODY.
               10  PP-ID           PIC X(4).
               10  PP-ON-HAND      PIC 9(4).
               10  PP-LOT          PIC 9(3).
               10  PP-LEAD         PIC 9.
               10  PP-SCRAP        PIC 99V9.
           05  PR-LINK REDEFINES PR-BODY.
               10  PB-PARENT       PIC X(4).
               10  PB-CHILD        PIC X(4).
               10  PB-USAGE        PIC 99V9.
               10  FILLER          PIC X(4).
           05  PR-QUANTITY REDEFINES PR-BODY.
               10  PQ-ID           PIC X(4).
               10  PQ-WEEK         PIC 9.
               10  PQ-QTY          PIC 9(4).
               10  FILLER          PIC X(6).
