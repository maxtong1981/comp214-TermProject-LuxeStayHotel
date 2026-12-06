/*
Group: TBD (confirm the registered group name)
Members: Malachi, Nevan, Jazeel, Wei (confirm full names and student IDs)
File: 12_indexes.sql
Scope: Indexes for room availability checks and reservation payment history.
*/
--DROP INDEX ix_hms_alloc_room_start;
--DROP INDEX ix_hms_payment_res_time;
-- Supports the room stay count and the overlap trigger's per-room date search.
CREATE INDEX ix_hms_alloc_room_start
    ON hms_room_allocations (room_reference, allocation_start_date);

-- Supports listing the payment history for a reservation in timestamp order.
CREATE INDEX ix_hms_payment_res_time
    ON hms_payments (reservation_reference, transaction_timestamp);
