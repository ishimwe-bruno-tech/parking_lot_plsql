# SQL Trace and TKPROF evidence

The trace scripts are run in the student's Oracle PDB. They enable SQL Trace for two read-only transactions; this workspace cannot access that PDB or produce authentic trace output.

1. Connect as an authorized test user and run `trace/run_trace_transactions.sql`.
2. Locate each `.trc` file in the database server's diagnostic trace directory. The SQL client may not run on the database server, so retrieve the trace using an approved method.
3. Run TKPROF on each trace file, for example:

   ```text
   tkprof transaction1.trc transaction1.prf sys=no sort=exeela,fchela
   tkprof transaction2.trc transaction2.prf sys=no sort=exeela,fchela
   ```

4. Put the real TKPROF output files here. Compare parse/execute/fetch counts and CPU/elapsed times; record the actual observations and suggested changes. Do not create sample outputs and label them as measured results.

