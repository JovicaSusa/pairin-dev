import { Head, Link } from "@inertiajs/react";
import PageHeader from "@/components/PageHeader";

function Part({ label, text }) {
  if (!text) return null;
  return (
    <div>
      <p className="text-xs font-bold uppercase tracking-widest text-black/55">{label}</p>
      <p className="mt-1 whitespace-pre-line leading-relaxed">{text}</p>
    </div>
  );
}

// One weekly edition: each person's post, with what they learned and what was hard.
export default function WeeklyEditionShow({ edition, posts, newer, older }) {
  const published = new Date(edition.publishedAt).toLocaleDateString(undefined, { weekday: "long", day: "numeric", month: "long" });

  return (
    <div className="mx-auto w-full max-w-3xl px-4 pb-16 md:px-8">
      <Head title={edition.title} />

      <Link href="/weekly" className="mt-6 inline-block text-sm font-bold text-purple hover:underline">&larr; All weeks</Link>
      <PageHeader
        eyebrow={published}
        title={edition.title}
        description={`${posts.length} ${posts.length === 1 ? "person" : "people"} shared their week. If something here is what you're working on too, say so.`}
      />

      <ul className="flex flex-col gap-5">
        {posts.map((post) => (
          <li key={post.id} className="rounded-xl border-2 border-black bg-white p-5 shadow-[4px_4px_0_0_#000]">
            <div className="mb-3 flex items-start justify-between gap-3">
              <div className="min-w-0">
                <p className="font-display text-lg font-bold">{post.firstName}{post.own && <span className="ml-2 text-sm font-normal text-black/55">(you)</span>}</p>
                {post.workingOn && <p className="truncate text-sm italic text-black/60">Working on: {post.workingOn}</p>}
              </div>
              {post.needsReply && (
                <span className="shrink-0 rounded-md border-2 border-black bg-orange px-2 py-0.5 text-xs font-bold">Needs a reply</span>
              )}
            </div>
            <div className="flex flex-col gap-3">
              <Part label="Learned" text={post.learned} />
              <Part label="Hard" text={post.hard} />
            </div>
          </li>
        ))}
      </ul>

      {(newer || older) && (
        <nav aria-label="Other weeks" className="mt-10 flex justify-between font-bold">
          {older ? <Link href={`/weekly/${older}`} className="text-purple hover:underline">&larr; Week {older}</Link> : <span />}
          {newer && <Link href={`/weekly/${newer}`} className="text-purple hover:underline">Week {newer} &rarr;</Link>}
        </nav>
      )}
    </div>
  );
}
