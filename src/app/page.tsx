import { Suspense } from "react";
import CaseCard from "@/components/learn/CaseCard";
import Filters from "@/components/learn/Filters";
import { getFilterOptions, getPublishedCases } from "@/lib/cases/queries";

type SearchParams = Promise<{ difficulty?: string; caseType?: string; industry?: string }>;

async function LearnContent({ searchParams }: { searchParams: SearchParams }) {
  const filters = await searchParams;
  const [cases, options] = await Promise.all([getPublishedCases(filters), getFilterOptions()]);

  return (
    <>
      <Filters caseTypes={options.caseTypes} industries={options.industries} selected={filters} />

      {cases.length === 0 ? (
        <p className="mt-8 text-gray-500">No cases match these filters.</p>
      ) : (
        <div className="mt-8 grid gap-4">
          {cases.map((item) => (
            <CaseCard key={item.slug} item={item} />
          ))}
        </div>
      )}
    </>
  );
}

export default function LearnPage({ searchParams }: { searchParams: SearchParams }) {
  return (
    <main className="mx-auto max-w-3xl px-6 py-12">
      <h1 className="text-3xl font-bold tracking-tight">Learn</h1>
      <p className="mt-2 text-gray-600">Browse and study cases on your own. No AI needed.</p>

      <Suspense fallback={<p className="mt-8 text-gray-500">Loading cases...</p>}>
        <LearnContent searchParams={searchParams} />
      </Suspense>
    </main>
  );
}