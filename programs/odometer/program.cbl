       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODOMETER.
      * TRIP LOG. THE METER HAS FOUR WHEELS AND A TENTHS WHEEL, AND
      * ROLLS OVER. THE TRIP COUNTER STICKS INSTEAD OF ROLLING OVER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TRIP-LOG ASSIGN TO KEYBOARD
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TRIP-LOG.
       01  TRIP-REC.
           05  TR-CODE             PIC X.
               88  IS-TRIP         VALUE "T".
               88  IS-SERVICE      VALUE "S".
               88  IS-RESET        VALUE "Z".
           05  TR-MILES            PIC 9(4)V9.
           05  TR-GALLONS          PIC 9(2)V99.
       WORKING-STORAGE SECTION.
       77  LOG-STATUS              PIC X VALUE SPACE.
       01  METER                   PIC 9(4)V9 VALUE 9000.
       01  METER-BIG               PIC 9(6)V9.
       01  TRIP-COUNTER            PIC 9(3)V9 VALUE 0.
       01  SINCE-SERVICE           PIC 9(5)V9 COMP-3 VALUE 0.
       01  ROLLOVERS               PIC 9 VALUE 0.
       01  STUCK                   PIC 99 VALUE 0.
       01  MPG                     PIC 99V9.
       01  ED-MPG                  PIC Z9.9.
       01  ED-METER                PIC 9999.9.
       01  ED-TRIP                 PIC ZZ9.9.
       01  ED-SINCE                PIC ZZ,ZZ9.9.
       PROCEDURE DIVISION.
       DRIVE.
           OPEN INPUT TRIP-LOG
           PERFORM WITH TEST AFTER UNTIL LOG-STATUS = "E"
               READ TRIP-LOG
                   AT END MOVE "E" TO LOG-STATUS
                   NOT AT END PERFORM LOG-ENTRY
               END-READ
           END-PERFORM
           CLOSE TRIP-LOG
           DISPLAY "ROLLOVERS " ROLLOVERS " STUCK " STUCK
           STOP RUN.
       LOG-ENTRY.
           EVALUATE TRUE
               WHEN IS-TRIP
                   PERFORM ADD-TRIP
               WHEN IS-SERVICE
                   MOVE SINCE-SERVICE TO ED-SINCE
                   DISPLAY "SERVICE AFTER " ED-SINCE
                   MOVE ZERO TO SINCE-SERVICE
               WHEN IS-RESET
                   MOVE ZERO TO TRIP-COUNTER
                   DISPLAY "TRIP COUNTER RESET"
           END-EVALUATE.
       ADD-TRIP.
           ADD METER TR-MILES GIVING METER-BIG
           IF METER-BIG > 9999.9
               ADD 1 TO ROLLOVERS
           END-IF
           MOVE METER-BIG TO METER
           ADD TR-MILES TO SINCE-SERVICE
           ADD TR-MILES TO TRIP-COUNTER
               ON SIZE ERROR
                   ADD 1 TO STUCK
                   END-ADD
           END-ADD
           DIVIDE TR-MILES BY TR-GALLONS GIVING MPG ROUNDED
               ON SIZE ERROR
                   MOVE ZERO TO MPG
           END-DIVIDE
           MOVE METER TO ED-METER
           MOVE TRIP-COUNTER TO ED-TRIP
           MOVE MPG TO ED-MPG
           DISPLAY "METER " ED-METER " TRIP " ED-TRIP
               " MPG " ED-MPG.
