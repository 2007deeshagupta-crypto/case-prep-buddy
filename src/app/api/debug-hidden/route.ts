import { NextResponse } from "next/server";
import { createSupabaseClient } from "@/lib/supabase/server";
import { createAdminClient } from "@/lib/supabase/admin";

export async function GET() {
  if (process.env.NODE_ENV === "production") {
    return NextResponse.json({ error: "Not available" }, { status: 404 });
  }

  const publicClient = createSupabaseClient();
  const adminClient = createAdminClient();

  const [pub, adm] = await Promise.all([
    publicClient.from("case_facts").select("id", { count: "exact", head: true }),
    adminClient.from("case_facts").select("id", { count: "exact", head: true }),
  ]);

  return NextResponse.json({
    publicKeyRows: pub.count ?? 0,
    publicKeyError: pub.error?.message ?? null,
    secretKeyRows: adm.count ?? 0,
    secretKeyError: adm.error?.message ?? null,
  });
}