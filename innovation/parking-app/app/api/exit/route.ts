import oracledb from "oracledb";
import { NextResponse } from "next/server";
import { errorResponse, transaction } from "@/lib/db";
import { badRequest, isInteger, readJson } from "@/lib/http";
import type { ExitResponse } from "@/lib/types";

export const dynamic = "force-dynamic";

export async function POST(request: Request) {
  const body = await readJson(request);
  if (!body) return badRequest("A JSON body is required.");

  const { sessionId, method } = body;
  if (!isInteger(sessionId)) return badRequest("Session ID is required.");
  if (typeof method !== "string" || method.trim() === "") {
    return badRequest("Payment method is required.");
  }

  try {
    const response = await transaction<ExitResponse>(async (connection) => {
      const result = await connection.execute<{ pid: string }>(
        "BEGIN pkg_parking.prc_register_exit(:sid, :method, :pid); END;",
        {
          sid: sessionId,
          method,
          pid: { dir: oracledb.BIND_OUT, type: oracledb.STRING, maxSize: 40 },
        },
      );
      const paymentId = (result.outBinds as { pid: string }).pid;
      const fee = await connection.execute<{ FEE: number }>(
        "SELECT fee FROM vw_session_history WHERE session_id = :sid",
        { sid: sessionId },
      );
      return { paymentId, fee: fee.rows?.[0]?.FEE ?? 0 };
    });
    return NextResponse.json(response);
  } catch (err) {
    return errorResponse(err);
  }
}
