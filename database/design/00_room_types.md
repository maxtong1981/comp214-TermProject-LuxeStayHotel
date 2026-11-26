# Room Types

**Table** `hms_room_types`  
**Purpose** Provide the controlled list of room categories used in the hotel system.  
**Status** Table and seed data drafted. Foreign keys and Oracle verification are pending.

[Table and reference data SQL](../scripts/00_room_types.sql)

| Field | Oracle type | Constraints |
|---|---|---|
| `room_type_id` | `NUMBER(5)` | Primary key |
| `room_type_name` | `VARCHAR2(50)` | Required and unique |

The script seeds five reference values with stable IDs: Single (1), Double (2), Twin (3), Deluxe (4), and Suite (5).

When integrating the reference table, create it before `hms_rooms` and point the room type foreign key at `hms_room_types.room_type_id`. If seasonal pricing remains in scope, its room type can use the same reference. The final schema must contain at most 10 tables.
