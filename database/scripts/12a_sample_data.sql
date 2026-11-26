/*
Group: TBD (confirm the registered group name)
Members: Malachi, Nevan, Jazeel, Wei (confirm full names and student IDs)
File: 12a_sample_data.sql
Scope: Fictional data for a clean schema. Requires all core tables and 11_sequences.sql.
*/

-- hms_rooms
INSERT INTO hms_rooms (
    room_number, room_type, baseline_daily_rate, operational_status, room_capacity, room_readiness
) VALUES (
    '101', 'Single', 129, 'Clean', 1, 'Ready'
);
INSERT INTO hms_rooms (
    room_number, room_type, baseline_daily_rate, operational_status, room_capacity, room_readiness
) VALUES (
    '102', 'Double', 159, 'Clean', 2, 'Ready'
);
INSERT INTO hms_rooms (
    room_number, room_type, baseline_daily_rate, operational_status, room_capacity, room_readiness
) VALUES (
    '103', 'Twin', 149, 'Clean', 2, 'Ready'
);
INSERT INTO hms_rooms (
    room_number, room_type, baseline_daily_rate, operational_status, room_capacity, room_readiness
) VALUES (
    '104', 'Deluxe', 199, 'Clean', 3, 'Ready'
);
INSERT INTO hms_rooms (
    room_number, room_type, baseline_daily_rate, operational_status, room_capacity, room_readiness
) VALUES (
    '105', 'Suite', 269, 'Clean', 4, 'Ready'
);
INSERT INTO hms_rooms (
    room_number, room_type, baseline_daily_rate, operational_status, room_capacity, room_readiness
) VALUES (
    '106', 'Single', 119, 'Clean', 1, 'Ready'
);
INSERT INTO hms_rooms (
    room_number, room_type, baseline_daily_rate, operational_status, room_capacity, room_readiness
) VALUES (
    '107', 'Double', 165, 'Clean', 2, 'Ready'
);
INSERT INTO hms_rooms (
    room_number, room_type, baseline_daily_rate, operational_status, room_capacity, room_readiness
) VALUES (
    '108', 'Twin', 155, 'Clean', 2, 'Ready'
);
INSERT INTO hms_rooms (
    room_number, room_type, baseline_daily_rate, operational_status, room_capacity, room_readiness
) VALUES (
    '109', 'Deluxe', 209, 'Maintenance', 3, 'Awaiting Inspection'
);
INSERT INTO hms_rooms (
    room_number, room_type, baseline_daily_rate, operational_status, room_capacity, room_readiness
) VALUES (
    '110', 'Suite', 289, 'Clean', 4, 'Ready'
);

