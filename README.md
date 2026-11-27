# LuxeStay — COMP214 Term Project

This repository contains the database design, SQL scripts, website source code, and supporting documents for our four-person group project.

LuxeStay is a hotel reservation and workforce management system covering room inventory, seasonal pricing, guest loyalty, reservations, employee management and POS billing.

**Group-document snapshot:** `小组作业-20261126.pdf` (2026-11-26). See the [ER diagram](database/design/er-diagram.md) and [execution evidence index](docs/evidence/README.md).

## Deliverables

| # | Deliverable | Filename pattern | Status |
|---|---|---|---|
| 1 | Schema and objects script | `GroupName_ProjectName_TermProject_Schema.sql` | |
| 2 | Demonstration script | `GroupName_ProjectName_TermProject_Demo.sql` | [Demo script](database/scripts/demo_core_schema.sql) |
| 3 | Project document (Word or PDF) | `GroupName_ProjectName_TermProject_Report.docx` | |
| 4 | Front-end source code, zipped (for the bonus) | `GroupName_ProjectName_TermProject_FrontEnd.zip` | |

## Table Inventory — Design, Script, Demo, Owner

The final schema contains the ten tables below, including room types and hotel charges.

| No. | Database table | Design | Create script | Demo script | Owner |
|---|---|---|---|---|---|
| 0 | `hms_room_types` | [00_room_types.md](database/design/00_room_types.md) | [00_room_types.sql](database/scripts/00_room_types.sql) | [01A](database/scripts/demo_core_schema.sql) | TBD |
| 1 | `hms_rooms` | [01_rooms.md](database/design/01_rooms.md) | [01_rooms.sql](database/scripts/01_rooms.sql) | [01B](database/scripts/demo_core_schema.sql) | Malachi |
| 2 | `hms_guests` | [02_guests.md](database/design/02_guests.md) | [02_guests.sql](database/scripts/02_guests.sql) | [01C](database/scripts/demo_core_schema.sql) | Malachi |
| 3 | `hms_reservations` | [03_reservations.md](database/design/03_reservations.md) | [03_reservations.sql](database/scripts/03_reservations.sql) | [01D](database/scripts/demo_core_schema.sql) | Malachi |
| 4 | `hms_room_allocations` | [04_room_allocations.md](database/design/04_room_allocations.md) | [04_room_allocations.sql](database/scripts/04_room_allocations.sql) | [01E](database/scripts/demo_core_schema.sql) | Wei |
| 5 | `hms_hotel_charges` | [05_hotel_charges.md](database/design/05_hotel_charges.md) | [05_hotel_charges.sql](database/scripts/05_hotel_charges.sql) | [01F](database/scripts/demo_core_schema.sql) | Wei |
| 6 | `hms_seasonal_pricing` | [06_seasonal_pricing.md](database/design/06_seasonal_pricing.md) | [06_seasonal_pricing.sql](database/scripts/06_seasonal_pricing.sql) | [01G](database/scripts/demo_core_schema.sql) | Nevan |
| 7 | `hms_payments` | [07_payments.md](database/design/07_payments.md) | [07_payments.sql](database/scripts/07_payments.sql) | [01H](database/scripts/demo_core_schema.sql) | Nevan |
| 8 | `hms_staff` | [08_staff.md](database/design/08_staff.md) | [08_staff.sql](database/scripts/08_staff.sql) | [01I](database/scripts/demo_core_schema.sql) | Jazeel |
| 10 | `hms_audit_logs` | [09_audit_logs.md](database/design/09_audit_logs.md) | [10_audit_logs.sql](database/scripts/10_audit_logs.sql) | [05A-05D](database/scripts/demo_core_schema.sql) | Jazeel |


## Programming Units — Ownership and Status

