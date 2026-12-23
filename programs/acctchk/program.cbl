       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCTCHK.
      * ACCOUNT NUMBER CHECK. TWO LETTERS, TWO CHECK DIGITS, THEN 6 TO
      * 14 LETTERS OR DIGITS. LETTERS COUNT AS 10 TO 35, MOD 97.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ACCT-FILE ASSIGN TO KEYBOARD
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  ACCT-FILE.
       01  ACCT-REC                PIC X(24).
       WORKING-STORAGE SECTION.
       77  WS-DONE                 PIC X VALUE SPACE.
       77  WS-LEN                  PIC 99.
       77  WS-POS                  PIC 99.
       77  WS-OUT                  PIC 99.
       77  WS-REM                  PIC 9(3).
       77  WS-WORK                 PIC 9(6).
       77  WS-VALUE                PIC 99.
       77  WS-CHECK                PIC 99.
       77  WS-GOOD                 PIC 9(3) VALUE 0.
       77  WS-SEEN                 PIC 9(3) VALUE 0.
       77  WS-CHAR                 PIC X.
       77  WS-BODY-LEN             PIC 99.
       01  WS-STATUS               PIC X.
           88  ACCT-OK             VALUE "0".
           88  BAD-LENGTH          VALUE "1".
           88  BAD-CHAR            VALUE "2".
           88  BAD-CHECK           VALUE "3".
       01  WS-ALPHABET             PIC X(36) VALUE
           "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       01  WS-ACCT                 PIC X(24).
       01  WS-TURNED               PIC X(24).
       PROCEDURE DIVISION.
       CONTROL-PARA.
           OPEN INPUT ACCT-FILE
           PERFORM UNTIL WS-DONE = "Y"
               READ ACCT-FILE INTO WS-ACCT
                   AT END MOVE "Y" TO WS-DONE
                   NOT AT END PERFORM CHECK-ACCOUNT
               END-READ
           END-PERFORM
           CLOSE ACCT-FILE
           DISPLAY WS-GOOD " GOOD OF " WS-SEEN
           STOP RUN.
       CHECK-ACCOUNT.
           ADD 1 TO WS-SEEN
           INSPECT WS-ACCT CONVERTING
               "abcdefghijklmnopqrstuvwxyz" TO
               "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
           SET ACCT-OK TO TRUE
           MOVE ZERO TO WS-LEN
           INSPECT WS-ACCT TALLYING WS-LEN
               FOR CHARACTERS BEFORE INITIAL SPACE
           IF WS-LEN < 10 OR WS-LEN > 18
               SET BAD-LENGTH TO TRUE
           ELSE
               IF WS-ACCT (1:2) IS NOT ALPHABETIC
                       OR WS-ACCT (3:2) IS NOT NUMERIC
                   SET BAD-CHAR TO TRUE
               ELSE
                   PERFORM RUN-MOD-97
               END-IF
           END-IF
           EVALUATE TRUE
               WHEN ACCT-OK
                   ADD 1 TO WS-GOOD
                   DISPLAY WS-ACCT (1:WS-LEN) " OK"
               WHEN BAD-LENGTH
                   DISPLAY WS-ACCT (1:18) " LENGTH " WS-LEN
               WHEN BAD-CHAR
                   DISPLAY WS-ACCT (1:WS-LEN) " CHARACTER"
               WHEN BAD-CHECK
                   DISPLAY WS-ACCT (1:WS-LEN) " SHOULD BE "
                       WS-CHECK
           END-EVALUATE.
       RUN-MOD-97.
      *    THE BODY FIRST, THEN THE COUNTRY, THEN 00 FOR THE CHECK.
           MOVE SPACES TO WS-TURNED
           COMPUTE WS-BODY-LEN = WS-LEN - 4
           STRING WS-ACCT (5:WS-BODY-LEN) WS-ACCT (1:2) "00"
               DELIMITED BY SIZE INTO WS-TURNED
           MOVE ZERO TO WS-REM
           PERFORM VARYING WS-POS FROM 1 BY 1
                   UNTIL WS-POS > WS-LEN OR BAD-CHAR
               MOVE WS-TURNED (WS-POS:1) TO WS-CHAR
               PERFORM VARYING WS-OUT FROM 1 BY 1
                       UNTIL WS-OUT > 36
                       OR WS-ALPHABET (WS-OUT:1) = WS-CHAR
                   CONTINUE
               END-PERFORM
               IF WS-OUT > 36
                   SET BAD-CHAR TO TRUE
               ELSE
                   COMPUTE WS-VALUE = WS-OUT - 1
                   IF WS-VALUE > 9
                       COMPUTE WS-WORK = WS-REM * 100 + WS-VALUE
                   ELSE
                       COMPUTE WS-WORK = WS-REM * 10 + WS-VALUE
                   END-IF
                   DIVIDE WS-WORK BY 97 GIVING WS-WORK
                       REMAINDER WS-REM
               END-IF
           END-PERFORM
           IF NOT BAD-CHAR
               COMPUTE WS-CHECK = 98 - WS-REM
               IF WS-CHECK NOT = WS-ACCT (3:2)
                   SET BAD-CHECK TO TRUE
               END-IF
           END-IF.
