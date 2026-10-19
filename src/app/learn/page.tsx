import { Suspense } from "react";
import CaseCard from "@/components/learn/CaseCard";
import { getPublishedCases } from "@/lib/cases/queries";

async function CaseList() {
  const cases = await getPublishedCases();

  if (cases.length === 0) {
    return <p className="mt-8 text-gray-500">No cases yet.</p>;
  }

  return (
    <div className="mt-8 grid gap-4">
      {cases.map((item) => (
        <CaseCard key={item.slug} item={item} />
      ))}
    </div>
  );
}

export default function LearnPage() {
  return (
    <main className="mx-auto max-w-3xl px-6 py-12">
      <h1 className="text-3xl font-bold tracking-tight">Learn</h1>
      <p className="mt-2 text-gray-600">Browse and study cases on your own. No AI needed.</p>

      <Suspense fallback={<p className="mt-8 text-gray-500">Loading cases...</p>}>
        <CaseList />
      </Suspense>
    </main>
  );
}