Covers brief sections 4.2-4.7 (10 of the project's 15 marks). Row order follows section 4; script numbering follows the execution order required by section 5.3, where functions precede procedures, which precede the package, which precedes triggers.

| Task | Detail | Owner | Script | Status |
|---|---|---|---|---|
| Sequence | At least one. Must be used to insert sample data **and** used to update table(s). Identity columns do not satisfy this. | Nevan | [`11_sequences.sql`](database/scripts/11_sequences.sql) | Implemented; Oracle verification pending |
| Index 1 | On a column the application actually searches; the report must name the search this index supports. | TBC | [`12_indexes.sql`](database/scripts/12_indexes.sql) | Implemented; Oracle verification pending |
| Index 2 | On a different searched column. Both indexes must back a real query and not duplicate each other. | TBC | [`12_indexes.sql`](database/scripts/12_indexes.sql) | Implemented; Oracle verification pending |
| Trigger 1 | `trg_hms_rooms_audit` logs room inserts, business-column updates and deletes. | Malachi | [`16_triggers.sql`](database/scripts/16_triggers.sql) | Implemented; Oracle verification pending |
| Trigger 2 | `trg_hms_allocation_no_overlap` blocks overlapping room allocations. | Malachi | [`16_triggers.sql`](database/scripts/16_triggers.sql) | Implemented; Oracle verification pending |
| Procedure 1 | Uses an explicit cursor and processes multiple rows; named exception section; business errors raised with `RAISE_APPLICATION_ERROR`. | Nevan / Jazeel, split TBC | [`14_procedures.sql`](database/scripts/14_procedures.sql) | Implemented; Oracle verification pending |
| Procedure 2 | Validates input before applying DML; named exception section relevant to the operation. `WHEN OTHERS THEN NULL` scores zero. | Nevan / Jazeel, split TBC | [`14_procedures.sql`](database/scripts/14_procedures.sql) | Implemented; Oracle verification pending |
| Function 1 | Returns a scalar derived from a query (count, total, average or status); every execution path reaches `RETURN`; has an exception section. | Nevan / Jazeel, split TBC | [`13_functions.sql`](database/scripts/13_functions.sql) | Implemented; Oracle verification pending |
| Function 2 | Called from the group's own code (trigger, procedure, view or check-style validation); every path reaches `RETURN`; has an exception section. | Nevan / Jazeel, split TBC | [`13_functions.sql`](database/scripts/13_functions.sql) | Implemented; Oracle verification pending |
| Package | Spec and body. Exposes 2 procedures and 2 functions. Spec declares a public variable or constant; body declares a private variable or subprogram that is actually used at run time; use `%TYPE` / `%ROWTYPE`; packaged subprograms need the same exception handling. | TBC | [`15_package.sql`](database/scripts/15_package.sql) | Implemented; Oracle verification pending |

## Sample Data and PL/SQL

Run the selected table scripts first, starting with the room type reference table. The fictional sample data assumes a clean schema.

1. [Sequences](database/scripts/11_sequences.sql) and [indexes](database/scripts/12_indexes.sql).
2. [Core sample data](database/scripts/12a_sample_data.sql) then [hotel charges data](database/scripts/12b_hotel_charges_data.sql).
3. [Functions](database/scripts/13_functions.sql), [procedures](database/scripts/14_procedures.sql), [package](database/scripts/15_package.sql), then [triggers](database/scripts/16_triggers.sql).

The sample scripts insert 14 payments and 10 rows in each of the other seven business tables, including hotel charges. The room type script supplies five reference rows. Room DML generates audit rows after trigger installation.

| Object | Behavior |
|---|---|
| `hms_payment_ref_seq` | Issues `PAY-` references for sample payment inserts and for an update to a completed payment. |
| `ix_hms_alloc_room_start` | Supports lookups by room in the allocation count and overlap check. |
| `ix_hms_payment_res_time` | Supports the payment history cursor's reservation filter and timestamp order. |
| `hms_room_stay_count` | Counts non-cancelled allocations. Room 101 has two. An unknown room raises `ORA-20101`. |
| `hms_payment_state` | Returns payment status and is called by the reference assignment procedure. An unknown payment raises `ORA-20102`. |
| `hms_list_res_payments` | Lists payments with an explicit cursor and returns the row count. The reservation for guest `DEMO-CAN-442` has two payments. An unknown reservation raises `ORA-20106`. |
| `hms_assign_payment_ref` | Assigns a sequence-generated reference to a completed payment with no reference. The final payment for guest `DEMO-CAN-442` is a success case. Pending payments and payments with existing references are rejected. The caller controls commit or rollback. |
| `hms_operations` | Exposes both procedures and both functions. Its private ID validation uses the public `c_min_id` constant. An invalid ID raises `ORA-20110`. |

[run_core_schema.sql](database/scripts/run_core_schema.sql) rebuilds the core schema. Each run drops the ten core tables and resets the payment reference sequence before creating objects and loading sample data. It also drops the retired `hms_housekeeping_attendance` table if it exists from an earlier run. Run it only against the test schema whose data you intend to reset. The runner stops before cleanup when it finds a foreign key from a table outside the reset scope. Oracle verification, evidence screenshots and the final submission files remain pending.

### Updating an earlier trial schema

If `hms_room_types` and its five seed rows already exist, run these statements once to install the foreign keys without rebuilding the tables. Oracle validates existing room types when each constraint is added. Resolve any unrecognized room type before retrying a failed statement.

```sql
ALTER TABLE hms_rooms ADD CONSTRAINT fk_hms_rooms_room_type
    FOREIGN KEY (room_type) REFERENCES hms_room_types (room_type_name);

ALTER TABLE hms_seasonal_pricing ADD CONSTRAINT fk_hms_pricing_room_type
    FOREIGN KEY (room_type_reference) REFERENCES hms_room_types (room_type_name);
```

## Contributions Recorded in the Group Document

| Member | Work listed on page 36 |
|---|---|
| Malachi | Triggers, rooms, guests, reservations and ER diagram |
| Nevan | Sequences, seasonal pricing and payments (tables and constraints), and possibly procedures and functions |
| Jazeel | Front end, staff, housekeeping and audit logs (tables and constraints), report, presentation, ER diagram, procedures and functions |
| Wei | Front end and tables (room allocations and hotel charges in the repository inventory) |

## Schema Decisions

Agreed by the table owners. Recorded here first, then applied to the SQL in `database/scripts/`.

| ID | Decision | Table | Implementation | Status |
|---|---|---|---|---|
| D1 | Use a dedicated room type reference table. | `hms_room_types` | Reference table and five seed rows. | Applied |
| D2 | Use the shared room type list for rooms and seasonal prices. | `hms_rooms`, `hms_seasonal_pricing` | Both room type columns reference the unique `hms_room_types.room_type_name`. | Applied |
| D3 | `amount_due` is to be calculated by a business-rule trigger rather than entered by hand. Until that trigger exists, values are entered manually. | `hms_hotel_charges` | New trigger | Pending |
| D4 | Block overlapping non-cancelled allocations for the same room. Allow adjoining stays. | `hms_room_allocations` | `trg_hms_allocation_no_overlap` | Implemented; Oracle verification pending |
| D5 | `pos_transaction_reference` is UNIQUE: one POS transaction produces one charge. Nullable, so unlinked charges are still allowed. | `hms_hotel_charges` | `CONSTRAINT uq_hms_charge_pos_txn UNIQUE` | Applied |
| D6 | `allocation_validation_status` is dropped. It duplicated `allocation_status` and carried no value list. | `hms_room_allocations` | Column removed | Applied |
| D7 | `pos_transaction_reference` stays a soft reference with no foreign key, because no POS table exists in the schema. | `hms_hotel_charges` | Report argument; no SQL change | Decided |
| D8 | *Open:* `applicable_discounts` in `hms_reservations` and `applicable_discount` in `hms_hotel_charges` need one spelling. | Both | TBC | Undecided |

### Consequences to plan for

- The core runner creates and loads `hms_room_types` before its dependent tables. The final schema keeps `hms_hotel_charges` and retires `hms_housekeeping_attendance`.
- Create the two maintained triggers after their tables. Each submitted trigger requires before, firing DML and after screenshots.
- On an existing schema created before this change, run `ALTER TABLE hms_rooms ADD (allocation_revision NUMBER DEFAULT 0 NOT NULL);` once before installing the triggers.
- **D6 breaks cross-references.** Any ER diagram, table description, or demonstration script that mentions `allocation_validation_status` has to be updated in the same pass.
- The [allocation trigger](database/scripts/16_triggers.sql) rejects conflicts with `ORA-20001`. The room revision lets it detect a concurrent allocation written after its read snapshot. Retry the transaction on `ORA-20002` or `ORA-08177`.

## Directory Structure

```text
.
├── database/
│   ├── design/
│   └── scripts/
├── docs/
│   ├── evidence/
│   └── submission/
├── website/
├── LICENSE
└── README.md
```

## Where to Put Files

| Location | Purpose | What to Store |
|---|---|---|
| `database/design/` | Database design documentation | ER diagram source files and exported images, table and column descriptions, constraints, business rules, and programming unit descriptions |
| `database/scripts/` | Executable database files | Setup and cleanup scripts, table definitions, sample data, sequences, indexes, functions, procedures, packages, triggers, and demonstration scripts |
| `docs/evidence/` | Evidence of execution | Screenshots and matching text output from database tests and website demonstrations |
| `docs/submission/` | Final submission files | Final schema script, demonstration script, report, and website source archive, using the filenames required by the assignment |
| `website/` | Website implementation | Website source code, assets, and configuration examples |
| [`website/README.md`](website/README.md) | Website setup instructions | Required tools, installation steps, local configuration, and instructions for starting the website |
| `README.md` | Main project guide | Project overview, directory guide, and links to important resources |
| `LICENSE` | Repository licensing terms | The license applicable to this repository |

## Working Guidelines

### Database Design and Scripts

- Keep design explanations in `database/design/` and executable SQL in `database/scripts/`.
- Update the relevant design documents whenever the database structure changes.
- Save both the editable ER diagram and an exported image for easy viewing.
- Document the script execution order in this README.
- Verify that the setup scripts work on a clean schema and can be run again.

### Execution Evidence

Run the [Demo script](database/scripts/demo_core_schema.sql) after rebuilding the core schema. See the [capture guide](docs/evidence/README.md#capturing-final-oracle-evidence) for the section order and expected results.

- Store screenshots and their matching text output together in `docs/evidence/`.
- Use descriptive filenames, such as `procedure-name_success.png` and `procedure-name_success.txt`.
- Follow the assignment’s screenshot requirements.
- Record the requirement demonstrated, object name, and member who performed the demonstration.

### Documentation and Contributions

- Record each member's completed work as it happens, including implementation, testing, documentation, and demonstrations.
- Describe actual contributions clearly; the contribution statement has to survive cross-examination at the presentation.
- If the report is edited in a shared online document, add its link below and use that document as the single working copy.

### Final Submission

- Use `docs/submission/` only for files prepared for submission.
- Continue development in the original folders, then refresh the submission files after verification.
- Check filenames and required deliverables against the assignment instructions before submitting.

### Shared Repository

- Pull the latest changes before starting work.
- Keep commits focused and use clear commit messages.
- Ask another member to review changes before merging them into `main`.
- Do not commit passwords, real credentials, local environment files, or generated dependency folders.

## Shared Resources

- **Working report:** To be added
- **Task board:** To be added
- **Submission deadline:** Confirm on the LMS
- **Presentation date:** Confirm on the LMS
- **Assignment brief:** [docs/COMP214_Term_Project_prof.Sarajlic.pdf](docs/COMP214_Term_Project_prof.Sarajlic.pdf)
- **Website setup:** [website/README.md](website/README.md)