-- hms_guests
INSERT INTO hms_guests (
    profile_names, passport_id, contact_information, vip_loyalty_status, loyalty_points, membership_level
) VALUES (
    'Amelia Chen', 'DEMO-CAN-442', 'amelia.chen@example.com', 'Regular', 140, 'Silver'
);
INSERT INTO hms_guests (
    profile_names, passport_id, contact_information, vip_loyalty_status, loyalty_points, membership_level
) VALUES (
    'Marc Dubois', 'DEMO-CAN-443', 'marc.dubois@example.com', 'Regular', 480, 'Gold'
);
INSERT INTO hms_guests (
    profile_names, passport_id, contact_information, vip_loyalty_status, loyalty_points, membership_level
) VALUES (
    'Priya Shah', 'DEMO-CAN-444', 'priya.shah@example.com', 'Regular', 70, 'Silver'
);
INSERT INTO hms_guests (
    profile_names, passport_id, contact_information, vip_loyalty_status, loyalty_points, membership_level
) VALUES (
    'Lucas Pereira', 'DEMO-CAN-445', 'lucas.pereira@example.com', 'Regular', 910, 'Gold'
);
INSERT INTO hms_guests (
    profile_names, passport_id, contact_information, vip_loyalty_status, loyalty_points, membership_level
) VALUES (
    'Hana Kim', 'DEMO-CAN-446', 'hana.kim@example.com', 'VIP', 2450, 'Platinum'
);
INSERT INTO hms_guests (
    profile_names, passport_id, contact_information, vip_loyalty_status, loyalty_points, membership_level
) VALUES (
    'Sofia Alvarez', 'DEMO-CAN-447', 'sofia.alvarez@example.com', 'Regular', 200, 'Silver'
);
INSERT INTO hms_guests (
    profile_names, passport_id, contact_information, vip_loyalty_status, loyalty_points, membership_level
) VALUES (
    'Noah Bennett', 'DEMO-CAN-448', 'noah.bennett@example.com', 'Regular', 545, 'Gold'
);
INSERT INTO hms_guests (
    profile_names, passport_id, contact_information, vip_loyalty_status, loyalty_points, membership_level
) VALUES (
    'Leila Haddad', 'DEMO-CAN-449', 'leila.haddad@example.com', 'VIP', 3250, 'Platinum'
);
INSERT INTO hms_guests (
    profile_names, passport_id, contact_information, vip_loyalty_status, loyalty_points, membership_level
) VALUES (
    'Isabelle Wang', 'DEMO-CAN-450', 'isabelle.wang@example.com', 'Regular', 120, 'Silver'
);
INSERT INTO hms_guests (
    profile_names, passport_id, contact_information, vip_loyalty_status, loyalty_points, membership_level
) VALUES (
    'Daniel Okafor', 'DEMO-CAN-451', 'daniel.okafor@example.com', 'Regular', 680, 'Gold'
);

-- hms_reservations
INSERT INTO hms_reservations (
    guest_reference, check_in_date, check_out_date, reservation_status, total_deposit_paid,
    booking_source, total_reservation_amount, booking_validation_status
) VALUES (
    (SELECT guest_id FROM hms_guests WHERE passport_id = 'DEMO-CAN-442'), DATE '2026-11-02',
    DATE '2026-11-04', 'Checked-Out', 80, 'Website', 258, 'Validated'
);
INSERT INTO hms_reservations (
    guest_reference, check_in_date, check_out_date, reservation_status, total_deposit_paid,
    booking_source, total_reservation_amount, booking_validation_status
) VALUES (
    (SELECT guest_id FROM hms_guests WHERE passport_id = 'DEMO-CAN-443'), DATE '2026-11-04',
    DATE '2026-11-07', 'Checked-Out', 95, 'Phone', 387, 'Validated'
);
INSERT INTO hms_reservations (
    guest_reference, check_in_date, check_out_date, reservation_status, total_deposit_paid,
    booking_source, total_reservation_amount, booking_validation_status
) VALUES (
    (SELECT guest_id FROM hms_guests WHERE passport_id = 'DEMO-CAN-444'), DATE '2026-11-06',
    DATE '2026-11-08', 'Checked-Out', 100, 'Website', 318, 'Validated'
);
INSERT INTO hms_reservations (
    guest_reference, check_in_date, check_out_date, reservation_status, total_deposit_paid,
    booking_source, total_reservation_amount, booking_validation_status
) VALUES (
    (SELECT guest_id FROM hms_guests WHERE passport_id = 'DEMO-CAN-445'), DATE '2026-11-08',
    DATE '2026-11-10', 'Checked-Out', 100, 'Walk-in', 298, 'Validated'
);
INSERT INTO hms_reservations (
    guest_reference, check_in_date, check_out_date, reservation_status, total_deposit_paid,
    booking_source, total_reservation_amount, booking_validation_status
) VALUES (
    (SELECT guest_id FROM hms_guests WHERE passport_id = 'DEMO-CAN-446'), DATE '2026-11-10',
    DATE '2026-11-13', 'Checked-Out', 125, 'Website', 597, 'Validated'
);
INSERT INTO hms_reservations (
    guest_reference, check_in_date, check_out_date, reservation_status, total_deposit_paid,
    booking_source, total_reservation_amount, booking_validation_status
) VALUES (
    (SELECT guest_id FROM hms_guests WHERE passport_id = 'DEMO-CAN-447'), DATE '2026-11-16',
    DATE '2026-11-18', 'Confirmed', 0, 'Phone', 538, 'Validated'
);
INSERT INTO hms_reservations (
    guest_reference, check_in_date, check_out_date, reservation_status, total_deposit_paid,
    booking_source, total_reservation_amount, booking_validation_status
) VALUES (
    (SELECT guest_id FROM hms_guests WHERE passport_id = 'DEMO-CAN-448'), DATE '2026-11-18',
    DATE '2026-11-20', 'Booked', 0, 'Website', 238, 'Pending'
);
INSERT INTO hms_reservations (
    guest_reference, check_in_date, check_out_date, reservation_status, total_deposit_paid,
    booking_source, total_reservation_amount, booking_validation_status
) VALUES (
    (SELECT guest_id FROM hms_guests WHERE passport_id = 'DEMO-CAN-449'), DATE '2026-11-20',
    DATE '2026-11-23', 'Confirmed', 0, 'Website', 495, 'Validated'
);
INSERT INTO hms_reservations (
    guest_reference, check_in_date, check_out_date, reservation_status, total_deposit_paid,
    booking_source, total_reservation_amount, booking_validation_status
) VALUES (
    (SELECT guest_id FROM hms_guests WHERE passport_id = 'DEMO-CAN-450'), DATE '2026-11-22',
    DATE '2026-11-24', 'Confirmed', 0, 'Phone', 310, 'Validated'
);
INSERT INTO hms_reservations (
    guest_reference, check_in_date, check_out_date, reservation_status, total_deposit_paid,
    booking_source, total_reservation_amount, booking_validation_status
) VALUES (
    (SELECT guest_id FROM hms_guests WHERE passport_id = 'DEMO-CAN-451'), DATE '2026-11-24',
    DATE '2026-11-25', 'Booked', 0, 'Website', 209, 'Pending'
);

