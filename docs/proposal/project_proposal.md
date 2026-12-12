# Parking Lot Entry, Fee and Occupancy System

**Student:** Ishimwe NZAYIZERA Bruno  
**Student ID:** 28968 | **Group:** C  
**Course:** INSY 8311 – Database Development with PL/SQL

## Problem statement

Parking facilities that depend on handwritten vehicle logs and manual fee calculations are vulnerable to incorrect fees, unrecorded revenue, capacity overruns and incomplete change histories. Managers also need reliable occupancy and revenue information to make operational decisions.

## Proposed solution

Build an Oracle database with PL/SQL business logic to register parking lots, vehicles, rates, attendants, parking sessions and payments. The system records entry and exit times, computes fees from duration and vehicle type, prevents admission when capacity is reached, and produces revenue and occupancy reports. Audit records capture sensitive changes.

## Data source

The project proposal names the City of Austin Parking Lot Entrances and Exits dataset: <https://data.austintexas.gov/d/ij6a-fwpi>. The project will use the official raw dataset after verifying its terms, schema, record count and quality. The source was inaccessible to the implementation environment (HTTP 403); no raw data or source metadata is invented. See [dataset_card.md](../../data/dataset_card.md).

## Planned tables

`PARKING_LOTS`, `RATES`, `VEHICLES`, `ATTENDANTS`, `PARKING_SESSIONS`, `PAYMENTS`, `ALERTS`, `HOLIDAYS` and `AUDIT_LOG`. Source-specific staging tables will be finalized only after the actual source columns are inspected.

## Planned PL/SQL features

Fee and available-space functions; entry, exit, revenue-report and occupancy-alert procedures; a `PKG_PARKING` package; capacity and occupancy triggers; audit triggers and weekday/holiday restriction logic; exception handling; scheduled occupancy alerts; and analytic queries for revenue and peak usage.

## Innovation

The planned innovation is smart automation using `DBMS_SCHEDULER` to periodically create alerts for near-full lots and long-stay vehicles. It will be demonstrated on the student's PDB and documented under `innovation/`.

## Research references

Add verified APA references after completing the research log. Do not submit a source that has not been read and checked.

