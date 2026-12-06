/*
Group: TBD (confirm the registered group name)
Members: Malachi, Nevan, Jazeel, Wei (confirm full names and student IDs)
File: 00_room_types.sql
Table: hms_room_types
Status: Referenced by hms_rooms and hms_seasonal_pricing.
Prerequisites: None
Scope: Table definition and reference data.
*/
--DROP TABLE hms_room_types CASCADE CONSTRAINTS;
CREATE TABLE hms_room_types (
    room_type_id   NUMBER(5)    CONSTRAINT pk_hms_room_types PRIMARY KEY,
    room_type_name VARCHAR2(50) NOT NULL,
    CONSTRAINT uq_hms_room_type_name UNIQUE (room_type_name)
);

INSERT INTO hms_room_types (room_type_id, room_type_name) VALUES (1, 'Single');
INSERT INTO hms_room_types (room_type_id, room_type_name) VALUES (2, 'Double');
INSERT INTO hms_room_types (room_type_id, room_type_name) VALUES (3, 'Twin');
INSERT INTO hms_room_types (room_type_id, room_type_name) VALUES (4, 'Deluxe');
INSERT INTO hms_room_types (room_type_id, room_type_name) VALUES (5, 'Suite');

COMMIT;