-- hms_room_allocations
INSERT INTO hms_room_allocations (
    reservation_reference, room_reference, allocation_start_date, allocation_end_date, allocation_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-442'),
    (SELECT room_id FROM hms_rooms WHERE room_number = '101'), DATE '2026-11-02', DATE '2026-11-04',
    'Completed'
);
INSERT INTO hms_room_allocations (
    reservation_reference, room_reference, allocation_start_date, allocation_end_date, allocation_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-443'),
    (SELECT room_id FROM hms_rooms WHERE room_number = '101'), DATE '2026-11-04', DATE '2026-11-07',
    'Completed'
);
INSERT INTO hms_room_allocations (
    reservation_reference, room_reference, allocation_start_date, allocation_end_date, allocation_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-444'),
    (SELECT room_id FROM hms_rooms WHERE room_number = '102'), DATE '2026-11-06', DATE '2026-11-08',
    'Completed'
);
INSERT INTO hms_room_allocations (
    reservation_reference, room_reference, allocation_start_date, allocation_end_date, allocation_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-445'),
    (SELECT room_id FROM hms_rooms WHERE room_number = '103'), DATE '2026-11-08', DATE '2026-11-10',
    'Completed'
);
INSERT INTO hms_room_allocations (
    reservation_reference, room_reference, allocation_start_date, allocation_end_date, allocation_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-446'),
    (SELECT room_id FROM hms_rooms WHERE room_number = '104'), DATE '2026-11-10', DATE '2026-11-13',
    'Completed'
);
INSERT INTO hms_room_allocations (
    reservation_reference, room_reference, allocation_start_date, allocation_end_date, allocation_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-447'),
    (SELECT room_id FROM hms_rooms WHERE room_number = '105'), DATE '2026-11-16', DATE '2026-11-18',
    'Active'
);
INSERT INTO hms_room_allocations (
    reservation_reference, room_reference, allocation_start_date, allocation_end_date, allocation_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-448'),
    (SELECT room_id FROM hms_rooms WHERE room_number = '106'), DATE '2026-11-18', DATE '2026-11-20',
    'Active'
);
INSERT INTO hms_room_allocations (
    reservation_reference, room_reference, allocation_start_date, allocation_end_date, allocation_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-449'),
    (SELECT room_id FROM hms_rooms WHERE room_number = '107'), DATE '2026-11-20', DATE '2026-11-23',
    'Active'
);
INSERT INTO hms_room_allocations (
    reservation_reference, room_reference, allocation_start_date, allocation_end_date, allocation_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-450'),
    (SELECT room_id FROM hms_rooms WHERE room_number = '108'), DATE '2026-11-22', DATE '2026-11-24',
    'Active'
);
INSERT INTO hms_room_allocations (
    reservation_reference, room_reference, allocation_start_date, allocation_end_date, allocation_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-451'),
    (SELECT room_id FROM hms_rooms WHERE room_number = '109'), DATE '2026-11-24', DATE '2026-11-25',
    'Active'
);

