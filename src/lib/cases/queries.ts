import { createSupabaseClient } from "@/lib/supabase/server";

export type CaseListItem = {
  slug: string;
  title: string;
  summary: string | null;
  difficulty: "easy" | "medium" | "hard";
  domain: "consulting" | "finance";
  industry: { name: string } | null;
  case_type: { name: string } | null;
};

export async function getPublishedCases(): Promise<CaseListItem[]> {
  const supabase = createSupabaseClient();

  const { data, error } = await supabase
    .from("cases")
    .select(
      "slug, title, summary, difficulty, domain, industry:industries(name), case_type:case_types(name)",
    )
    .order("title");

  if (error) {
    throw new Error(`Could not load cases: ${error.message}`);
  }

  return (data ?? []) as unknown as CaseListItem[];
}