/*
Group: TBD (confirm the registered group name)
Members: Malachi, Nevan, Jazeel, Wei (confirm full names and student IDs)
File: 01_rooms.sql
Table: hms_rooms
Source: 小组作业-20261126.pdf, PDF page 11
Recorded table owner: Malachi
Status: HMS-prefixed DDL with a room-type foreign key and an internal allocation revision.
Provenance: Room fields come from the group PDF. The maintained DDL adds a room-type foreign key and allocation_revision.
Prerequisites: hms_room_types
Scope: table DDL only; no data, cleanup, triggers, or execution proof.
*/
--DROP TABLE hms_rooms CASCADE CONSTRAINTS;
CREATE TABLE hms_rooms ( 
    room_id               NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY, 
    room_number           VARCHAR2(20) NOT NULL UNIQUE, 
    room_type             VARCHAR2(50) NOT NULL, 
    baseline_daily_rate   NUMBER(10,2) NOT NULL CHECK (baseline_daily_rate >= 0), 
    operational_status    VARCHAR2(30) NOT NULL CHECK (operational_status IN ('Clean', 
'Occupied', 'Maintenance', 'Unavailable')), 
    room_capacity         NUMBER NOT NULL CHECK (room_capacity > 0), 
    amenities             VARCHAR2(1000), 
    room_readiness        VARCHAR2(30) NOT NULL CHECK (room_readiness IN ('Ready', 'Awaiting 
Cleaning', 'Awaiting Inspection')), 
    last_maintenance_date DATE, 
    maintenance_notes     VARCHAR2(4000),
    allocation_revision  NUMBER DEFAULT 0 NOT NULL,
    CONSTRAINT fk_hms_rooms_room_type FOREIGN KEY (room_type)
        REFERENCES hms_room_types (room_type_name)
);