-- hms_seasonal_pricing
INSERT INTO hms_seasonal_pricing (
    room_type_reference, season_name, pricing_period, seasonal_rate, weekend_surcharge, pricing_validity,
    holiday_surcharge, minimum_stay_requirement, pricing_priority
) VALUES (
    'Single', 'Winter Weekends', '2026-12-01 to 2027-02-28', 144, 20, 'Active', 0, 2, 10
);
INSERT INTO hms_seasonal_pricing (
    room_type_reference, season_name, pricing_period, seasonal_rate, weekend_surcharge, pricing_validity,
    holiday_surcharge, minimum_stay_requirement, pricing_priority
) VALUES (
    'Single', 'Holiday Peak', '2026-12-24 to 2027-01-02', 179, 0, 'Active', 25, 2, 20
);
INSERT INTO hms_seasonal_pricing (
    room_type_reference, season_name, pricing_period, seasonal_rate, weekend_surcharge, pricing_validity,
    holiday_surcharge, minimum_stay_requirement, pricing_priority
) VALUES (
    'Double', 'Winter Weekends', '2026-12-01 to 2027-02-28', 174, 25, 'Active', 0, 2, 10
);
INSERT INTO hms_seasonal_pricing (
    room_type_reference, season_name, pricing_period, seasonal_rate, weekend_surcharge, pricing_validity,
    holiday_surcharge, minimum_stay_requirement, pricing_priority
) VALUES (
    'Double', 'Holiday Peak', '2026-12-24 to 2027-01-02', 209, 0, 'Active', 30, 2, 20
);
INSERT INTO hms_seasonal_pricing (
    room_type_reference, season_name, pricing_period, seasonal_rate, weekend_surcharge, pricing_validity,
    holiday_surcharge, minimum_stay_requirement, pricing_priority
) VALUES (
    'Twin', 'Winter Weekends', '2026-12-01 to 2027-02-28', 164, 30, 'Active', 0, 2, 10
);
INSERT INTO hms_seasonal_pricing (
    room_type_reference, season_name, pricing_period, seasonal_rate, weekend_surcharge, pricing_validity,
    holiday_surcharge, minimum_stay_requirement, pricing_priority
) VALUES (
    'Twin', 'Holiday Peak', '2026-12-24 to 2027-01-02', 199, 0, 'Active', 35, 2, 20
);
INSERT INTO hms_seasonal_pricing (
    room_type_reference, season_name, pricing_period, seasonal_rate, weekend_surcharge, pricing_validity,
    holiday_surcharge, minimum_stay_requirement, pricing_priority
) VALUES (
    'Deluxe', 'Winter Weekends', '2026-12-01 to 2027-02-28', 214, 35, 'Active', 0, 2, 10
);
INSERT INTO hms_seasonal_pricing (
    room_type_reference, season_name, pricing_period, seasonal_rate, weekend_surcharge, pricing_validity,
    holiday_surcharge, minimum_stay_requirement, pricing_priority
) VALUES (
    'Deluxe', 'Holiday Peak', '2026-12-24 to 2027-01-02', 249, 0, 'Active', 40, 2, 20
);
INSERT INTO hms_seasonal_pricing (
    room_type_reference, season_name, pricing_period, seasonal_rate, weekend_surcharge, pricing_validity,
    holiday_surcharge, minimum_stay_requirement, pricing_priority
) VALUES (
    'Suite', 'Winter Weekends', '2026-12-01 to 2027-02-28', 284, 40, 'Active', 0, 2, 10
);
INSERT INTO hms_seasonal_pricing (
    room_type_reference, season_name, pricing_period, seasonal_rate, weekend_surcharge, pricing_validity,
    holiday_surcharge, minimum_stay_requirement, pricing_priority
) VALUES (
    'Suite', 'Holiday Peak', '2026-12-24 to 2027-01-02', 319, 0, 'Active', 45, 2, 20
);

