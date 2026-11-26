# Room Allocations

**Table:** `hms_room_allocations`  
**Recorded owner:** Wei (repository assignment)
**Source:** `小组作业-20261126.pdf`, PDF pages 14-15.

**Status:** AI-drafted implementation for group review; the PDF supplies fields but no CREATE TABLE statement for this table.

## Purpose

Room assignment, availability control, and double-booking prevention.

## Source and implementation

Field names, purposes, and status examples come from the PDF. Data types, lengths, nullability, defaults, key implementation, and constraints are proposed choices, not source SQL or verified group decisions.

[Table SQL](../scripts/04_room_allocations.sql)

## Fields

| Field | Oracle type | Default and constraints | Description |
|---|---|---|---|
| `allocation_id` | `NUMBER` | GENERATED ALWAYS AS IDENTITY PRIMARY KEY | Unique identifier for each room allocation. |
| `reservation_reference` | `NUMBER` | NOT NULL REFERENCES hms_reservations(reservation_id) | Identifies the associated reservation. |
| `room_reference` | `NUMBER` | NOT NULL REFERENCES hms_rooms(room_id) | Identifies the assigned room. |
| `allocation_start_date` | `DATE` | NOT NULL | Date the room assignment begins. |
| `allocation_end_date` | `DATE` | NOT NULL | Date the room assignment ends. |
| `allocation_status` | `VARCHAR2(30)` | NOT NULL CHECK (allocation_status IN ('Active', 'Completed', 'Cancelled')) | Active, Completed, or Cancelled. |
| `room_reassignment_information` | `VARCHAR2(4000)` | Nullable; no explicit default or other column constraint. | Details of room changes during a stay. |
| `reassignment_reason` | `VARCHAR2(4000)` | Nullable; no explicit default or other column constraint. | Reason for changing the assigned room. |
| `previous_room_reference` | `NUMBER` | REFERENCES hms_rooms(room_id) | Previously assigned room, if reassigned. |

For the seven newly drafted tables, all implementation choices in the type and constraint columns require group review.

## Relationships

- `hms_room_allocations` references `hms_reservations.reservation_id`.
- `hms_room_allocations` references `hms_rooms.room_id`.
- `hms_room_allocations` references `hms_rooms.room_id`.

Proposed table-level constraint: `chk_hms_alloc_dates` requires `allocation_end_date > allocation_start_date`.

## Review notes

- The table constraint checks date order. The allocation trigger checks overlap after the whole statement, including statements that affect several rows.
- Required reference/date/status fields and optional reassignment details are proposed choices.

## Decided changes

- The snapshot and its ER diagram still list `allocation_validation_status`. The field list above reflects the maintained script.
- **D6 — applied to the script.** `allocation_validation_status` was dropped: it duplicated `allocation_status` and its value list was never defined. No column now records whether an availability check ran; the trigger in D4 is the only mechanism.
- **D4 — implemented; Oracle verification pending.** [The overlap trigger](../scripts/16_triggers.sql) blocks intersecting stays for the same room. `Cancelled` rows do not reserve a room. `Active` and `Completed` rows count, and an allocation may start exactly when another ends. After checking for conflicts, the trigger updates the room revision only if it still matches the value read before the check. A stale concurrent attempt is rejected.
- Before installing the trigger over existing data, resolve any existing overlaps. Creating the trigger does not validate rows written earlier.

## Handoff checklist

- [ ] Owner confirms the maintained source version and proposed choices, where applicable.
- [ ] Column list, constraints, and diagram are consistent.
- [ ] CREATE execution, applicable sample-data counts, and constraint tests are captured.
- [ ] Actual results and executing member are linked in the evidence index.

No Oracle execution or successful test result is claimed by this file.
