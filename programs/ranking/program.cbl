       IDENTIFICATION DIVISION.
       PROGRAM-ID. RANKING.
      * SCORES RANKED WITHIN DEPARTMENT. TIES SHARE A RANK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SCORES ASSIGN TO KEYBOARD
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT SORT-WORK ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       FD  SCORES.
       01  SCORE-REC.
           05  SC-DEPT             PIC X(4).
           05  SC-NAME             PIC X(8).
           05  SC-POINTS           PIC 9(3).
       SD  SORT-WORK.
       01  SORT-REC.
           05  SW-DEPT             PIC X(4).
           05  SW-POINTS           PIC 9(3).
           05  SW-NAME             PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-SWITCHES.
           05  WS-IN-EOF           PIC X VALUE "N".
           05  WS-SORT-EOF         PIC X VALUE "N".
       01  WS-PREV.
           05  WS-PREV-DEPT        PIC X(4) VALUE HIGH-VALUES.
           05  WS-PREV-NAME        PIC X(8).
           05  WS-PREV-POINTS      PIC 9(3).
       01  WS-RANK                 PIC 99.
       01  WS-PLACE                PIC 99.
       01  WS-DEPT-SUM             PIC 9(5).
       01  WS-AVERAGE              PIC 9(3)V9.
       01  WS-SKIPPED              PIC 99 VALUE ZERO.
       01  WS-DUPLICATES           PIC 99 VALUE ZERO.
       01  ED-RANK                 PIC Z9.
       01  ED-AVERAGE              PIC ZZ9.9.
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       MAIN-START.
           SORT SORT-WORK
               ON ASCENDING KEY SW-DEPT
               ON DESCENDING KEY SW-POINTS
               ON ASCENDING KEY SW-NAME
               INPUT PROCEDURE IS LOAD-SCORES
               OUTPUT PROCEDURE IS PRINT-RANKS
           DISPLAY "SKIPPED " WS-SKIPPED
               " DUPLICATES " WS-DUPLICATES
           STOP RUN.
       LOAD-SCORES SECTION.
       LOAD-START.
           OPEN INPUT SCORES
           READ SCORES AT END MOVE "Y" TO WS-IN-EOF END-READ
           PERFORM UNTIL WS-IN-EOF = "Y"
               IF SC-POINTS IS NUMERIC AND SC-POINTS NOT > 100
                   MOVE SC-DEPT TO SW-DEPT
                   MOVE SC-NAME TO SW-NAME
                   MOVE SC-POINTS TO SW-POINTS
                   RELEASE SORT-REC
               ELSE
                   ADD 1 TO WS-SKIPPED
               END-IF
               READ SCORES AT END MOVE "Y" TO WS-IN-EOF END-READ
           END-PERFORM
           CLOSE SCORES.
       PRINT-RANKS SECTION.
       PRINT-START.
           PERFORM RETURN-ONE
           PERFORM UNTIL WS-SORT-EOF = "Y"
               IF SW-DEPT NOT = WS-PREV-DEPT
                   IF WS-PREV-DEPT NOT = HIGH-VALUES
                       PERFORM END-DEPT
                   END-IF
                   DISPLAY "DEPT " SW-DEPT
                   MOVE ZERO TO WS-RANK WS-PLACE WS-DEPT-SUM
                   PERFORM RANK-ONE
               ELSE
                   IF SW-NAME = WS-PREV-NAME
                           AND SW-POINTS = WS-PREV-POINTS
                       ADD 1 TO WS-DUPLICATES
                   ELSE
                       PERFORM RANK-ONE
                   END-IF
               END-IF
               PERFORM RETURN-ONE
           END-PERFORM
           IF WS-PREV-DEPT NOT = HIGH-VALUES
               PERFORM END-DEPT
           END-IF
           GO TO PRINT-DONE.
       RETURN-ONE.
           RETURN SORT-WORK
               AT END MOVE "Y" TO WS-SORT-EOF
           END-RETURN.
       RANK-ONE.
           ADD 1 TO WS-PLACE
           IF WS-PLACE = 1 OR SW-POINTS NOT = WS-PREV-POINTS
               MOVE WS-PLACE TO WS-RANK
           END-IF
           ADD SW-POINTS TO WS-DEPT-SUM
           MOVE WS-RANK TO ED-RANK
           DISPLAY ED-RANK " " SW-NAME " " SW-POINTS
           MOVE SW-DEPT TO WS-PREV-DEPT
           MOVE SW-NAME TO WS-PREV-NAME
           MOVE SW-POINTS TO WS-PREV-POINTS.
       END-DEPT.
           DIVIDE WS-DEPT-SUM BY WS-PLACE GIVING WS-AVERAGE ROUNDED
           MOVE WS-AVERAGE TO ED-AVERAGE
           DISPLAY "   AVERAGE " ED-AVERAGE.
       PRINT-DONE.
           EXIT.
