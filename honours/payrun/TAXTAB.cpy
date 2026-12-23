      * OVER, BASE TAX, PERCENT. SINGLE FIRST, THEN MARRIED.
       01  TAX-VALUES.
           05  FILLER              PIC X(15) VALUE "000000000000100".
           05  FILLER              PIC X(15) VALUE "012000001200150".
           05  FILLER              PIC X(15) VALUE "045000006150240".
           05  FILLER              PIC X(15) VALUE "095000018150325".
           05  FILLER              PIC X(15) VALUE "000000000000100".
           05  FILLER              PIC X(15) VALUE "024000002400150".
           05  FILLER              PIC X(15) VALUE "090000012300240".
           05  FILLER              PIC X(15) VALUE "190000036300325".
       01  TAX-TABLE REDEFINES TAX-VALUES.
           05  TT-ENTRY OCCURS 8 TIMES INDEXED BY TX.
               10  TT-OVER         PIC 9(6).
               10  TT-BASE         PIC 9(6).
               10  TT-PERCENT      PIC 99V9.
