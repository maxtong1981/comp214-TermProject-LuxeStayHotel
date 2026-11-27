# Execution Evidence

## Capturing Final Oracle Evidence

1. Use a dedicated SQL Developer worksheet connected to the test schema, with autocommit off and no pending work. Rebuild with [run_core_schema.sql](../../database/scripts/run_core_schema.sql). Capture the successful CREATE statements and their output during the rebuild, including both indexes and the package specification and body.
2. Open [demo_core_schema.sql](../../database/scripts/demo_core_schema.sql) in that connection. Press **F5** to run the entire script for a check. To capture one section at a time, first run the setup through `SAVEPOINT`, then select a full `PROMPT` section (including the final slash for PL/SQL) and run it with **F5**. Use the same worksheet and connection, in section order. If your SQL Developer version runs the whole worksheet despite the selection, paste only the current section into the same worksheet for that run.
3. Keep the full SQL Developer window, connected user, timestamp, statement, and output visible together. Below each image, paste the actual statement and output as selectable text. In the caption include the requirement, object name, and executing group member. Sections report expected Oracle errors in the output and continue.
4. Run section **10** at the end, or roll back manually if you stop early. It removes the demo rows and reference updates. Oracle sequence and identity values may advance even after rollback.

| Requirement | Sections and expected results |
|---|---|
| 6.4 Tables and constraints | `01A-01I` show sample rows and totals. `01J` shows the initial audit count, and `05C` shows its populated rows. `02A-02F` cover primary key, unique, not-null, check and both room-type foreign keys. |
| 6.4 Sequence and indexes | `03A` shows a sequence-generated reference on insert and `08B` shows it on update. `04A-04B` show both indexes and their supported queries. |
| 4.4 Audit trigger | Capture **05A** before (0 matching logs), **05B** with room INSERT, UPDATE and DELETE output, and **05C** after (3 log rows). **05D** shows that a rejected delete of a referenced room leaves the audit count unchanged. |
| 4.4 Overlap trigger | Capture **06A / 06B / 06C** for the accepted allocation (0 to 1 row). Capture **06C / 06D / 06E** for the rejected overlap (`ORA-20001`, 1 row before and after). |
| 4.5-4.7 Programming units | `07A-07B` run both standalone functions, `08A-08B` run both procedures, and `09` plus `09A-09D` show the package status and all four public entries. Each call section includes success and handled failure. |

The expected values above assume the final sample data was loaded. Capture results from the actual Oracle run.

## Group Document Snapshot

Source: group-document snapshot `小组作业-20261126.pdf`. Page and image numbers below follow the PDF. The extracted screenshots are stored locally in `local/20261126-p<page>-<image>.png` on the machine used for the sync. The folder ignores these image files because the originals show course account and student identifiers. Group members can also view the original screenshots in the shared document.

| PDF pages | Objects shown | What the screenshots record |
|---|---|---|
| 27-29 | `rooms`, `guests`, `bookings`, `booking_lines`, `audit_room_status_log` | SQL and CREATE output from the unprefixed prototypes. Visible output varies by screenshot. |
| 30-31 | `hms_rooms`, `hms_guests`, `hms_reservations`, `hms_booking_lines`, `hms_room_status_log` | CREATE output from the HMS version, including the two prototype tables described in the [ER diagram notes](../../database/design/er-diagram.md). |
| 32-34 | `hms_guests`, `hms_reservations`, `hms_seasonal_pricing`, `hms_payments` | DROP and CREATE output. Page 34 shows the complete payment DDL. |
| 35 | `trg_rooms_simple_audit`, `trg_booking_lines_capacity_check` | Both prototype trigger definitions (source on PDF pages 22–25) and their compile messages. Before / firing DML / after screenshots are still needed for the submitted triggers. |

The snapshot includes CREATE output and trigger compile messages. It has no sample-data row counts, constraint-failure evidence, or corresponding selectable output and per-image captions for the final report. The sequence, index, procedure and function evidence sections have no screenshots in this snapshot.
