/*
Group: TBD (confirm the registered group name)
Members: Malachi, Nevan, Jazeel, Wei (confirm full names and student IDs)
File: 12b_hotel_charges_data.sql
Scope: Optional data when hotel charges remain in scope. Run after 12a_sample_data.sql.
*/

INSERT INTO hms_hotel_charges (
    reservation_reference, charge_type, quantity, billing_status, amount_due, unit_price,
    service_location, pos_transaction_reference, charge_description
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-442'),
    'Breakfast', 2, 'Billed', 36, 18, 'Restaurant', 'DEMO-POS-884', 'Breakfast buffet for two guests'
);
INSERT INTO hms_hotel_charges (
    reservation_reference, charge_type, quantity, billing_status, amount_due, unit_price,
    service_location, pos_transaction_reference, charge_description
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-443'),
    'Mini-bar', 1, 'Billed', 7, 7, 'Guest Room', 'DEMO-POS-885', 'Sparkling water and juice'
);
INSERT INTO hms_hotel_charges (
    reservation_reference, charge_type, quantity, billing_status, amount_due, unit_price,
    service_location, pos_transaction_reference, charge_description
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-444'),
    'Laundry', 2, 'Billed', 24, 12, 'Laundry', 'DEMO-POS-886', 'Same-day shirt cleaning'
);
INSERT INTO hms_hotel_charges (
    reservation_reference, charge_type, quantity, billing_status, amount_due, unit_price,
    service_location, pos_transaction_reference, charge_description
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-445'),
    'Parking', 2, 'Billed', 44, 22, 'Parking', 'DEMO-POS-887', 'Two nights of overnight parking'
);
INSERT INTO hms_hotel_charges (
    reservation_reference, charge_type, quantity, billing_status, amount_due, unit_price,
    service_location, pos_transaction_reference, charge_description
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-446'),
    'Spa', 1, 'Billed', 85, 85, 'Spa', 'DEMO-POS-888', '45-minute relaxation massage'
);
INSERT INTO hms_hotel_charges (
    reservation_reference, charge_type, quantity, billing_status, amount_due, unit_price,
    service_location, pos_transaction_reference, charge_description
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-442'),
    'Room Service', 1, 'Billed', 26, 26, 'Guest Room', 'DEMO-POS-889', 'Evening room-service meal'
);
INSERT INTO hms_hotel_charges (
    reservation_reference, charge_type, quantity, billing_status, amount_due, unit_price,
    service_location, pos_transaction_reference, charge_description
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-443'),
    'Restaurant', 2, 'Billed', 64, 32, 'Restaurant', 'DEMO-POS-890', 'Dinner main courses'
);
INSERT INTO hms_hotel_charges (
    reservation_reference, charge_type, quantity, billing_status, amount_due, unit_price,
    service_location, pos_transaction_reference, charge_description
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-444'),
    'Late Checkout', 1, 'Billed', 30, 30, 'Front Desk', 'DEMO-POS-891', 'Checkout extended to 3 p.m.'
);
INSERT INTO hms_hotel_charges (
    reservation_reference, charge_type, quantity, billing_status, amount_due, unit_price,
    service_location, pos_transaction_reference, charge_description
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-445'),
    'Parking', 1, 'Billed', 22, 22, 'Parking', 'DEMO-POS-892', 'One night of overnight parking'
);
INSERT INTO hms_hotel_charges (
    reservation_reference, charge_type, quantity, billing_status, amount_due, unit_price,
    service_location, pos_transaction_reference, charge_description
) VALUES (
    (SELECT r.reservation_id FROM hms_reservations r
     JOIN hms_guests g
     ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-446'),
    'Mini-bar', 2, 'Billed', 12, 6, 'Guest Room', 'DEMO-POS-893', 'Two minibar snacks'
);

COMMIT;
