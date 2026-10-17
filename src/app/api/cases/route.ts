import { NextResponse } from "next/server";
import { createSupabaseClient } from "@/lib/supabase/server";

export async function GET() {
  const supabase = createSupabaseClient();

  const { data, error } = await supabase
    .from("cases")
    .select("slug, title, difficulty, is_published")
    .order("title");

  if (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }

  return NextResponse.json({ count: data.length, cases: data });
}
export const dynamic = "force-dynamic";