# Diagram publication checklist

This is a checklist for the student-created Phase I diagram, not a substitute diagram or published link.

- Draw the BPMN/UML activity diagram yourself in an approved tool (draw.io, Lucidchart or Canva).
- Use swimlanes: Driver, Gate Attendant, Parking System / Oracle, Manager.
- Show start/end, entry request, vehicle lookup/registration, available-space decision, entry creation, session lookup at exit, fee calculation, payment method and recording, occupancy release, exception paths, and scheduled alerts.
- Label data access near the applicable tasks: CREATE vehicle/session/payment/alert; READ vehicle/rate/capacity/session; UPDATE session/occupied_spaces; DELETE/archive only controlled retention actions.
- Include full-lot refusal, unknown vehicle, missing active session, and valid/invalid payment paths.
- Use sequence arrows for work and information flow; avoid connecting actors to database objects without a task.
- Publish from the tool's sharing function, allow anyone with the link to view, and test in a private browser window.
- Add the tool and direct view link to `README.md`; preserve the editable original in the tool account.

