import { NextResponse } from "next/server";
import { errorResponse, query } from "@/lib/db";
import type { Health } from "@/lib/types";

export const dynamic = "force-dynamic";

interface Row {
  PDB: string;
  DB_USER: string;
}

export async function GET() {
  try {
    const rows = await query<Row>(
      "SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb, SYS_CONTEXT('USERENV', 'SESSION_USER') AS db_user FROM dual",
    );
    const body: Health = { ok: true, pdb: rows[0].PDB, user: rows[0].DB_USER };
    return NextResponse.json(body);
  } catch (err) {
    return errorResponse(err);
  }
}
