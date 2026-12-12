# Running the Parking Lot app

A Next.js web app on top of the Parking Lot Oracle database. The app connects as
`park_api`, which has no table privileges: it can only call the PL/SQL
procedures and read the granted views. The database triggers judge every call.

## Prerequisites

- Oracle Database 21c XE with the pluggable database `c_28968_bruno_parking_db`
  open, listening on `localhost:1521`.
- Node.js 22 or newer (tested with 26.15) and pnpm 12.
- No Oracle Client is needed: node-oracledb runs in thin mode.

## 1. Database scripts (run from the repository root, in order)

Run as `bruno_admin` in `c_28968_bruno_parking_db`:

1. `database/ddl/01_create_tables.sql` to `04_views.sql` (tables, constraints, indexes, views)
2. `database/setup/07_compile_objects.sql` (functions, packages, triggers, procedures)
3. `database/setup/08_innovation_run_all.sql` (restriction function, `prc_add_lot`,
   API views and the `park_api` account; it asks for the `park_api` password)

Check that `USER_ERRORS` is empty and every object is VALID.

## 2. Configure the app

```powershell
cd innovation\parking-app
Copy-Item .env.example .env.local
```

Edit `.env.local` and set `ORACLE_PASSWORD` to the `park_api` password. Never
commit `.env.local`.

## 3. Install and run

```powershell
pnpm install
pnpm dev
```

Open <http://localhost:3000>. Check <http://localhost:3000/api/health>: it shows
the PDB name and the database user `PARK_API`.

For a production build: `pnpm build`, then `pnpm start`.

## Pages

| Page | URL | What it does |
| --- | --- | --- |
| Dashboard | `/` | Revenue, active vehicles, free spaces, alerts, charts |
| Gate | `/gate` | Register vehicle entry and exit |
| Sessions | `/sessions` | Recent parking sessions |
| Lots | `/lots` | Parking lots and occupancy; create a lot |
| Alerts | `/alerts` | Alert list; run the occupancy check |

## The weekday rule

The calendar policy triggers deny every change from Monday to Friday and on dates
listed in `HOLIDAYS` (ORA-20001). The app shows the database message and never
retries or works around it. A banner at the top of every page says whether
changes are allowed today.

- Weekday: an entry, exit or new lot is denied. This is the security demo.
- Saturday or Sunday (not a holiday): changes succeed.

Entering a vehicle also needs at least one active tariff in `RATES`; without one
the database refuses the entry ("No active tariff is configured").