-- hms_payments
INSERT INTO hms_payments (
    reservation_reference, payment_amount, payment_method, transaction_timestamp, payment_status,
    transaction_reference, payment_type, payment_verification_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-442'),
    80, 'Credit', TIMESTAMP '2026-11-01 13:15:00', 'Completed',
    'PAY-' || TO_CHAR(hms_payment_ref_seq.NEXTVAL, 'TM9'), 'Deposit', 'Verified'
);
INSERT INTO hms_payments (
    reservation_reference, payment_amount, payment_method, transaction_timestamp, payment_status,
    transaction_reference, payment_type, payment_verification_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-442'),
    178, 'Debit', TIMESTAMP '2026-11-04 09:35:00', 'Completed', NULL, 'Final Payment', 'Verified'
);
INSERT INTO hms_payments (
    reservation_reference, payment_amount, payment_method, transaction_timestamp, payment_status,
    transaction_reference, payment_type, payment_verification_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-443'),
    95, 'Credit', TIMESTAMP '2026-11-03 14:30:00', 'Completed',
    'PAY-' || TO_CHAR(hms_payment_ref_seq.NEXTVAL, 'TM9'), 'Deposit', 'Verified'
);
INSERT INTO hms_payments (
    reservation_reference, payment_amount, payment_method, transaction_timestamp, payment_status,
    transaction_reference, payment_type, payment_verification_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-444'),
    100, 'Debit', TIMESTAMP '2026-11-05 14:30:00', 'Completed',
    'PAY-' || TO_CHAR(hms_payment_ref_seq.NEXTVAL, 'TM9'), 'Deposit', 'Verified'
);
INSERT INTO hms_payments (
    reservation_reference, payment_amount, payment_method, transaction_timestamp, payment_status,
    transaction_reference, payment_type, payment_verification_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-445'),
    100, 'Cash', TIMESTAMP '2026-11-07 14:30:00', 'Completed', NULL, 'Deposit', 'Verified'
);
INSERT INTO hms_payments (
    reservation_reference, payment_amount, payment_method, transaction_timestamp, payment_status,
    transaction_reference, payment_type, payment_verification_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-446'),
    125, 'Credit', TIMESTAMP '2026-11-09 14:30:00', 'Completed',
    'PAY-' || TO_CHAR(hms_payment_ref_seq.NEXTVAL, 'TM9'), 'Deposit', 'Verified'
);
INSERT INTO hms_payments (
    reservation_reference, payment_amount, payment_method, transaction_timestamp, payment_status,
    transaction_reference, payment_type, payment_verification_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-447'),
    100, 'Credit', TIMESTAMP '2026-11-15 10:10:00', 'Pending', NULL, 'Deposit', 'Pending'
);
INSERT INTO hms_payments (
    reservation_reference, payment_amount, payment_method, transaction_timestamp, payment_status,
    transaction_reference, payment_type, payment_verification_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-448'),
    80, 'Credit', TIMESTAMP '2026-11-17 10:10:00', 'Pending', NULL, 'Deposit', 'Pending'
);
INSERT INTO hms_payments (
    reservation_reference, payment_amount, payment_method, transaction_timestamp, payment_status,
    transaction_reference, payment_type, payment_verification_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-449'),
    100, 'Credit', TIMESTAMP '2026-11-19 10:10:00', 'Pending', NULL, 'Deposit', 'Pending'
);
INSERT INTO hms_payments (
    reservation_reference, payment_amount, payment_method, transaction_timestamp, payment_status,
    transaction_reference, payment_type, payment_verification_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-450'),
    120, 'Credit', TIMESTAMP '2026-11-21 10:10:00', 'Pending', NULL, 'Deposit', 'Pending'
);
INSERT INTO hms_payments (
    reservation_reference, payment_amount, payment_method, transaction_timestamp, payment_status,
    transaction_reference, payment_type, payment_verification_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-443'),
    292, 'Credit', TIMESTAMP '2026-11-07 09:30:00', 'Completed',
    'PAY-' || TO_CHAR(hms_payment_ref_seq.NEXTVAL, 'TM9'), 'Final Payment', 'Verified'
);
INSERT INTO hms_payments (
    reservation_reference, payment_amount, payment_method, transaction_timestamp, payment_status,
    transaction_reference, payment_type, payment_verification_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-444'),
    218, 'Credit', TIMESTAMP '2026-11-08 09:30:00', 'Completed',
    'PAY-' || TO_CHAR(hms_payment_ref_seq.NEXTVAL, 'TM9'), 'Final Payment', 'Verified'
);
INSERT INTO hms_payments (
    reservation_reference, payment_amount, payment_method, transaction_timestamp, payment_status,
    transaction_reference, payment_type, payment_verification_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-445'),
    198, 'Credit', TIMESTAMP '2026-11-10 09:30:00', 'Completed',
    'PAY-' || TO_CHAR(hms_payment_ref_seq.NEXTVAL, 'TM9'), 'Final Payment', 'Verified'
);
INSERT INTO hms_payments (
    reservation_reference, payment_amount, payment_method, transaction_timestamp, payment_status,
    transaction_reference, payment_type, payment_verification_status
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-446'),
    472, 'Credit', TIMESTAMP '2026-11-13 09:30:00', 'Completed',
    'PAY-' || TO_CHAR(hms_payment_ref_seq.NEXTVAL, 'TM9'), 'Final Payment', 'Verified'
);

