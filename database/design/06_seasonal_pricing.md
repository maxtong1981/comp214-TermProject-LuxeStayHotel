# Seasonal Pricing

**Table:** `hms_seasonal_pricing`  
**Recorded owner:** Nevan  
**Source:** `小组作业-20261126.pdf`, PDF pages 16-17.

**Status:** Owner-approved DDL matches the complete CREATE TABLE statement in the group PDF.

## Purpose

Dynamic pricing, seasonal adjustments, and hotel revenue optimization.

## Source and implementation

The existing DDL matches the PDF apart from whitespace introduced by page and line wrapping.

[Table SQL](../scripts/06_seasonal_pricing.sql)

## Fields

| Field | Oracle type | Default and constraints | Description |
|---|---|---|---|
| `pricing_id` | `NUMBER` | GENERATED ALWAYS AS IDENTITY PRIMARY KEY | Unique identifier for each pricing rule. |
| `room_type_reference` | `VARCHAR2(50)` | NOT NULL | Identifies the room category to which the rule applies. |
| `season_name` | `VARCHAR2(50)` | NOT NULL | Peak, Off-Season, Holiday, etc. |
| `pricing_period` | `VARCHAR2(200)` | NOT NULL | Dates during which the pricing rule applies. |
| `seasonal_rate` | `NUMBER(10,2)` | NOT NULL CHECK (seasonal_rate >= 0) | Nightly rate applicable during the season. |
| `weekend_surcharge` | `NUMBER(10,2)` | CHECK (weekend_surcharge >= 0) | Additional amount charged for weekend stays. |
| `promotional_rate` | `NUMBER(10,2)` | CHECK (promotional_rate >= 0) | Special discounted rate during promotions. |
| `pricing_validity` | `VARCHAR2(20)` | NOT NULL CHECK (pricing_validity IN ('Active', 'Inactive')) | Active or Inactive. |
| `holiday_surcharge` | `NUMBER(10,2)` | CHECK (holiday_surcharge >= 0) | Additional rate applicable during holidays. |
| `minimum_stay_requirement` | `NUMBER(5)` | NOT NULL CHECK (minimum_stay_requirement > 0) | Minimum number of nights required for a pricing offer. |
| `pricing_priority` | `NUMBER(5)` | NOT NULL | Priority used when multiple pricing rules apply. |

The types and constraints above describe the supplied DDL.

## Relationships

No foreign key is declared in this CREATE TABLE statement.

## Review notes

- pricing_period remains one text field to preserve the source field list; a machine-readable date range is unresolved.
- room_type_reference is text matching the existing room_type representation. No foreign key is invented to the non-unique hms_rooms.room_type column.
- Rate selection, priority direction, date overlap, and category validation need an agreed business implementation.

## Handoff checklist

- [x] Owner-approved DDL matches the complete statement in the snapshot.
- [ ] Column list, constraints, and diagram are consistent.
- [ ] CREATE execution, applicable sample-data counts, and constraint tests are captured.
- [ ] Actual results and executing member are linked in the evidence index.

The [evidence index](../../docs/evidence/README.md) records the snapshot's CREATE output. Sample-data and constraint tests still need evidence.
