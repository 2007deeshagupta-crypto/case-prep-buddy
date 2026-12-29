import { NextResponse } from "next/server";
import { generateText } from "@/lib/ai/gemini";

export async function GET() {
  if (process.env.NODE_ENV === "production") {
    return NextResponse.json({ error: "Not available" }, { status: 404 });
  }

  try {
    const text = await generateText("Reply with exactly: Case Buddy is ready.");
    return NextResponse.json({ ok: true, text });
  } catch (e) {
    return NextResponse.json({ ok: false, error: (e as Error).message }, { status: 500 });
  }
}