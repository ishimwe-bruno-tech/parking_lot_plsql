# Procedure entry points

The four business procedures (`prc_register_entry`, `prc_register_exit`, `prc_revenue_report`, and `prc_occupancy_alerts`) are implemented once in `PKG_PARKING` and exposed as thin standalone wrappers in this directory for the course's separate procedure-object demos. The wrapper names and parameter types match the package API; business rules remain in the package and database triggers.

