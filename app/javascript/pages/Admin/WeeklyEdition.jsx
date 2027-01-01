import { Head, Link, router, useForm } from "@inertiajs/react";
import { useState } from "react";
import PageHeader from "@/components/PageHeader";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";

// Admin: one edition. Add each emailed reply as a post (spec:
// docs/learned-and-hard-parts.md, point 5), edit or delete it.
export default function WeeklyEdition({ edition, posts, maxLength }) {
  const [editing, setEditing] = useState(null);
  const form = useForm({ who: "", learned: "", hard: "" });

  const reset = () => {
    setEditing(null);
    form.reset();
    form.clearErrors();
  };

  const submit = (e) => {
    e.preventDefault();
    const base = `/admin/weekly_editions/${edition.number}/posts`;
    const options = { preserveScroll: true, onSuccess: reset };
    if (editing) form.patch(`${base}/${editing.id}`, options);
    else form.post(base, options);
  };

  const edit = (post) => {
    setEditing(post);
    form.setData({ who: post.user.email, learned: post.learned || "", hard: post.hard || "" });
    form.clearErrors();
    window.scrollTo({ top: 0, behavior: "smooth" });
  };

  const destroy = (post) => {
    if (!window.confirm(`Delete ${post.user.name || post.user.email}'s post?`)) return;
    router.delete(`/admin/weekly_editions/${edition.number}/posts/${post.id}`, { preserveScroll: true });
  };

  const publish = () => {
    if (!window.confirm(`Publish ${edition.title}? Members will see it straight away, and the Monday email goes out to everyone.`)) return;
    router.post(`/admin/weekly_editions/${edition.number}/publish`, {}, { preserveScroll: true });
  };

  const field = (name, label, hint) => (
    <div>
      <Label htmlFor={name} className="mb-1 block">{label}</Label>
      <Textarea id={name} rows={3} maxLength={maxLength} value={form.data[name]} onChange={(e) => form.setData(name, e.target.value)} />
      <div className="mt-1 flex justify-between text-xs text-black/55">
        <span>{hint}</span>
        <span>{form.data[name].length}/{maxLength}</span>
      </div>
      {form.errors[name] && <div className="mt-1 text-sm font-bold text-red">{form.errors[name]}</div>}
    </div>
  );

  return (
    <div className="mx-auto w-full max-w-3xl px-4 pb-16 md:px-8">
      <Head title={`${edition.title} · Admin`} />

      <Link href="/admin/weekly_editions" className="mt-6 inline-block text-sm font-bold text-purple hover:underline">&larr; All editions</Link>
      <PageHeader
        eyebrow={edition.publishedAt ? "Admin · Published" : "Admin · Not published"}
        title={edition.title}
        description="Light edits only: trim, fix typos, remove personal details. Never change the meaning."
        action={
          edition.publishedAt ? (
            <a href={`/weekly/${edition.number}`} className="font-bold text-purple hover:underline">See it as members do &rarr;</a>
          ) : (
            <Button onClick={publish} disabled={posts.length === 0}>Publish</Button>
          )
        }
      />

      <form onSubmit={submit} className="mb-10 flex flex-col gap-4 rounded-xl border-2 border-black bg-yellow-50 p-5 shadow-[4px_4px_0_0_#000]">
        <h2 className="text-lg">{editing ? `Edit ${editing.user.name || editing.user.email}'s post` : "Add a reply"}</h2>
        <div>
          <Label htmlFor="who" className="mb-1 block">Their email, or their exact name</Label>
          <Input id="who" value={form.data.who} disabled={!!editing} onChange={(e) => form.setData("who", e.target.value)} />
          {form.errors.who && <div className="mt-1 text-sm font-bold text-red">{form.errors.who}</div>}
        </div>
        {field("learned", "Learned", "What they learned. Can be empty.")}
        {field("hard", "Hard", "What was hard. Can be empty.")}
        <div className="flex gap-3">
          <Button type="submit" disabled={form.processing}>{editing ? "Save" : "Add post"}</Button>
          {editing && <Button type="button" variant="neutral" onClick={reset}>Cancel</Button>}
        </div>
      </form>

      <h2 className="mb-3 text-lg">{posts.length} {posts.length === 1 ? "post" : "posts"}</h2>
      <ul className="flex flex-col gap-3">
        {posts.map((post) => (
          <li key={post.id} className="rounded-xl border-2 border-black bg-white p-4">
            <div className="mb-2 flex items-baseline justify-between gap-3">
              <span className="font-bold">{post.user.name || "(no name)"} <span className="font-normal text-black/55">{post.user.email}</span></span>
              <span className="flex shrink-0 gap-3 text-sm font-bold">
                <button type="button" className="text-purple hover:underline" onClick={() => edit(post)}>Edit</button>
                <button type="button" className="text-red hover:underline" onClick={() => destroy(post)}>Delete</button>
              </span>
            </div>
            {post.learned && <p className="text-sm"><strong>Learned:</strong> {post.learned}</p>}
            {post.hard && <p className="mt-1 text-sm"><strong>Hard:</strong> {post.hard}</p>}
          </li>
        ))}
      </ul>
    </div>
  );
}
