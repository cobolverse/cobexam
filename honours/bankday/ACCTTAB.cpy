      * THE ACCOUNTS, IN THE ORDER THEY ARRIVED.
       01  ACCT-TABLE.
           05  ACCT-COUNT          PIC 99 COMP VALUE ZERO.
           05  AT-ENTRY OCCURS 1 TO 20 TIMES
                   DEPENDING ON ACCT-COUNT
                   INDEXED BY AX.
               10  AT-ID           PIC X(4).
               10  AT-TYPE         PIC X.
                   88  AT-CHECKING VALUE "C".
               10  AT-BALANCE      PIC S9(7)V99 COMP-3.
               10  AT-HOLD         PIC S9(7)V99 COMP-3.
               10  AT-RATE         PIC 99V99.
               10  AT-SINCE        PIC 9(8).
               10  AT-NSF          PIC 99.
