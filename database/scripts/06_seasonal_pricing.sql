/*
Group: TBD (confirm the registered group name)
Members: Malachi, Nevan, Jazeel, Wei (confirm full names and student IDs)
File: 06_seasonal_pricing.sql
Table: hms_seasonal_pricing
Source: 小组作业-20261126.pdf, PDF pages 16-17
Recorded table owner: Nevan
Status: Owner-approved DDL matches the complete CREATE TABLE statement in the group PDF.
Provenance: The existing DDL matches the PDF apart from whitespace introduced by page and line wrapping.
Prerequisites: None outside this table
Scope: table DDL only; no data, cleanup, triggers, or execution proof.
*/

CREATE TABLE hms_seasonal_pricing (
    pricing_id                         NUMBER           GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    room_type_reference                VARCHAR2(50)     NOT NULL,
    season_name                        VARCHAR2(50)     NOT NULL,
    pricing_period                     VARCHAR2(200)    NOT NULL,
    seasonal_rate                      NUMBER(10,2)     NOT NULL CHECK (seasonal_rate >= 0),
    weekend_surcharge                  NUMBER(10,2)     CHECK (weekend_surcharge >= 0),
    promotional_rate                   NUMBER(10,2)     CHECK (promotional_rate >= 0),
    pricing_validity                   VARCHAR2(20)     NOT NULL CHECK (pricing_validity IN ('Active', 'Inactive')),
    holiday_surcharge                  NUMBER(10,2)     CHECK (holiday_surcharge >= 0),
    minimum_stay_requirement           NUMBER(5)        NOT NULL CHECK (minimum_stay_requirement > 0),
    pricing_priority                   NUMBER(5)        NOT NULL
);
