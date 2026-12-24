      * ONE LINE OF THE DAY FILE.
       01  DAY-RECORD.
           05  DR-TYPE             PIC X.
           05  DR-BODY             PIC X(30).
           05  DR-CONTROL REDEFINES DR-BODY.
               10  DC-DATE         PIC 9(8).
               10  FILLER          PIC X(22).
           05  DR-ACCOUNT REDEFINES DR-BODY.
               10  DA-ID           PIC X(4).
               10  DA-TYPE         PIC X.
               10  DA-BALANCE      PIC S9(7)V99.
               10  DA-RATE         PIC 99V99.
               10  DA-SINCE        PIC 9(8).
               10  FILLER          PIC X(4).
           05  DR-HOLD REDEFINES DR-BODY.
               10  DH-ACCT         PIC X(4).
               10  DH-AMOUNT       PIC 9(6)V99.
               10  FILLER          PIC X(18).
           05  DR-TXN REDEFINES DR-BODY.
               10  DT-SEQ          PIC 9(3).
               10  DT-ACCT         PIC X(4).
               10  DT-CODE         PIC XX.
               10  DT-AMOUNT       PIC 9(6)V99.
               10  DT-TO           PIC X(4).
               10  FILLER          PIC X(9).
