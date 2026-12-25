import { X } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Label } from "@/components/ui/label";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";

// The fields of a partner search, shared by New and Edit. The parent owns the
// useForm state; `data` and `setData` come straight from it.
export default function PairRequestForm({ data, setData, errors, processing, tags, kinds, commitments, canBePublic, onSubmit, submitLabel, processingLabel }) {
  const addTag = () => {
    setData('taggings_attributes', [...data.taggings_attributes, { tag_attributes: { name: '' } }]);
  };

  // A tag that's already saved is marked for deletion so the server removes it;
  // one added in this form is simply dropped.
  const removeTag = (index) => {
    const updated = [...data.taggings_attributes];

    if (updated[index].id) {
      updated[index] = { ...updated[index], _destroy: '1' };
    } else {
      updated.splice(index, 1);
    }
    setData('taggings_attributes', updated);
  };

  const updateTag = (index, name) => {
    const updated = [...data.taggings_attributes];

    updated[index] = { ...updated[index], tag_attributes: { name } };
    setData('taggings_attributes', updated);
  };

  return (
    <form onSubmit={onSubmit} className="flex flex-col items-stretch">
      <fieldset className="pair_request_kind mb-6">
        <legend className="mb-2 text-sm font-bold">What kind of partner?</legend>
        <div className="grid gap-2 sm:grid-cols-2">
          {kinds.map(({ value, label, hint }) => (
            <label
              key={value}
              className={`flex cursor-pointer items-start gap-2 rounded-xl border-2 border-black p-3 ${data.kind === value ? "bg-purple text-white" : "bg-white"}`}
            >
              <input
                type="radio"
                name="kind"
                value={value}
                checked={data.kind === value}
                onChange={() => setData('kind', value)}
                className="mt-1"
              />
              <span>
                <span className="block text-sm font-bold">{label}</span>
                <span className={`block text-xs ${data.kind === value ? "text-white" : "text-black/65"}`}>{hint}</span>
              </span>
            </label>
          ))}
        </div>
        {errors.kind && <div className="text-red font-bold mt-1 text-sm">{errors.kind}</div>}
      </fieldset>

      <div className="flex flex-col gap-4 md:flex-row">
        <div className="pair_request_subject w-full md:w-2/3">
          <Label htmlFor="subject" className="block mb-1">Subject</Label>
          <Input
            id="subject"
            type="text"
            value={data.subject}
            onChange={e => setData('subject', e.target.value)}
          />
          {errors.subject && <div className="text-red font-bold mt-1 text-sm">{errors.subject}</div>}
        </div>

        <div className="pair_request_commitment w-full md:w-1/3">
          <Label className="block mb-1">Commitment</Label>
          <Select value={data.commitment} onValueChange={(value) => setData('commitment', value)}>
            <SelectTrigger className="w-full" aria-label="Commitment">
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              {commitments.map(({ value, label }) => (
                <SelectItem key={value} value={value}>{label}</SelectItem>
              ))}
            </SelectContent>
          </Select>
          {errors.commitment && <div className="text-red font-bold mt-1 text-sm">{errors.commitment}</div>}
        </div>
      </div>

      <div className="pair_request_description w-full mt-4">
        <Label htmlFor="description" className="block mb-1">Description</Label>
        <Textarea
          id="description"
          value={data.description}
          onChange={e => setData('description', e.target.value)}
          rows="4"
        />
        {errors.description && <div className="text-red font-bold mt-1 text-sm">{errors.description}</div>}
      </div>

      <div className="mt-8">
        <div>
          <h4 className="mb-3 font-headline text-sm font-bold uppercase tracking-widest text-black/65">Tags</h4>

          <div className="flex flex-col gap-3">
            {data.taggings_attributes.map((tagging, index) => tagging._destroy ? null : (
              <div key={tagging.id ?? `new-${index}`} className="rounded-xl border-2 border-black bg-white p-3">
                <Label className="mb-1 block text-black/65">
                  Tag <span className="text-xs font-normal">(select or type new)</span>
                </Label>

                <div className="flex gap-2">
                  <div className="relative flex-1">
                    <Input
                      list={`tags-list-${index}`}
                      value={tagging.tag_attributes.name}
                      onChange={(e) => updateTag(index, e.target.value)}
                      placeholder="Search or create..."
                    />
                    <datalist id={`tags-list-${index}`}>
                      {tags.map((t) => (
                        <option key={t.value} value={t.label} />
                      ))}
                    </datalist>
                  </div>

                  <Button
                    type="button"
                    size="icon"
                    variant="neutral"
                    onClick={() => removeTag(index)}
                    aria-label="Remove tag"
                  >
                    <X className="h-4 w-4" />
                  </Button>
                </div>
                {errors[`taggings_attributes.${index}.tag_attributes.name`] && (
                  <div className="text-red text-xs font-bold mt-1">
                    {errors[`taggings_attributes.${index}.tag_attributes.name`]}
                  </div>
                )}
              </div>
            ))}
          </div>

          <div className="mt-3 flex justify-start">
            <Button type="button" size="sm" variant="neutral" onClick={addTag}>
              + Add tag
            </Button>
          </div>
        </div>
      </div>

      {canBePublic && (
        <label className="pair_request_on_public_board mt-8 flex cursor-pointer items-start gap-3 rounded-xl border-2 border-black bg-yellow-50 p-4">
          <input
            type="checkbox"
            checked={data.on_public_board}
            onChange={e => setData('on_public_board', e.target.checked)}
            className="mt-1"
          />
          <span>
            <span className="block text-sm font-bold">Show on the public board</span>
            <span className="block text-xs text-black/65">
              Anyone can see this search on pairin.dev/searches and in search engines, with your first name only. Your full name, profile and email stay private.
            </span>
          </span>
        </label>
      )}

      <Button type="submit" size="lg" disabled={processing} className="mt-12 self-center">
        {processing ? processingLabel : submitLabel}
      </Button>
    </form>
  );
}
