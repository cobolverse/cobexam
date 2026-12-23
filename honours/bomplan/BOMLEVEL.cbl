       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOMLEVEL IS RECURSIVE.
      * THE LEVEL OF A PART IS THE LONGEST WAY DOWN TO IT, SO THAT
      * EVERYTHING THAT USES IT IS PLANNED FIRST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY PARTTAB.
       LOCAL-STORAGE SECTION.
       01  LS-LINK                 PIC 99 COMP.
       01  LS-DEPTH                PIC 99 COMP.
       01  LS-CHILD                PIC 99 COMP.
       LINKAGE SECTION.
       01  LN-PART                 PIC 99 COMP.
       01  LN-DEPTH                PIC 99 COMP.
       PROCEDURE DIVISION USING LN-PART LN-DEPTH.
       WALK-DOWN.
           IF LN-DEPTH > 9
               SET PC-HAS-LOOP TO TRUE
               MOVE PT-ID (LN-PART) TO PC-LOOP-PART
               GOBACK
           END-IF
           IF LN-DEPTH > PT-LEVEL (LN-PART)
               MOVE LN-DEPTH TO PT-LEVEL (LN-PART)
           END-IF
           COMPUTE LS-DEPTH = LN-DEPTH + 1
           PERFORM VARYING LS-LINK FROM 1 BY 1
                   UNTIL LS-LINK > LINK-COUNT OR PC-HAS-LOOP
               IF LK-PARENT (LS-LINK) = LN-PART
                   MOVE LK-CHILD (LS-LINK) TO LS-CHILD
                   CALL "BOMLEVEL" USING LS-CHILD LS-DEPTH
               END-IF
           END-PERFORM
           GOBACK.
