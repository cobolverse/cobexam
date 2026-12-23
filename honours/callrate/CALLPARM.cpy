      * WHAT CALLRATE AND RATER PASS EACH OTHER.
       01  CALL-PARM.
           05  CP-DIALLED          PIC X(20).
           05  CP-START            PIC 9(6).
           05  CP-SECONDS          PIC 9(5).
           05  CP-PLAN             PIC X.
           05  CP-FREE-LEFT        PIC 9(4) COMP.
           05  CP-ZONE             PIC 9.
               88  CP-UNKNOWN      VALUE 0.
           05  CP-ZONE-NAME        PIC X(8).
           05  CP-PEAK             PIC 9(5) COMP-3.
           05  CP-OFF-PEAK         PIC 9(5) COMP-3.
           05  CP-FREE-USED        PIC 9(5) COMP-3.
           05  CP-CHARGE           PIC S9(5)V9(4) COMP-3.
