# Payments

**Table:** `hms_payments`  
**Recorded owner:** Nevan  
**Source:** `小组作业-20261126.pdf`, PDF pages 17-18.

**Status:** Owner-approved DDL matches the complete CREATE TABLE statement in the group PDF.

## Purpose

Automated billing, payment tracking, refunds, and financial reconciliation.

## Source and implementation

The existing DDL matches the PDF apart from whitespace introduced by page and line wrapping.

[Table SQL](../scripts/07_payments.sql)

## Fields

| Field | Oracle type | Default and constraints | Description |
|---|---|---|---|
| `payment_id` | `NUMBER` | GENERATED ALWAYS AS IDENTITY PRIMARY KEY | Unique identifier for each payment transaction. |
| `reservation_reference` | `NUMBER` | NOT NULL REFERENCES hms_reservations(reservation_id) | Identifies the reservation associated with payment. |
| `payment_amount` | `NUMBER(10,2)` | NOT NULL CHECK (payment_amount >= 0) | Amount paid by the guest. |
| `payment_method` | `VARCHAR2(30)` | NOT NULL | Cash, Debit, Credit, etc. |
| `transaction_timestamp` | `TIMESTAMP` | DEFAULT SYSTIMESTAMP NOT NULL | Date and time of payment. |
| `payment_status` | `VARCHAR2(30)` | NOT NULL CHECK (payment_status IN ('Pending', 'Completed', 'Failed', 'Refunded')) | Pending, Completed, Failed, or Refunded. |
| `refund_amount` | `NUMBER(10,2)` | CHECK (refund_amount >= 0) | Amount returned to the guest. |
| `transaction_reference` | `VARCHAR2(100)` | Nullable; no explicit default or other column constraint. | Payment transaction reference number. |
| `payment_type` | `VARCHAR2(30)` | NOT NULL CHECK (payment_type IN ('Deposit', 'Partial Payment', 'Final Payment', 'Refund')) | Deposit, Partial Payment, Final Payment, or Refund. |
| `outstanding_balance` | `NUMBER(10,2)` | CHECK (outstanding_balance >= 0) | Remaining amount payable for the reservation. |
| `payment_verification_status` | `VARCHAR2(50)` | NOT NULL | Indicates whether payment has been verified. |
| `refund_reason` | `VARCHAR2(4000)` | Nullable; no explicit default or other column constraint. | Reason for refund, if applicable. |

The types and constraints above describe the supplied DDL.

## Relationships

- `hms_payments` references `hms_reservations.reservation_id`.

## Review notes

- Page 18 starts with an incomplete alternative that checks payment method, defaults the refund to zero, and makes the transaction reference unique. The complete statement below it matches the owner-approved script and the screenshot on page 34.
- The group still needs to confirm the refund accounting convention.
- outstanding_balance is stored as described in the source; maintaining its consistency is not implemented here.

## Handoff checklist

- [x] Owner-approved DDL matches the complete statement in the snapshot.
- [ ] Column list, constraints, and diagram are consistent.
- [ ] CREATE execution, applicable sample-data counts, and constraint tests are captured.
- [ ] Actual results and executing member are linked in the evidence index.

The [evidence index](../../docs/evidence/README.md) records the snapshot's CREATE output. Sample-data and constraint tests still need evidence.
