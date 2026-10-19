import type { CaseListItem } from "@/lib/cases/queries";

const difficultyStyles: Record<CaseListItem["difficulty"], string> = {
  easy: "bg-green-100 text-green-800",
  medium: "bg-yellow-100 text-yellow-800",
  hard: "bg-red-100 text-red-800",
};

export default function CaseCard({ item }: { item: CaseListItem }) {
  return (
    <article className="rounded-xl border border-gray-200 p-5">
      <div className="flex flex-wrap items-center gap-2">
        <span
          className={`rounded-full px-3 py-1 text-xs font-medium capitalize ${difficultyStyles[item.difficulty]}`}
        >
          {item.difficulty}
        </span>
        {item.case_type && (
          <span className="rounded-full bg-gray-100 px-3 py-1 text-xs font-medium text-gray-700">
            {item.case_type.name}
          </span>
        )}
        {item.industry && (
          <span className="rounded-full bg-gray-100 px-3 py-1 text-xs font-medium text-gray-700">
            {item.industry.name}
          </span>
        )}
      </div>

      <h2 className="mt-3 text-lg font-semibold">{item.title}</h2>
      {item.summary && <p className="mt-1 text-sm text-gray-600">{item.summary}</p>}
    </article>
  );
}