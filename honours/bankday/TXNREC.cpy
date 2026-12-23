      * A TRANSACTION ON ITS WAY THROUGH THE SORT.
       01  :TAG:-RECORD.
           05  :TAG:-ACCT          PIC X(4).
           05  :TAG:-CLASS         PIC 9.
           05  :TAG:-SEQ           PIC 9(3).
           05  :TAG:-CODE          PIC XX.
           05  :TAG:-AMOUNT        PIC 9(6)V99.
           05  :TAG:-AMOUNT-DIGITS REDEFINES :TAG:-AMOUNT
                                   PIC 9(8).
           05  :TAG:-TO            PIC X(4).
