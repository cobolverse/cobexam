      * ONE LINE OF THE PAY FILE.
       01  PAY-RECORD.
           05  PR-TYPE             PIC X.
               88  PR-IS-EMPLOYEE  VALUE "E".
               88  PR-IS-TIME      VALUE "T".
               88  PR-IS-ORDER     VALUE "G".
           05  PR-ID               PIC X(4).
           05  PR-BODY             PIC X(30).
           05  PR-EMPLOYEE REDEFINES PR-BODY.
               10  PE-DEPT         PIC XX.
               10  PE-RATE         PIC 99V99.
               10  PE-STATUS       PIC X.
               10  PE-ALLOWANCES   PIC 9.
               10  PE-YEAR-TO-DATE PIC 9(6)V99.
               10  PE-NAME         PIC X(14).
           05  PR-TIME REDEFINES PR-BODY.
               10  PT-DAY          PIC 9.
               10  PT-CODE         PIC X.
               10  PT-HOURS        PIC 99V9.
               10  FILLER          PIC X(25).
           05  PR-ORDER REDEFINES PR-BODY.
               10  PO-PRIORITY     PIC 9.
               10  PO-KIND         PIC X.
               10  PO-AMOUNT       PIC 9(3)V99.
               10  FILLER          PIC X(23).
