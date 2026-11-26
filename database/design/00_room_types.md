# Room Types

**Table** `hms_room_types`  
**Purpose** Provide the controlled list of room categories used in the hotel system.  
**Status** Table, seed data and foreign keys are defined in SQL. Oracle verification is pending.

[Table and reference data SQL](../scripts/00_room_types.sql)

| Field | Oracle type | Constraints |
|---|---|---|
| `room_type_id` | `NUMBER(5)` | Primary key |
| `room_type_name` | `VARCHAR2(50)` | Required and unique |

The script seeds five reference values with stable IDs: Single (1), Double (2), Twin (3), Deluxe (4), and Suite (5).

Create this table and load its seed values before the dependent tables. `hms_rooms.room_type` and `hms_seasonal_pricing.room_type_reference` both reference the unique `room_type_name` column.
