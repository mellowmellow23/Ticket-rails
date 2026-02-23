import { NextResponse } from "next/server";

export async function GET() {
  return NextResponse.json({
    hasRpcUrl: !!process.env.RPC_URL,
    hasContract: !!process.env.EVENT_TICKET_ADDRESS,
    minterKeyLen: (process.env.MINTER_PRIVATE_KEY || "").trim().length,
  });
}
