import { NextResponse } from "next/server";

export async function GET() {
  const hasUrl = Boolean(process.env.NEXT_PUBLIC_SUPABASE_URL);
  const hasKey = Boolean(process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY);

  let supabaseReachable = false;
  if (hasUrl && hasKey) {
    try {
      const res = await fetch(`${process.env.NEXT_PUBLIC_SUPABASE_URL}/auth/v1/health`, {
        headers: { apikey: process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY as string },
      });
      supabaseReachable = res.ok;
    } catch {
      supabaseReachable = false;
    }
  }

  return NextResponse.json({
    status: "ok",
    app: "case-buddy",
    envLoaded: hasUrl && hasKey,
    supabaseReachable,
  });
}