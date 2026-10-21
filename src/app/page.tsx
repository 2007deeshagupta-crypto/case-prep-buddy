import Link from "next/link";

export default function Home() {
  return (
    <main className="mx-auto flex min-h-screen max-w-3xl flex-col items-center justify-center px-6 py-12 text-center">
      <h1 className="text-4xl font-bold tracking-tight sm:text-5xl">Case Buddy</h1>
      <p className="mt-4 text-lg text-gray-600">
        Prepare for consulting and finance case interviews. Study structured cases on your own, or
        practise live with an AI case interviewer.
      </p>

      <div className="mt-10 grid w-full gap-4 sm:grid-cols-2">
        <Link
          href="/learn"
          className="rounded-xl border border-gray-200 p-6 text-left transition hover:border-gray-400"
        >
          <h2 className="text-xl font-semibold">Learn</h2>
          <p className="mt-2 text-sm text-gray-600">
            Browse frameworks, case types, terminology and worked cases. No AI needed.
          </p>
          <span className="mt-4 inline-block text-sm font-medium">Browse cases &rarr;</span>
        </Link>

        <section className="rounded-xl border border-gray-200 p-6 text-left">
          <h2 className="text-xl font-semibold">Practice</h2>
          <p className="mt-2 text-sm text-gray-600">
            Run a case with an AI interviewer, then get scored feedback.
          </p>
          <span className="mt-4 inline-block rounded-full bg-gray-100 px-3 py-1 text-xs font-medium text-gray-700">
            Coming soon
          </span>
        </section>
      </div>
    </main>
  );
}