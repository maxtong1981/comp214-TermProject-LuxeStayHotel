# Seasonal Pricing

**Table:** `hms_seasonal_pricing`  
**Recorded owner:** Nevan  
**Source:** `小组作业-20261126.pdf`, PDF pages 16-17.

**Status:** Owner-approved base DDL with a room-type foreign key.

## Purpose

Dynamic pricing, seasonal adjustments, and hotel revenue optimization.

## Source and implementation

The maintained DDL adds a room-type foreign key to the group PDF definition.

[Table SQL](../scripts/06_seasonal_pricing.sql)

## Fields

| Field | Oracle type | Default and constraints | Description |
|---|---|---|---|
| `pricing_id` | `NUMBER` | GENERATED ALWAYS AS IDENTITY PRIMARY KEY | Unique identifier for each pricing rule. |
| `room_type_reference` | `VARCHAR2(50)` | NOT NULL, FK to `hms_room_types.room_type_name` | Room category to which the rule applies. |
| `season_name` | `VARCHAR2(50)` | NOT NULL | Peak, Off-Season, Holiday, etc. |
| `pricing_period` | `VARCHAR2(200)` | NOT NULL | Dates during which the pricing rule applies. |
| `seasonal_rate` | `NUMBER(10,2)` | NOT NULL CHECK (seasonal_rate >= 0) | Nightly rate applicable during the season. |
| `weekend_surcharge` | `NUMBER(10,2)` | CHECK (weekend_surcharge >= 0) | Additional amount charged for weekend stays. |
| `promotional_rate` | `NUMBER(10,2)` | CHECK (promotional_rate >= 0) | Special discounted rate during promotions. |
| `pricing_validity` | `VARCHAR2(20)` | NOT NULL CHECK (pricing_validity IN ('Active', 'Inactive')) | Active or Inactive. |
| `holiday_surcharge` | `NUMBER(10,2)` | CHECK (holiday_surcharge >= 0) | Additional rate applicable during holidays. |
| `minimum_stay_requirement` | `NUMBER(5)` | NOT NULL CHECK (minimum_stay_requirement > 0) | Minimum number of nights required for a pricing offer. |
| `pricing_priority` | `NUMBER(5)` | NOT NULL | Priority used when multiple pricing rules apply. |

## Relationships

`fk_hms_pricing_room_type` links `room_type_reference` to the unique `room_type_name` in [Room Types](00_room_types.md).

## Review notes

- pricing_period remains one text field to preserve the source field list; a machine-readable date range is unresolved.
- Rate selection, priority direction, and date overlap need an agreed business implementation.

## Handoff checklist

- [x] Base DDL matches the complete statement in the snapshot.
- [ ] Verify the maintained room-type foreign key in Oracle.
- [ ] Column list, constraints, and diagram are consistent.
- [ ] CREATE execution, applicable sample-data counts, and constraint tests are captured.
- [ ] Actual results and executing member are linked in the evidence index.

The [evidence index](../../docs/evidence/README.md) records the snapshot's CREATE output. Sample-data and constraint tests still need evidence.
