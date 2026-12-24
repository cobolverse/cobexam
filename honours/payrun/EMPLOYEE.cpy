      * THE EMPLOYEE BEING PAID.
       01  EMPLOYEE.
           05  EM-ID               PIC X(4).
           05  EM-NAME             PIC X(14).
           05  EM-RATE             PIC 99V99.
           05  EM-STATUS           PIC X.
           05  EM-ALLOWANCES       PIC 9.
           05  EM-YEAR-TO-DATE     PIC 9(6)V99.
           05  EM-WORKED           PIC 99V9 OCCURS 7 TIMES.
           05  EM-LEAVE            PIC 99V9.
           05  EM-ORDER-COUNT      PIC 9.
           05  EM-ORDER OCCURS 4 TIMES.
               10  EO-PRIORITY     PIC 9.
               10  EO-KIND         PIC X.
               10  EO-AMOUNT       PIC 9(3)V99.
               10  EO-TAKEN        PIC S9(5)V99 COMP-3.
