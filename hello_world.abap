*&---------------------------------------------------------------------*
*& Report Z_HELLO_WORLD
*&---------------------------------------------------------------------*
*& Simple introductory ABAP report demonstrating basic syntax,
*& variables, loops, and console output.
*&---------------------------------------------------------------------*
REPORT z_hello_world.

DATA: lv_greeting TYPE string VALUE 'Hello, World from ABAP!',
      lv_index    TYPE i.

WRITE: / lv_greeting.
SKIP.

WRITE: / 'Counting from 1 to 5:'.
DO 5 TIMES.
  lv_index = sy-index.
  WRITE: / |Step { lv_index }|.
ENDDO.
