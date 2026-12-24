      * PREFIXES: DIGITS, HOW MANY COUNT, ZONE.
       01  RATE-VALUES.
           05  FILLER              PIC X(9) VALUE "0      11".
           05  FILLER              PIC X(9) VALUE "0900   44".
           05  FILLER              PIC X(9) VALUE "07     22".
           05  FILLER              PIC X(9) VALUE "0044   41".
           05  FILLER              PIC X(9) VALUE "00     24".
           05  FILLER              PIC X(9) VALUE "001    33".
           05  FILLER              PIC X(9) VALUE "0033   43".
           05  FILLER              PIC X(9) VALUE "0049   43".
           05  FILLER              PIC X(9) VALUE "00447  52".
           05  FILLER              PIC X(9) VALUE "001900 64".
           05  FILLER              PIC X(9) VALUE "00337  54".
           05  FILLER              PIC X(9) VALUE "2      12".
       01  RATE-TABLE REDEFINES RATE-VALUES.
           05  RT-ENTRY OCCURS 12 TIMES INDEXED BY RX.
               10  RT-PREFIX       PIC X(7).
               10  RT-LEN          PIC 9.
               10  RT-ZONE         PIC 9.
      * ZONES: NAME, PER MINUTE AT PEAK AND OFF, PER CALL.
       01  ZONE-VALUES.
           05  FILLER              PIC X(20)
                                   VALUE "LOCAL   012000400050".
           05  FILLER              PIC X(20)
                                   VALUE "MOBILE  035001750050".
           05  FILLER              PIC X(20)
                                   VALUE "ABROAD  089505250250".
           05  FILLER              PIC X(20)
                                   VALUE "SPECIAL 240024001000".
       01  ZONE-TABLE REDEFINES ZONE-VALUES.
           05  ZT-ENTRY OCCURS 4 TIMES INDEXED BY ZX.
               10  ZT-NAME         PIC X(8).
               10  ZT-PEAK-RATE    PIC 9V999.
               10  ZT-OFF-RATE     PIC 9V999.
               10  ZT-CONNECT      PIC 9V999.
