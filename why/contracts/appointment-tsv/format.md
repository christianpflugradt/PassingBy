# Appointment TSV input

Supply a UTF-8 text file. Each nonblank line holds one row with two or three fields delimited by literal tabs, in this order.

| Field | Required | Accepted content |
| --- | --- | --- |
| Date | Yes | A valid Gregorian date written as `DD.MM.YYYY`, interpreted as a local calendar day. |
| Title | Yes | Nonempty text after trimming surrounding whitespace. |
| Description | No | Text on the same line. An omitted field and an empty third field both mean no description. |

There is no header row, quoted field or escape convention. Use LF, CRLF or CR as line breaks. Blank lines are ignored. A file must contain at least one valid row and no invalid rows before the importer can commit. The preview lists accepted entries and problems by their source line number. The user chooses one Category for the batch or Uncategorized. Confirming appends all rows together, allowing duplicates. The source file is read once and is independent of later workspace changes.
