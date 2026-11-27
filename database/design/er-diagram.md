# ER Diagram from the Group Document

Source: `小组作业-20261126.pdf`, PDF page 36.

[Open the original diagram](er-diagram-20261126.png)

![ER diagram exported from the group document](er-diagram-20261126.png)

The exported diagram has 12 table boxes. It includes the prototype tables `hms_booking_lines` and `hms_room_status_log` (defined on PDF pages 12–13) and the retired `hms_housekeeping_attendance` table. The diagram also includes `allocation_validation_status`, which was removed from the [maintained allocation script](../scripts/04_room_allocations.sql) under D6. Reconcile these differences before using the diagram in the report.

The final ten-table schema includes `hms_hotel_charges` and the [room type reference table](00_room_types.md). The snapshot predates the reference table and its foreign keys from rooms and seasonal pricing.
