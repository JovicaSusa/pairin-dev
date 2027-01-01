import { useState } from "react";
import { Head, Link, router, useForm, usePage } from "@inertiajs/react";
import PageHeader from "@/components/PageHeader";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";

const URL_PATTERN = /(https?:\/\/[^\s<]+[^\s<.,;:!?)"'])/g;

// Plain text with its links made clickable. Links are nofollow: comments are user content.
function Linkified({ text }) {
  return text.split(URL_PATTERN).map((part, i) =>
    i % 2 === 1 ? (
      <a key={i} href={part} target="_blank" rel="nofollow ugc noopener noreferrer" className="break-all font-bold text-purple underline">{part}</a>
    ) : (
      <span key={i}>{part}</span>
    )
  );
}

function Part({ label, text }) {
  if (!text) return null;
  return (
    <div>
      <p className="text-xs font-bold uppercase tracking-widest text-black/55">{label}</p>
      <p className="mt-1 whitespace-pre-line leading-relaxed"><Linkified text={text} /></p>
    </div>
  );
}

const LINK_BUTTON = "text-xs font-bold text-black/55 hover:text-red";

// A short "what's wrong?" box. The report is emailed to us; nobody else sees it.
function ReportForm({ url, what, onDone }) {
  const { errors } = usePage().props;
  const form = useForm({ reason: "" });

  const submit = (e) => {
    e.preventDefault();
    form.post(url, { preserveScroll: true, onSuccess: onDone });
  };

  return (
    <form onSubmit={submit} className="mt-2 flex flex-col gap-2 rounded-lg border-2 border-black/15 bg-white p-3">
      <Textarea
        aria-label={`Why are you reporting this ${what}?`}
        rows={2}
        maxLength={1000}
        placeholder={`What's wrong with this ${what}? Only the Pairin team sees this.`}
        value={form.data.reason}
        onChange={(e) => form.setData("reason", e.target.value)}
      />
      {errors?.report && <div className="text-sm font-bold text-red">{errors.report}</div>}
      <div className="flex items-center gap-3">
        <Button type="submit" size="sm" variant="neutral" disabled={form.processing || !form.data.reason.trim()}>Send report</Button>
        <button type="button" onClick={onDone} className={LINK_BUTTON}>Cancel</button>
      </div>
    </form>
  );
}

function Comment({ comment, base, canModerate }) {
  const [reporting, setReporting] = useState(false);
  const url = `${base}/comments/${comment.id}`;

  const destroy = () => {
    if (!window.confirm(comment.own ? "Delete your reply?" : `Delete ${comment.firstName}'s reply for everyone?`)) return;
    router.delete(url, { preserveScroll: true });
  };

  return (
    <li className="rounded-lg bg-yellow-50 px-4 py-3">
      <div className="flex items-baseline justify-between gap-3">
        <p className="text-sm font-bold">
          {comment.firstName}
          {comment.byPoster && <span className="ml-1 font-normal text-black/55">(posted this)</span>}
        </p>
        <div className="flex gap-3">
          {!comment.own && !reporting && <button type="button" onClick={() => setReporting(true)} className={LINK_BUTTON}>Report</button>}
          {(comment.own || canModerate) && <button type="button" onClick={destroy} className={LINK_BUTTON}>Delete</button>}
        </div>
      </div>
      <p className="mt-1 whitespace-pre-line text-sm leading-relaxed"><Linkified text={comment.body} /></p>
      {reporting && <ReportForm url={`${url}/report`} what="reply" onDone={() => setReporting(false)} />}
    </li>
  );
}

function PostActions({ post, base, canModerate, onDelete }) {
  const [reporting, setReporting] = useState(false);

  return (
    <div className="mt-3">
      <div className="flex gap-4">
        {post.own && <button type="button" onClick={onDelete} className={LINK_BUTTON}>Delete my post</button>}
        {!post.own && !reporting && <button type="button" onClick={() => setReporting(true)} className={LINK_BUTTON}>Report post</button>}
        {!post.own && canModerate && <button type="button" onClick={onDelete} className={LINK_BUTTON}>Delete post (admin)</button>}
      </div>
      {reporting && <ReportForm url={`${base}/report`} what="post" onDone={() => setReporting(false)} />}
    </div>
  );
}

function ReplyForm({ base, postId, maxLength, placeholder }) {
  const { errors } = usePage().props;
  const form = useForm({ body: "" });

  const submit = (e) => {
    e.preventDefault();
    form.post(`${base}/comments`, { preserveScroll: true, onSuccess: () => form.reset() });
  };

  return (
    <form onSubmit={submit} className="mt-3 flex flex-col gap-2">
      <Textarea
        aria-label="Your reply"
        rows={2}
        maxLength={maxLength}
        placeholder={placeholder}
        value={form.data.body}
        onChange={(e) => form.setData("body", e.target.value)}
      />
      {errors?.[`comment_${postId}`] && <div className="text-sm font-bold text-red">{errors[`comment_${postId}`]}</div>}
      <div>
        <Button type="submit" size="sm" disabled={form.processing || !form.data.body.trim()}>Reply</Button>
      </div>
    </form>
  );
}

// One weekly edition: each person's post, with what they learned, what was
// hard, and replies from others.
export default function WeeklyEditionShow({ edition, posts, commentMaxLength, canModerate, newer, older }) {
  const published = new Date(edition.publishedAt).toLocaleDateString(undefined, { weekday: "long", day: "numeric", month: "long" });

  const deletePost = (post) => {
    const question = post.own ? "Delete your post? It goes for everyone, with its replies." : `Delete ${post.firstName}'s post for everyone, with its replies?`;
    if (!window.confirm(question)) return;
    router.delete(`/weekly/${edition.number}/posts/${post.id}`, { preserveScroll: true });
  };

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
        {posts.map((post) => {
          const base = `/weekly/${edition.number}/posts/${post.id}`;
          return (
            <li key={post.id} id={`post-${post.id}`} className="scroll-mt-6 rounded-xl border-2 border-black bg-white p-5 shadow-[4px_4px_0_0_#000]">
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

              <div className="mt-4 border-t-2 border-black/10 pt-3">
                {post.comments.length > 0 && (
                  <ul className="flex flex-col gap-2">
                    {post.comments.map((comment) => <Comment key={comment.id} comment={comment} base={base} canModerate={canModerate} />)}
                  </ul>
                )}
                <ReplyForm
                  base={base}
                  postId={post.id}
                  maxLength={commentMaxLength}
                  placeholder={post.own ? "Reply to the people who replied…" : post.hard ? "Been there? Share what helped…" : "Say something to " + post.firstName + "…"}
                />
                <PostActions post={post} base={base} canModerate={canModerate} onDelete={() => deletePost(post)} />
              </div>
            </li>
          );
        })}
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
