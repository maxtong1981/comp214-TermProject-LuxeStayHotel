# LuxeStay Oracle Demo

The Express server serves three local pages. **Reservations** shows guest stays, room assignments, seasonal room rates and payments. **Room operations** shows room inventory, housekeeping, and audit records. **Staff directory** manages employee records.

## Run on Windows

Use Node.js 22 or later. From this directory in PowerShell, install dependencies and copy the configuration template if you do not already have a local configuration.

```powershell
npm.cmd ci
Copy-Item .env.example .env
```

Set `ORACLE_USER`, `ORACLE_PASSWORD` and `ORACLE_CONNECT_STRING` in `.env`. The connection string uses `host:port/service_name`. Keep `.env` local and use an Oracle schema already provisioned with the ten core tables and valid `HMS_OPERATIONS` and room audit trigger.

```powershell
npm.cmd start
```

Open <http://127.0.0.1:3100>. Change `PORT` in `.env` if needed.

## Demonstration

1. From **Reservations**, click **New reservation**, choose an existing guest and stay dates, and search for a room. Quotes use the room's base nightly rate. Saving creates the reservation and its room allocation in one transaction. Oracle rejects overlapping room allocations. Choose a reservation with payments to demonstrate the payment package. In the core seed data, search for Amelia Chen. The payment section shows the count returned by `hms_operations.list_res_payments`. Select a payment to check its database status. **Assign reference** saves a reference to Oracle when the payment is completed and has no reference yet.
2. Open **Room operations** and pick a room. **Count stays** shows the allocation count returned by `hms_operations.room_stay_count`. **Save room status** commits the new operating status and the audit row written by the database trigger. The room inventory and audit log update after Oracle confirms the save. Under **Housekeeping & attendance**, add a task, assign or reassign an active employee, and move it from Pending to In Progress to Completed. Oracle records completion in Toronto local time. On completion, record the inspection as Pending, Passed, or Failed.
3. Open **Staff directory** to add, edit, or delete employees. Oracle blocks deletion while a record references the employee. Set their employment status to **Inactive** to retain their history.
