// Server-only Oracle access. Import this module only from server code
// (server components and route handlers). All SQL uses bind variables.
import oracledb from "oracledb";
import { NextResponse } from "next/server";

oracledb.outFormat = oracledb.OUT_FORMAT_OBJECT;

type GlobalWithPool = typeof globalThis & {
  __parkPool?: Promise<oracledb.Pool>;
};
const store = globalThis as GlobalWithPool;

function requireEnv(name: string): string {
  const value = process.env[name];
  if (!value) throw new Error(`Missing environment variable ${name}`);
  return value;
}

// One pool for the whole process; kept on globalThis so hot reload in
// development does not open a second pool.
function getPool(): Promise<oracledb.Pool> {
  let pool = store.__parkPool;
  if (!pool) {
    pool = oracledb
      .createPool({
        user: requireEnv("ORACLE_USER"),
        password: requireEnv("ORACLE_PASSWORD"),
        connectString: requireEnv("ORACLE_CONNECT_STRING"),
        poolMin: 1,
        poolMax: 4,
        poolIncrement: 1,
      })
      .catch((err: unknown) => {
        store.__parkPool = undefined;
        throw err;
      });
    store.__parkPool = pool;
  }
  return pool;
}

export async function withConnection<T>(
  fn: (connection: oracledb.Connection) => Promise<T>,
): Promise<T> {
  const pool = await getPool();
  const connection = await pool.getConnection();
  connection.module = "parking-app";
  try {
    return await fn(connection);
  } finally {
    await connection.close();
  }
}

export async function query<T>(
  sql: string,
  binds: oracledb.BindParameters = {},
): Promise<T[]> {
  return withConnection(async (connection) => {
    const result = await connection.execute<T>(sql, binds);
    return result.rows ?? [];
  });
}

// Runs fn on one connection. The PL/SQL procedures do not commit, so the app
// commits after a successful call and rolls back on any error.
export async function transaction<T>(
  fn: (connection: oracledb.Connection) => Promise<T>,
): Promise<T> {
  return withConnection(async (connection) => {
    try {
      const result = await fn(connection);
      await connection.commit();
      return result;
    } catch (err) {
      await connection.rollback();
      throw err;
    }
  });
}

// ORA-20000 to ORA-20999 are the PL/SQL rule errors: return the PL/SQL text
// with status 409. Anything else is a generic 500 and is logged on the server.
export function errorResponse(err: unknown): NextResponse {
  const text = err instanceof Error ? err.message : String(err);
  const match = /ORA-(20\d{3}):\s*([^\n]*)/.exec(text);
  if (match) {
    return NextResponse.json({ message: match[2].trim() }, { status: 409 });
  }
  console.error(err);
  return NextResponse.json({ message: "Database error." }, { status: 500 });
}
