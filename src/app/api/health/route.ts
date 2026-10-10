import { NextResponse } from "next/server";

export function GET() {
  return NextResponse.json({
    status: "ok",
    app: "case-buddy",
    time: new Date().toISOString(),
  });
}