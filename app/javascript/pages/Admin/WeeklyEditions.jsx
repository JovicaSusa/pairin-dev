import { Head, Link, router } from "@inertiajs/react";
import PageHeader from "@/components/PageHeader";
import { Button } from "@/components/ui/button";

// Admin: the list of "Learned & hard parts" editions.
export default function WeeklyEditions({ editions }) {
  const next = (editions[0]?.number || 0) + 1;

  return (
    <div className="mx-auto w-full max-w-3xl px-4 pb-16 md:px-8">
      <Head title="Learned & hard parts · Admin" />

      <PageHeader
        eyebrow="Admin"
        title="Learned & hard parts"
        description="Start this week's edition, then add people's emailed replies to it."
        action={<Button onClick={() => router.post("/admin/weekly_editions")}>Start week {next}</Button>}
      />

      {editions.length === 0 ? (
        <p className="text-black/65">No editions yet.</p>
      ) : (
        <ul className="flex flex-col gap-3">
          {editions.map((edition) => (
            <li key={edition.id}>
              <Link href={`/admin/weekly_editions/${edition.number}`} className="flex items-center justify-between rounded-xl border-2 border-black bg-white p-4 shadow-[3px_3px_0_0_#000] hover:bg-yellow-50">
                <span className="font-bold">{edition.title}</span>
                <span className="text-sm text-black/65">
                  {edition.postsCount} {edition.postsCount === 1 ? "post" : "posts"} · {edition.publishedAt ? "Published" : "Not published"}
                </span>
              </Link>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
