# Writing

Comments, documentation, commit messages and pull request descriptions read as plain prose written
by a person for a person. These rules apply to all of them, in every project. Test and function
names are commentary too: apply the same rules to them, and rename when they break one.

## Check before reporting work done

Comments get written mid-task, with attention on the code, and are rarely re-read. Knowing these
rules doesn't prevent violations, so check the diff instead of relying on memory. Before reporting
any change as complete, and again before committing, run:

```sh
~/agents-config/check-prose.sh            # uncommitted changes, staged or not
~/agents-config/check-prose.sh main...    # everything on the current branch
```

Arguments are passed to `git diff`. Without arguments, untracked files are checked too. The script
prints `file:line: text` for every added comment line, and every added line of a Markdown or text
file, that matches one of its patterns for the mechanical rules below. It ignores code spans, double-quoted text
and fenced code blocks. Every other hit is a violation to fix, unless the line quotes a bad example
on purpose. Don't keep a violation because the codebase already contains the same construct. An
existing occurrence is usually an earlier violation that review missed.

The script only recognizes comments that start with `//`, `#`, `--`, `/*` or `*`. Check
docstrings, commit messages and pull request descriptions by reading them. Then re-read every
added comment once for the rules that no pattern catches: invented rationale, narration of other
code, unverified mechanisms, and length beyond the local norm.

## What goes in

State what the code does and what a caller must know to use it. Enumerate cases completely: every
source a value can come from, every branch a caller has to handle, every constraint on a parameter.
Length follows from how many facts the reader needs, not from how interesting the subject is. A
seven-sentence doc listing seven cases is right. Two sentences of background are not.

Leave out everything else, even when it's true and interesting:

- Rationale that wouldn't change how someone reads or edits the code.
- Consequences already stated elsewhere, in a neighbouring doc, a variant name or the type.
- Anything about other code, such as what a sibling backend, another mode or the call site does.
  Such asides go stale as soon as the other side changes.
- Restatements of the code, and the self-evident, such as a constant whose name states its value.
- How the code differs from an earlier version, and the history of how a bug was found. Both
  belong in the commit message. Describe the code as it is.

Never state a mechanism you haven't verified. A comment explaining why something happens is read
as fact and outlives the session that guessed it. If the reason is a hypothesis, verify it or leave
it out.

## How to write it

Prefer the plain mechanical verb wherever one has the same meaning. Each phrase on the left was
rejected in review, and the one on the right replaced it:

- `AbandonBody` says nothing can produce another → `AbandonBody` is signaled
- ..., which it answers by closing the connection → ..., which causes it to close the connection
- an empty chunk carries nothing and is dropped → empty chunks are dropped
- the declared length is full → the declared length was exceeded
- nothing further may go on the wire → nothing further will be sent
- `Err` is why the body cannot be completed → `Err` explains why the body cannot be completed
- trim to what the length still admits → trim so the total doesn't exceed the declared length
- a body the guest writes is held to it; a host body is not, since the host drains that stream
  itself → enforced for guest-produced streams

Code doesn't "say", "want", "decide", "answer" or "know". Avoid metaphors such as "carries",
"seam", "cut", "rings", "stands in", "owing" or "holds X to Y". A compact verb without a plainer
equivalent ("outranks", "supersedes") is fine. A figurative verb standing in for an ordinary one is
not.

Also avoid:

- "X is what/how/where Y". Say what happens: not "reaching the length is how we know it was sent
  whole", but "a body that delivered its whole declared length was sent whole".
- Em-dash asides, semicolon splices and `*emphasis*`, including mid-sentence bold. Each marks a
  sentence that should be two plain ones. A colon introducing a list, an appositive or a
  definition is fine.
- Shouting in capitals or bold.
- Sentence fragments. "So that an error response can still be sent…" is not a sentence.
- Reversals ("Where it can, X. Where it can't, Y.") and aphorisms.
- Filler: "Note that this ensures", "This approach allows for", "It's worth noting", "This is
  important because".
- Hedging: "This might be needed", "This could potentially".

