# Phase I – Business Process Modeling

## Parking lot entry, fee and occupancy process

The process begins when a driver presents a vehicle at a parking-lot gate and requests entry. The gate attendant checks the selected lot and enters the plate number. The system looks up the vehicle; if it is not registered, the attendant records its plate and vehicle type. The system checks current capacity before opening a parking session. If the lot is full, the request is declined and the driver is directed elsewhere. Otherwise, the system records the lot, vehicle, responsible attendant and entry timestamp, and occupancy increases.

When the driver returns to the exit, the attendant looks up the active session by plate or session reference. The system retrieves the entry time and applicable tariff. It records the exit time and calculates the amount from the elapsed duration, vehicle type, free minutes and daily cap. The attendant requests payment in cash or MoMo and records the received amount and method. The system marks the session complete, records the payment, and releases one occupied space. If no active session is found, the attendant must resolve the exception rather than inventing a payment or session.

The driver supplies vehicle details and payment. The gate attendant registers entry and exit information and receives or records payment. The parking application calls Oracle PL/SQL procedures. The Oracle database applies capacity and tariff rules, persists sessions and payments, updates occupancy, and records audit events. A manager reviews revenue, occupancy and alert information. The scheduled alert procedure identifies lots above the configured occupancy threshold and sessions exceeding the configured duration, then creates manager alerts.

The main decisions are whether the lot has a free space, whether the vehicle/session can be identified, and whether the exit has a valid active session. Entry creates a vehicle record when needed and creates a parking-session record; these actions retrieve lot capacity, vehicle and tariff information. Exit updates the session and occupancy, calculates and retrieves tariff data, and creates a payment record. Reporting retrieves session and payment data. The scheduler creates alert records. Deletion or archival should be limited to retention-controlled administrative procedures; normal parking operations preserve payment and session history.

This process supports gate operations by providing consistent timestamps, fee calculations and occupancy counts. It supports management by making revenue, peak usage, long-stay and near-capacity information available from recorded activity instead of relying on manual notebooks.

## Diagram action required

Create the required BPMN or UML activity diagram with swimlanes yourself in draw.io, Lucidchart or Canva. Include Driver, Gate Attendant, Parking System/Oracle and Manager lanes; start/end events; the full/not-full, known/unknown vehicle, active-session and payment paths; data create/read/update actions; and entry, fee, payment, occupancy and alert flows. Publish with view access and test the link in a private browser before adding it to the README.

