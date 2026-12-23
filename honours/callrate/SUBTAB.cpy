      * THE SUBSCRIBERS.
       01  SUB-TABLE.
           05  SUB-COUNT           PIC 99 COMP VALUE ZERO.
           05  ST-ENTRY OCCURS 10 TIMES INDEXED BY SX.
               10  ST-NUMBER       PIC X(6).
               10  ST-PLAN         PIC X.
               10  ST-NAME         PIC X(12).
               10  ST-FREE         PIC 9(4) COMP.
               10  ST-CALLS        PIC 9(3) COMP-3.
               10  ST-GROSS        PIC S9(5)V9(4) COMP-3.
