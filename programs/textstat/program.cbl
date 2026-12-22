       IDENTIFICATION DIVISION.
       PROGRAM-ID. TEXTSTAT.
      * WORD STATISTICS FOR EACH LINE OF TEXT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TEXT-FILE ASSIGN TO KEYBOARD
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TEXT-FILE.
       01  TEXT-REC                PIC X(60).
       WORKING-STORAGE SECTION.
       01  WS-END-SW               PIC X VALUE "0".
       01  WS-PTR                  PIC 9(3).
       01  WS-WORD                 PIC X(10).
       01  WS-DELIM                PIC X.
       01  WS-WORD-LEN             PIC 99.
       01  WS-LONGEST              PIC X(10).
       01  WS-LONGEST-LEN          PIC 99.
       01  WS-WORDS                PIC 99.
       01  WS-VOWELS               PIC 99.
       01  WS-INITIALS             PIC X(8).
       01  WS-INIT-PTR             PIC 99.
       01  WS-LINE-NO              PIC 9(3) VALUE 0.
       01  WS-TOTAL-WORDS          PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT TEXT-FILE.
           READ TEXT-FILE AT END MOVE "1" TO WS-END-SW.
           PERFORM LINE-PARA THRU LINE-EXIT UNTIL WS-END-SW = "1".
           CLOSE TEXT-FILE.
           DISPLAY "WORDS " WS-TOTAL-WORDS " LINES " WS-LINE-NO.
           STOP RUN.
       LINE-PARA.
           ADD 1 TO WS-LINE-NO.
           INSPECT TEXT-REC REPLACING ALL "," BY SPACE
               ALL "." BY SPACE.
           INSPECT TEXT-REC CONVERTING
               "abcdefghijklmnopqrstuvwxyz" TO
               "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
           IF TEXT-REC = SPACES
               DISPLAY WS-LINE-NO " BLANK"
               GO TO LINE-NEXT.
           MOVE 1 TO WS-PTR WS-INIT-PTR.
           MOVE 0 TO WS-WORDS WS-LONGEST-LEN WS-VOWELS.
           MOVE SPACES TO WS-LONGEST WS-INITIALS.
           INSPECT TEXT-REC TALLYING WS-VOWELS
               FOR ALL "A" ALL "E" ALL "I" ALL "O" ALL "U".
           PERFORM WORD-PARA UNTIL WS-PTR > 60.
           ADD WS-WORDS TO WS-TOTAL-WORDS.
           DISPLAY WS-LINE-NO " WORDS " WS-WORDS
               " VOWELS " WS-VOWELS " LONGEST " WS-LONGEST
               " INITIALS " WS-INITIALS.
       LINE-NEXT.
           READ TEXT-FILE AT END MOVE "1" TO WS-END-SW.
       LINE-EXIT.
           EXIT.
       WORD-PARA.
           MOVE SPACES TO WS-WORD.
           MOVE 0 TO WS-WORD-LEN.
           UNSTRING TEXT-REC DELIMITED BY ALL SPACES
               INTO WS-WORD DELIMITER IN WS-DELIM
                   COUNT IN WS-WORD-LEN
               WITH POINTER WS-PTR.
           IF WS-WORD-LEN > 0
               ADD 1 TO WS-WORDS
               STRING WS-WORD (1:1) DELIMITED BY SIZE
                   INTO WS-INITIALS WITH POINTER WS-INIT-PTR
               IF WS-WORD-LEN > WS-LONGEST-LEN
                   MOVE WS-WORD TO WS-LONGEST
                   MOVE WS-WORD-LEN TO WS-LONGEST-LEN.
