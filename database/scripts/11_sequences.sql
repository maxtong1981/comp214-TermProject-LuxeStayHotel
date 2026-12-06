/*
Group: TBD (confirm the registered group name)
Members: Malachi, Nevan, Jazeel, Wei (confirm full names and student IDs)
File: 11_sequences.sql
Scope: Internal payment transaction reference numbering.
*/
--DROP SEQUENCE hms_payment_ref_seq;
CREATE SEQUENCE hms_payment_ref_seq
    START WITH 10001
    INCREMENT BY 1
    NOCYCLE
    CACHE 20;