-- hms_staff
INSERT INTO hms_staff (
    employee_name, job_role, department, employment_status, hire_date, supervisor_reference
) VALUES (
    'Morgan Blake', 'Operations Manager', 'Operations', 'Active', DATE '2025-01-10', NULL
);
INSERT INTO hms_staff (
    employee_name, job_role, department, employment_status, hire_date, supervisor_reference
) VALUES (
    'Tessa Martin', 'Housekeeping Supervisor', 'Housekeeping', 'Active', DATE '2025-01-11',
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Morgan Blake')
);
INSERT INTO hms_staff (
    employee_name, job_role, department, employment_status, hire_date, supervisor_reference
) VALUES (
    'Evan Clarke', 'Room Attendant', 'Housekeeping', 'Active', DATE '2025-01-12',
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Tessa Martin')
);
INSERT INTO hms_staff (
    employee_name, job_role, department, employment_status, hire_date, supervisor_reference
) VALUES (
    'Riya Patel', 'Room Attendant', 'Housekeeping', 'Active', DATE '2025-02-13',
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Tessa Martin')
);
INSERT INTO hms_staff (
    employee_name, job_role, department, employment_status, hire_date, supervisor_reference
) VALUES (
    'Samir Roy', 'Room Attendant', 'Housekeeping', 'Active', DATE '2025-02-14',
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Tessa Martin')
);
INSERT INTO hms_staff (
    employee_name, job_role, department, employment_status, hire_date, supervisor_reference
) VALUES (
    'Mei Rivers', 'Room Inspector', 'Housekeeping', 'Active', DATE '2025-02-15',
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Tessa Martin')
);
INSERT INTO hms_staff (
    employee_name, job_role, department, employment_status, hire_date, supervisor_reference
) VALUES (
    'Avery Foster', 'Front Desk Lead', 'Front Desk', 'Active', DATE '2025-03-16',
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Morgan Blake')
);
INSERT INTO hms_staff (
    employee_name, job_role, department, employment_status, hire_date, supervisor_reference
) VALUES (
    'Jules Wilson', 'Receptionist', 'Front Desk', 'Active', DATE '2025-03-17',
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Avery Foster')
);
INSERT INTO hms_staff (
    employee_name, job_role, department, employment_status, hire_date, supervisor_reference
) VALUES (
    'Renee Moreau', 'Maintenance Technician', 'Maintenance', 'Active', DATE '2025-03-18',
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Morgan Blake')
);
INSERT INTO hms_staff (
    employee_name, job_role, department, employment_status, hire_date, supervisor_reference
) VALUES (
    'Olivia Green', 'Night Auditor', 'Finance', 'Active', DATE '2025-04-19',
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Morgan Blake')
);

