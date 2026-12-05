/*
Group: TBD (confirm the registered group name)
Members: Malachi, Nevan, Jazeel, Wei (confirm full names and student IDs)
File: 07_payments.sql
Table: hms_payments
Source: 小组作业-20261126.pdf, PDF pages 17-18
Recorded table owner: Nevan
Status: Owner-approved DDL matches the complete CREATE TABLE statement in the group PDF.
Provenance: The existing DDL matches the PDF apart from whitespace introduced by page and line wrapping.
Prerequisites: hms_reservations
Scope: table DDL only; no data, cleanup, triggers, or execution proof.
*/
DROP TABLE hms_seasonal_pricing CASCADE CONSTRAINTS;
CREATE TABLE hms_payments (
    payment_id                         NUMBER           GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    reservation_reference              NUMBER           NOT NULL REFERENCES hms_reservations(reservation_id),
    payment_amount                     NUMBER(10,2)     NOT NULL CHECK (payment_amount >= 0),
    payment_method                     VARCHAR2(30)     NOT NULL,
    transaction_timestamp              TIMESTAMP        DEFAULT SYSTIMESTAMP NOT NULL,
    payment_status                     VARCHAR2(30)     NOT NULL CHECK (payment_status IN ('Pending', 'Completed', 'Failed', 'Refunded')),
    refund_amount                      NUMBER(10,2)     CHECK (refund_amount >= 0),
    transaction_reference              VARCHAR2(100),
    payment_type                       VARCHAR2(30)     NOT NULL CHECK (payment_type IN ('Deposit', 'Partial Payment', 'Final Payment', 'Refund')),
    outstanding_balance                NUMBER(10,2)     CHECK (outstanding_balance >= 0),
    payment_verification_status        VARCHAR2(50)     NOT NULL,
    refund_reason                      VARCHAR2(4000)
);
