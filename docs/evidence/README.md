# Execution Evidence

Source: group-document snapshot `小组作业-20261126.pdf`. Page and image numbers below follow the PDF. The extracted screenshots are stored locally in `local/20261126-p<page>-<image>.png` on the machine used for the sync. The folder ignores these image files because the originals show course account and student identifiers. Group members can also view the original screenshots in the shared document.

| PDF pages | Objects shown | What the screenshots record |
|---|---|---|
| 27-29 | `rooms`, `guests`, `bookings`, `booking_lines`, `audit_room_status_log` | SQL and CREATE output from the unprefixed prototypes. Visible output varies by screenshot. |
| 30-31 | `hms_rooms`, `hms_guests`, `hms_reservations`, `hms_booking_lines`, `hms_room_status_log` | CREATE output from the HMS version, including the two prototype tables described in the [ER diagram notes](../../database/design/er-diagram.md). |
| 32-34 | `hms_guests`, `hms_reservations`, `hms_seasonal_pricing`, `hms_payments` | DROP and CREATE output. Page 34 shows the complete payment DDL. |
| 35 | `trg_rooms_simple_audit`, `trg_booking_lines_capacity_check` | Both prototype trigger definitions (source on PDF pages 22–25) and their compile messages. Before / firing DML / after screenshots are still needed for the submitted triggers. |

The snapshot includes CREATE output and trigger compile messages. It has no sample-data row counts, constraint-failure evidence, or corresponding selectable output and per-image captions for the final report. The sequence, index, procedure and function evidence sections have no screenshots in this snapshot.