-- hms_housekeeping_attendance
INSERT INTO hms_housekeeping_attendance (
    room_reference, assigned_staff_reference, cleaning_schedule, cleaning_status, completion_timestamp,
    inspection_status, room_readiness, employee_attendance, shift_assignment, attendance_date,
    task_priority
) VALUES (
    (SELECT room_id FROM hms_rooms WHERE room_number = '101'),
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Evan Clarke'),
    TIMESTAMP '2026-11-17 09:00:00', 'Completed', TIMESTAMP '2026-11-17 09:55:00', 'Passed', 'Ready',
    'Present', 'Morning', DATE '2026-11-17', 'Normal'
);
INSERT INTO hms_housekeeping_attendance (
    room_reference, assigned_staff_reference, cleaning_schedule, cleaning_status, completion_timestamp,
    inspection_status, room_readiness, employee_attendance, shift_assignment, attendance_date,
    task_priority
) VALUES (
    (SELECT room_id FROM hms_rooms WHERE room_number = '102'),
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Riya Patel'), TIMESTAMP '2026-11-17 11:00:00',
    'Completed', TIMESTAMP '2026-11-17 11:50:00', 'Passed', 'Ready', 'Present', 'Morning',
    DATE '2026-11-17', 'Normal'
);
INSERT INTO hms_housekeeping_attendance (
    room_reference, assigned_staff_reference, cleaning_schedule, cleaning_status, completion_timestamp,
    inspection_status, room_readiness, employee_attendance, shift_assignment, attendance_date,
    task_priority
) VALUES (
    (SELECT room_id FROM hms_rooms WHERE room_number = '103'),
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Samir Roy'), TIMESTAMP '2026-11-18 09:00:00',
    'Completed', TIMESTAMP '2026-11-18 09:55:00', 'Passed', 'Ready', 'Present', 'Morning',
    DATE '2026-11-18', 'Normal'
);
INSERT INTO hms_housekeeping_attendance (
    room_reference, assigned_staff_reference, cleaning_schedule, cleaning_status, completion_timestamp,
    inspection_status, room_readiness, employee_attendance, shift_assignment, attendance_date,
    task_priority
) VALUES (
    (SELECT room_id FROM hms_rooms WHERE room_number = '104'),
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Mei Rivers'), TIMESTAMP '2026-11-18 11:00:00',
    'Completed', TIMESTAMP '2026-11-18 11:50:00', 'Passed', 'Ready', 'Present', 'Morning',
    DATE '2026-11-18', 'Normal'
);
INSERT INTO hms_housekeeping_attendance (
    room_reference, assigned_staff_reference, cleaning_schedule, cleaning_status, completion_timestamp,
    inspection_status, room_readiness, employee_attendance, shift_assignment, attendance_date,
    task_priority
) VALUES (
    (SELECT room_id FROM hms_rooms WHERE room_number = '105'),
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Evan Clarke'),
    TIMESTAMP '2026-11-19 09:00:00', 'Completed', TIMESTAMP '2026-11-19 09:55:00', 'Passed', 'Ready',
    'Present', 'Morning', DATE '2026-11-19', 'Normal'
);
INSERT INTO hms_housekeeping_attendance (
    room_reference, assigned_staff_reference, cleaning_schedule, cleaning_status, completion_timestamp,
    inspection_status, room_readiness, employee_attendance, shift_assignment, attendance_date,
    task_priority
) VALUES (
    (SELECT room_id FROM hms_rooms WHERE room_number = '106'),
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Riya Patel'), TIMESTAMP '2026-11-19 11:00:00',
    'Completed', TIMESTAMP '2026-11-19 11:50:00', 'Passed', 'Ready', 'Present', 'Morning',
    DATE '2026-11-19', 'Normal'
);
INSERT INTO hms_housekeeping_attendance (
    room_reference, assigned_staff_reference, cleaning_schedule, cleaning_status, completion_timestamp,
    inspection_status, room_readiness, employee_attendance, shift_assignment, attendance_date,
    task_priority
) VALUES (
    (SELECT room_id FROM hms_rooms WHERE room_number = '107'),
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Samir Roy'), TIMESTAMP '2026-11-20 09:00:00',
    'Pending', NULL, 'Pending', 'Awaiting Cleaning', NULL, 'Morning', DATE '2026-11-20', 'Normal'
);
INSERT INTO hms_housekeeping_attendance (
    room_reference, assigned_staff_reference, cleaning_schedule, cleaning_status, completion_timestamp,
    inspection_status, room_readiness, employee_attendance, shift_assignment, attendance_date,
    task_priority
) VALUES (
    (SELECT room_id FROM hms_rooms WHERE room_number = '108'),
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Mei Rivers'), TIMESTAMP '2026-11-20 11:00:00',
    'Pending', NULL, 'Pending', 'Awaiting Cleaning', NULL, 'Morning', DATE '2026-11-20', 'Normal'
);
INSERT INTO hms_housekeeping_attendance (
    room_reference, assigned_staff_reference, cleaning_schedule, cleaning_status, completion_timestamp,
    inspection_status, room_readiness, employee_attendance, shift_assignment, attendance_date,
    task_priority
) VALUES (
    (SELECT room_id FROM hms_rooms WHERE room_number = '109'),
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Evan Clarke'),
    TIMESTAMP '2026-11-21 09:00:00', 'Pending', NULL, 'Pending', 'Awaiting Cleaning', NULL, 'Morning',
    DATE '2026-11-21', 'Urgent'
);
INSERT INTO hms_housekeeping_attendance (
    room_reference, assigned_staff_reference, cleaning_schedule, cleaning_status, completion_timestamp,
    inspection_status, room_readiness, employee_attendance, shift_assignment, attendance_date,
    task_priority
) VALUES (
    (SELECT room_id FROM hms_rooms WHERE room_number = '110'),
    (SELECT staff_id FROM hms_staff WHERE employee_name = 'Riya Patel'), TIMESTAMP '2026-11-21 11:00:00',
    'Pending', NULL, 'Pending', 'Awaiting Cleaning', NULL, 'Morning', DATE '2026-11-21', 'Normal'
);

COMMIT;
