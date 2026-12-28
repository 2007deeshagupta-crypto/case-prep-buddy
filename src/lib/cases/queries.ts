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
   export type CaseFilters = {
  difficulty?: string;
  caseType?: string;
  industry?: string;
};

export async function getPublishedCases(filters: CaseFilters = {}): Promise<CaseListItem[]> {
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

  let items = (data ?? []) as unknown as CaseListItem[];

  if (filters.difficulty) {
    items = items.filter((c) => c.difficulty === filters.difficulty);
  }
  if (filters.caseType) {
    items = items.filter((c) => c.case_type?.name === filters.caseType);
  }
  if (filters.industry) {
    items = items.filter((c) => c.industry?.name === filters.industry);
  }

  return items;
}

export async function getFilterOptions() {
  const supabase = createSupabaseClient();

  const [types, industries] = await Promise.all([
    supabase.from("case_types").select("name").order("name"),
    supabase.from("industries").select("name").order("name"),
  ]);

  return {
    caseTypes: (types.data ?? []).map((t) => t.name as string),
    industries: (industries.data ?? []).map((i) => i.name as string),
  };
}