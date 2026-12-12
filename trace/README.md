# SQL Trace and TKPROF

`trace/run_trace_transactions.sql` enables SQL Trace for two read-only transactions in the PDB: the daily revenue report and the lot availability lookup.

1. Connect as an authorized test user and run `trace/run_trace_transactions.sql`.
2. Locate each `.trc` file in the database server's diagnostic trace directory.
3. Run TKPROF on each trace file:

   ```text
   tkprof transaction1.trc transaction1.prf sys=no sort=exeela,fchela
   tkprof transaction2.trc transaction2.prf sys=no sort=exeela,fchela
   ```

4. Compare parse, execute and fetch counts and CPU and elapsed times between the two reports.