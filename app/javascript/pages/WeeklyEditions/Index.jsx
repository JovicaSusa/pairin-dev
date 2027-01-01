import { Head, Link } from "@inertiajs/react";
import { NotebookPen } from "lucide-react";
import PageHeader from "@/components/PageHeader";
import EmptyState from "@/components/EmptyState";

// "Learned & hard parts": the list of weekly editions, newest first.
export default function WeeklyEditionsIndex({ editions }) {
  return (
    <div className="mx-auto w-full max-w-3xl px-4 pb-16 md:px-8">
      <Head title="Learned & hard parts" />

      <PageHeader
        eyebrow="Every Monday"
        title="Learned & hard parts"
        description="Each week, people on Pairin share one thing they learned and one thing that was hard. Read what others are working on, and reply where you can help."
      />

      {editions.length === 0 ? (
        <EmptyState
          icon={NotebookPen}
          title="The first edition comes out on a Monday"
          description="On Friday you'll get an email asking what you learned and what was hard. Reply to it, and your answer can be in the first edition."
        />
      ) : (
        <ul className="flex flex-col gap-3">
          {editions.map((edition) => (
            <li key={edition.number}>
              <Link
                href={`/weekly/${edition.number}`}
                className="flex items-center justify-between gap-4 rounded-xl border-2 border-black bg-white p-4 shadow-[3px_3px_0_0_#000] transition-all hover:translate-x-[2px] hover:translate-y-[2px] hover:shadow-none"
              >
                <span className="font-bold">{edition.title}</span>
                <span className="shrink-0 text-sm text-black/65">
                  {edition.postsCount} {edition.postsCount === 1 ? "person" : "people"} · {new Date(edition.publishedAt).toLocaleDateString(undefined, { day: "numeric", month: "short" })}
                </span>
              </Link>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