Use plain first person for decisions the code makes ("so we release all pending futures to ensure
they don't leak"). Put the common case first and the exception second. Prefix a genuinely secondary
aside with `Note:` instead of folding it into the same sentence. Backtick every identifier.

Spec-step comments (`// Step N:` scaffolding quoting a specification's algorithm) are exempt. Keep
their prescribed form verbatim.

## Idiomatic English

These constructions are grammatical but not idiomatic English. Each item gives the fix:

- A noun followed by a clause with "that" dropped and a heavy or quantified subject: "interfaces no
  feature owns" becomes "interfaces not owned by any feature". "The pool this allocator borrows
  pages from" becomes "the pool from which this allocator borrows pages". A short pronoun subject
  is fine: "the modules it imports".
- A verb that repeats the identifier: "the hook [`set_before_export`] set" becomes "the hook set by
  [`set_before_export`]".
- A possessive with its noun dropped: "come first among the composition's [imports]", "as a native
  `Error`'s [is]".
- "one", "ones" or "none" standing in for a noun mentioned far earlier, and `None` next to "none".
- An appositive inside a subject ("its own imports, the interfaces the stubbed ones use, come
  first"), or a parameter note splitting a verb from its object ("Link `runtime`, the core module,
  with `bindings`, …, into a component").
- A line comment opening with a participle and no subject: "Instantiated before the main instance,
  so …". Name the subject. In doc comments, a follow-up sentence such as "Called by X." is fine.
- "with `flag`" for "if `flag` is set", and "where" for "if" ("`None` where no length was
  declared").
- A doc opening with another function's name to mean "like X, but": write "Like [`x`], but …". A
  doc that is a bare noun phrase on a parameter ("`value` as an object, or …"): start it with
  "Returns".
- A later clause with its verb dropped: "fulfills with its value, and a `future` without a payload
  with `undefined`". Repeat the verb.
- "converted as `ReadableStream.from` converts it": write "with the same rules as".
- "The most N the pool keeps" means "the maximum number of". "And why" as a noun means "and the
  reason". Overused "of its own": write "its own X", "a separate X" or "a dedicated X".
- A situation labeled with a judgment: "a disabled feature's interface among them is a conflict",
  "doing both is an error", "settling twice is a no-op". Say what happens: "if the world uses an
  interface of a disabled feature, an error is reported", "settling twice does nothing". "The
  default implementation is a no-op" is fine: there the subject is the implementation.
- A bare "stays" or "remains" for something that isn't removed: "a dependency-only one stays".
  Write "is kept". "Stays pending" and "stays in the buffer" are fine.
- Two unrelated facts joined with "and" ("the class lives in the shared-types module, and an
  exported interface names an imported resource"). Write one sentence per topic.
- "Nothing" as the object of a verb, to say that an action doesn't happen: "a pull that enqueues
  nothing", "the writer writes nothing", "registers nothing then". Negate the verb and name what
  isn't acted on: "a pull that doesn't enqueue a chunk", "no bytes are written", "doesn't register
  a send". "Does nothing", "has nothing left" and "nothing else is pending" are fine.

## Length

Match the comment density and doc-block length of the surrounding code. Before writing, sample the
file's existing blocks. Before reporting work done, cut your own blocks to that norm. The usual
violation is a 15 to 25 line doc block in a file whose typical block is 2 to 5 lines. A test's doc
comment states what the test checks and how it could regress, not the investigation that produced
it.

## Revising existing prose

Don't rewrite a comment that already reads correctly on one read. Clumsy is not a defect. Fix only
what is wrong, ambiguous or breaks a rule above, and leave the rest alone. Rewriting prose that
worked turns correct comments into fragments. Keep a sweep's diff small enough that each change is
justified by naming the rule it fixes.

Don't infer a new rule from one review edit. An edit usually removes something on this list rather
than establishing a new convention, so check that first. Applying an invented rule across a file
produces a diff nobody can review.

## Documentation and agent instructions

Documentation is written for human readers. Instructions addressed to an agent, such as what to put
in subagent prompts, review procedures, or what to report, go in `AGENTS.md` or `CLAUDE.md`. Facts
about the system stay in the documentation even when they are phrased as instructions.
