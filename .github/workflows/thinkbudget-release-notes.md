Test build of the thinking-budget work — **not** an official Ollama release, and not endorsed by the Ollama project. It exists so people can try the feature and report what breaks.

## New in this build

**Rebased onto Ollama `v0.40.26`** (was `v0.40.25`). llama.cpp moves from
`b13494` to `b13665`, so the runtime archives are rebuilt; the ones from
`0.40.25-thinkbudget` do not match this build. MLX and MLX-C do not move, and
the MLX archives are upstream's `v0.40.26` ones. Upstream adds a native agent
to `ollama run`, with tools behind permission prompts, and saves and loads
chats as JSON in `ollama run -x`; rewrites Muse Glimmer's tool
calling, and on a response cut off by the token limit leaves out a Glimmer
call it had not finished reading; accepts blank tool call arguments on the
OpenAI endpoints and buffers streamed Responses API text and reasoning per
item; refuses to start the MLX runner on a CUDA build with no visible GPU;
and on macOS links CoreGraphics so GGUF models load on macOS 14 and fixes
the installer's app launch path. llama.cpp `b13665` adds the `quark`
architecture, and upstream now patches llama.cpp to turn off a Vulkan flash
attention tuning that more than halves prompt speed on RDNA2 cards with
AMD's Windows driver.

Every carried patch applies to the new base with the same changes it made
before. A tool call the model did not finish writing before the token limit
is still dropped for every parser, as before; upstream's new cut-off
handling covers only Glimmer.

## Also in this build, from 0.40.25-thinkbudget

**Rebased onto Ollama `v0.40.25`** (was `v0.40.24`). llama.cpp moves from
`b13448` to `b13494`, so the runtime archives are rebuilt; the ones from
`0.40.24-thinkbudget` and `0.40.24-1-thinkbudget` do not match this build. MLX
and MLX-C do not move, and the MLX archives are upstream's `v0.40.25` ones.
Upstream adds NemoChonk (Mistral 5) and Muse Glimmer 1.5 on the MLX runner;
drafts the next speculative block on the MLX runner while the current one is
verified; tokenizes message text that spells a control token (such as a
literal `<|im_end|>` typed by a user) as text rather than as the token, on
both runners; and skips opening a browser for `ollama signin` on a headless
Linux machine. llama.cpp `b13494` lets llama-server pause and recompute a
request when the unified KV cache is full instead of failing it, and adds
Glimmer 1.5 vision and video.

**The thinking budget is not armed for NemoChonk.** It thinks inside
`[THINK]`…`[/THINK]`, and upstream's new parser for it names no tags, so a
`think_budget` set for it is not enforced. Upstream runs it on the MLX runner,
which ignores the budget anyway.

Every carried patch applies to the new base with the same changes it made
before. The thinking budget needed a merge by hand where upstream added the
control-token segments to the same completion requests the budget's fields
go into: both are passed.

## Also in this build, from 0.40.24-1-thinkbudget

**Windows: `OllamaSetup.exe`, and the tray updates itself.** Every release of
this series carries an installer from now on. The tray's updater checks this
fork's releases and, with auto-update on, downloads the newer installer,
checks it against the release's published sha256 (it is unsigned, so the
signature check upstream relies on would reject it), and applies it at the
next restart. Until now it found each new release and declined it for having
no installer. MLX is fetched at install; see Known limits.

## Also in this build, from 0.40.24-thinkbudget

**Rebased onto Ollama `v0.40.24`** (was `v0.40.23`). llama.cpp moves from
`b13269` to `b13448`, so the runtime archives are rebuilt; the ones from
`0.40.23-thinkbudget` do not match this build. MLX and MLX-C do not move, and
the MLX archives are upstream's `v0.40.24` ones. Upstream adds MXFP8 kernels
for Qwen 4 and Qwen 3.8 Flash on the MLX runner; renders MolmoWeb 2's browser
actions; on the OpenAI endpoints resolves a tool result's name from the call
before it and keeps numeric constraints in Responses tool schemas; counts
macOS swap-outs as memory pressure; and aborts a cloud response interrupted
by a server panic.

**A Qwen tool call the parser cannot read comes back as text, with tools or
without.** Upstream now returns such a call as text when the request has no
tools, and still fails the request when it has some. This build keeps returning
it as text in both cases: failing midway through an agent's turn leaves the
client nothing safe to retry. The text now keeps the whitespace
around the call, as upstream's does. A call that only dropped a closing tag is
still repaired into a call rather than returned.

Every other carried patch applies to the new base with the same changes it
made before.

## Also in this build, from 0.40.23-thinkbudget

**Rebased onto Ollama `v0.40.23`** (was `v0.40.22`). llama.cpp moves from
`b13085` to `b13269`, so the runtime archives are rebuilt; the ones from
`0.40.22-thinkbudget` do not match this build. MLX moves too (MLX-C does not),
and the MLX archives are upstream's `v0.40.23` ones. Upstream adds GLM 5.3 and
GLM 5.3 Flash, Nemotron 3.5 Decision 8B, Cloudflare Clef 2 and Inkling 2 Small
on the MLX runner; supports Nemotron Bolt through the Gemma 4 path; aligns the
DeepSeek V4.1 templates and thinking levels with the publisher's; on the
OpenAI endpoints honors `max_completion_tokens` and accepts the `json_object`
text format in responses; on the Anthropic endpoint reports `max_tokens` on a
tool turn cut short by the limit; keeps tool calls that arrive alongside parsed
text; and reports a llama-server stream that fails partway through.

**The Anthropic endpoint takes both an effort and a budget.** Upstream now maps
`output_config.effort` onto the model's thinking level when thinking is
enabled. This build keeps `thinking.budget_tokens` as a token budget beside it:
a request that sends both gets the level and the bound.

**DeepSeek V4.1's parser names its thinking and tool-call tags.** Where the
model runs on llama.cpp, a thinking budget set for it can now be enforced;
before, the budget had no tags to arm on. Upstream runs it on the MLX runner,
where these tags change nothing.

A tool call cut off by the output limit is still dropped rather than handed
over, now also when upstream returns it next to text. Every other carried patch
applies to the new base with the same changes it made before.

## Also in this build, from 0.40.22-thinkbudget

**Rebased onto Ollama `v0.40.22`** (was `v0.40.21`). llama.cpp moves from
`b12973` to `b13085`, so the runtime archives are rebuilt; the ones from
`0.40.21-thinkbudget` do not match this build. MLX and MLX-C move too, and the
MLX archives are upstream's `v0.40.22` ones. Upstream adds DeepSeek V4.1 Flash
on the MLX runner (Apple hardware, at least 300 GB of memory); pages inactive
MLX conversations to disk and restores them later; makes the MLX runner honor
stop sequences; reports a chat or generate stream that ends before done as
interrupted; sets `ollama run`'s thinking levels from the model, so Qwen 4
offers off, low, high and xhigh; and adds B300 (sm103) to the Windows CUDA
build.

Every carried patch applies to the new base with the same changes it made
before, without a merge by hand.

## Also in this build, from 0.40.21-thinkbudget

**Rebased onto Ollama `v0.40.21`** (was `v0.40.19`; `v0.40.20` is included).
llama.cpp moves from `b12734` to `b12973`, so the runtime archives are
rebuilt; the ones from `0.40.19-thinkbudget` do not match this build. MLX moves
too (MLX-C does not), and the MLX archives are upstream's `v0.40.21` ones.
Upstream adds Molmo 3 on the MLX runner, with grounding, and Qwen 4 on the MLX
runner; builds llama-server for one more NVIDIA Blackwell architecture (sm120)
on ARM64; lets `ollama show` list several licenses; and on the OpenAI endpoints
ends a stream that fails midway with an error frame and `[DONE]`, and gives each
response its own ID.

**Gemma 4 tool calls that cannot be read still come back as text.** Upstream
now parses Gemma 4 tool calls in one place and, when a call cannot be read,
ends the response with an error naming the tool. This build keeps its own
behaviour there: the unreadable call is returned as content, tags included, the
turn ends normally, and the call does not run. Upstream's new repair for an
object left open inside an array is included. A call the model closed itself
but left without its final `}` is still repaired, as before; one cut off
without a closing tag is not.

Every other carried patch applies to the new base with the same changes it made
before.

## Also in this build, from 0.40.19-thinkbudget

**Rebased onto Ollama `v0.40.19`** (was `v0.40.18`). llama.cpp moves from
`b12651` to `b12734`, so the runtime archives are rebuilt; the ones from
`0.40.18-thinkbudget` do not match this build. MLX and MLX-C stay at the same
versions, and the MLX archives are upstream's `v0.40.19` ones. Upstream makes
Inkling 2 faster on Apple silicon for short conversations and with draft
models, and stops the MLX runner holding on to memory it no longer needs while
running experimental Qwen 4 models.

Every carried patch applies to the new base with the same changes it made
before, without a merge by hand.

## Also in this build, from 0.40.18-thinkbudget

**Rebased onto Ollama `v0.40.18`** (was `v0.40.17`). llama.cpp moves from
`b12257` to `b12651`, so the runtime archives are rebuilt; the ones from
`0.40.17-thinkbudget` and `0.40.17-1-thinkbudget` do not match this build.
MLX and MLX-C stay at the same versions, and the MLX archives are upstream's
`v0.40.18` ones. Upstream drops JetPack 5 builds for Jetson devices (JetPack 6
is unchanged) and makes Inkling 2 faster on Apple silicon.

Every carried patch applies to the new base with the same changes it made
before. One needed a merge by hand: the MLX runner's fix for a model pulled for
both runners adds tests to a file upstream now creates with tests of its own,
and both sets are kept.

**Sampling defaults match llama.cpp's** (new in `0.40.17-1-thinkbudget`).
`top_p` defaults to 0.95 and `min_p` to 0.05, as in llama.cpp, instead of 0.9
and 0. A model or request that sets them is unaffected.

## Also in this build, from 0.40.17-thinkbudget

**Rebased onto Ollama `v0.40.17`** (was `v0.40.16`). llama.cpp moves from
`b12177` to `b12257`, so the runtime archives are rebuilt; the ones from
`0.40.16-thinkbudget` do not match this build. MLX and MLX-C move too, and the
MLX archives are upstream's `v0.40.17` ones. Upstream adds Inkling 2 Mini on
the MLX runner and lets the MLX runner generate for several requests at once.
A request that turns thinking off on a model that cannot turn it off (gpt-oss)
now gets that model's lowest level instead of an error. Changing the context
shift setting between requests no longer reloads the model. Tool schemas keep
keywords Ollama does not model (`default`, `minimum`, `format` and the like).
On Windows, integrated GPUs keep weights out of pinned host memory, and Vulkan
integrated GPUs load with mmap.

A thinking budget is not a thinking level: turning thinking off still sets no
budget, and the lowest level a model falls back to is passed to its template
as a level, as before.

**Ripple models name their thinking tags.** Ripple's `<think>` and `</think>`
are ordinary text in its vocabulary, several tokens each, so a budget is armed
on them only by an engine that matches tags on the decoded text and says so.
Stock llama-server does not, so on it Ripple's thinking stays unbounded, as
before; and Ripple runs only on the MLX runner at this release, which ignores
the budget.

Every carried patch applies to the new base with the same changes it made
before. Three needed a merge by hand:

- the thinking budget, where upstream added structured-output framing to the
  same completion requests the budget's fields go into: both are passed;
- the memory accounting, where upstream taught the parser one more buffer kind
  (`h_nextn`, a draft model's buffer): it is counted, as upstream counts it;
- reusing a runner across two tags that share a model file, where upstream now
  reports why a loaded model must be reloaded: a tag that needs different
  llama-server flags gives "llama-server flags changed".

## Also in this build, from 0.40.16-thinkbudget


**Rebased onto Ollama `v0.40.16`** (was `v0.40.15`). llama.cpp moves from
`b12111` to `b12177`, so the runtime archives are rebuilt; the ones from
`0.40.15-thinkbudget` do not match this build. MLX stays at the same version,
and the MLX archives are upstream's `v0.40.16` ones. Upstream adds preview
support for Ripple models on the MLX runner and makes Qwen3.8 Flash Next use
less memory there, and the OpenAI-compatible API now forwards the truncation
option in Responses requests and returns an empty list from `/v1/models` when
no models are installed.

Ripple models run only on the MLX runner, so the thinking budget, which this
build enforces in llama-server, does not apply to them, as for every other
MLX model.

Every carried patch applies to the new base with the same changes it made
before, and none needed a merge by hand.

## Also in this build, from 0.40.15-thinkbudget

**Rebased onto Ollama `v0.40.15`** (was `v0.40.14`). llama.cpp moves from
`b11963` to `b12111`, so the runtime archives are rebuilt; the ones from
`0.40.14-thinkbudget` do not match this build. Upstream's Metal workaround
patch is gone, because llama.cpp now has the fix itself. MLX moves too, and
the MLX archives are upstream's `v0.40.15` ones; on Linux they now load their
bundled CUDA libraries in-process. Upstream lets llama-server take parallel
requests for recurrent and vision models, and adds a MiMo V2.6 renderer that
uses the Qwen 3.5 parser, so it inherits the Qwen 3.5 thinking and tool-call
fixes this build carries.

Every carried patch applies to the new base with the same changes it made
before. The memory-accounting patch needed one merge by hand where upstream
taught the parser two more buffer kinds (`layer input` and `rotation`): both
are counted, as upstream counts them.

## Also in this build, from 0.40.14-thinkbudget

**Rebased onto Ollama `v0.40.14`** (was `v0.40.13`). llama.cpp stays at
`b11963` and nothing under `llama/` changed, so the runtime archives are the
ones from `0.40.13-thinkbudget`, unchanged. Upstream no longer forces
`temperature`, `top_p` and the penalties on OpenAI-compatible requests that
leave them unset, so a model's own sampler defaults now apply there. MLX and
MLX-C are unchanged, and the MLX archives are upstream's `v0.40.14` ones.
Every carried patch applies to the new base with the same changes it made
before; none needed porting.

## Also in this build, from 0.40.13-thinkbudget

**Rebased onto Ollama `v0.40.13`** (was `v0.40.12`). llama.cpp moves from
`b11901` to `b11963`, so the runtime archives are rebuilt; the ones from
`0.40.12-thinkbudget` do not match this build. Upstream also added a llama.cpp
patch that works around a crash in Metal's unary kernels; it only affects
Apple GPUs and is carried here as is. MLX and MLX-C are unchanged, and the MLX
archives are upstream's `v0.40.13` ones. Every carried patch applies to the
new base with the same changes it made before; none needed porting.

## Also in this build, from 0.40.12-thinkbudget

**Rebased onto Ollama `v0.40.12`** (was `v0.40.11`). llama.cpp moves from
`b11845` to `b11901`, so the runtime archives are rebuilt; the ones from
`0.40.11-thinkbudget` do not match this build. MLX and MLX-C move too
(upstream's prompt speed-up for Gemma, Flint and Laguna), and the MLX archives
are upstream's `v0.40.12` ones. Every carried patch applies to the new base
with the same changes it made before; none needed porting. Upstream's new LFM3
parser is built on the Qwen 3.5 one, so it inherits the Qwen 3.5 thinking and
tool-call tags this build carries.

## Also in this build, from 0.40.11-thinkbudget

**Rebased onto Ollama `v0.40.11`** (was `v0.40.10`). llama.cpp moves from
`b11803` to `b11845`, so the runtime archives are rebuilt; MLX is unchanged.

**qwen3-coder tool calls: a literal `</function>` inside a value, and
parameters holding parameters.** Upstream's #19228 keeps a `</function>`
that a parameter's value contains, such as `text = "</function>"`, as text
instead of ending the call there. That is carried here too, with one
difference: when the parameter is never closed after it, the model dropped
`</parameter>` and this build still recovers the call, as it did before.
Upstream also stopped accepting calls with a missing closing tag; this build
keeps recovering them. One case is now refused, however: a parameter that holds
other parameters (an `edits` list of `oldText`/`newText`, with the outer
parameter never closed) used to come out as a call with an empty `edits` and
two arguments the model never wrote. It now comes back as text, unrecovered.

## Also in this build, from 0.40.10-thinkbudget

Rebased onto Ollama `v0.40.10`: upstream's one change updated the Gemma
renderers, and no carried patch needed porting.

## Also in this build, from 0.40.9-1-thinkbudget

**A thinking budget works again on models whose template opens the thinking
block.** Many templates, qwen3's and gemma4's among them, end the prompt with
the opening `<think>` tag, so the model never writes that tag itself. Ollama
tells llama-server where the thinking block starts so the budget can start
counting there, and llama.cpp `b11669` stopped reading that part of the
request. From `0.40.6-thinkbudget` through `0.40.9-thinkbudget`, a
`think_budget` on such a model was reported in the response but never
enforced: the model thought until it ran out of output tokens, often with no
answer. This build carries a llama.cpp patch that reads it again. The runtime
archives are rebuilt for it, so the ones from `0.40.9-thinkbudget` do not
match this build; the MLX archives are unchanged.

## Also in this build, from 0.40.9-thinkbudget

**Rebased onto Ollama `v0.40.9`, with llama.cpp `b11803`** (was `v0.40.6` and
`b11669`; `v0.40.7` and `v0.40.8` are skipped). Every carried patch applies to
the new base with the same changes it made before. Two needed porting onto
upstream's own changes: the 400 for an unreadable `think_budget` now sits in
the error mapping upstream split out of the request handlers, and one test was
updated for a scheduler field upstream made atomic. The runtime archives are
rebuilt for the new llama.cpp; the ones from `0.40.6-thinkbudget` do not match
this build.

**Thinking goes to the chat template only on assistant turns.** On models run
through llama-server's own chat template, a message's thinking was passed to
the template whatever its role. Only an assistant turn carries reasoning, but
a client can leave thinking on a user or tool message (the OpenAI-compatible
endpoint maps `reasoning` on any message into it), and a template that does
not check the role itself would then render it. Ollama's own renderers already
wrote thinking for assistant turns only; this path now does the same.

**The MLX archives no longer carry the CUDA libraries Ollama shares with
llama.cpp.** From 0.40.9, upstream keeps one copy of cuBLAS, cuBLASLt, the CUDA
runtime, NVRTC and nvJitLink, in the main archive's `lib/ollama/cuda_v13`, and
MLX loads them from there. The MLX archives on this release are upstream's
0.40.9 files, unchanged, so they need that folder next to them: extract them
over an Ollama 0.40.9 install, whose `cuda_v13` has those libraries. On
Windows, upstream's `mlx.dll` is now built to find cuDNN next to itself and
CUDA in `../cuda_v13`, instead of in the folders upstream's build machine had
them in, so this release has no `-reldir` zip: use
`ollama-windows-amd64-mlx.zip`.

**Also in this build, from the 0.40.6 series:**

**`ollama ps` reports a model's real size again.** Ollama works out how much
memory a loaded model uses by reading the buffer sizes llama-server prints as
it loads. Two things threw that count off. A line could arrive in two pieces,
because llama-server's output is read in chunks that do not end at line ends,
and a line that arrived in two pieces was not counted at all. And with a
speculative draft (an MTP model, or a separate draft model), the draft's
buffers carry the same names as the main model's, so they replaced them
instead of adding to them. A Qwen3.5 9B Q6_K with an MTP draft, fully on the
GPU, showed as 0.37 GB, then 0.88 GB after its first request; it now shows
9.93 GB, the size llama-server itself projects. The scheduler places models
by this number, so a model that looked small could be given room it did not
have.

**Rebased onto Ollama `v0.40.6`, with llama.cpp `b11669`** (was `v0.40.4` and
`b11521`; `v0.40.5` is skipped). Every carried patch applies to the new base
with the same changes it made before. Upstream moved MLX to `bebd6422`;
MLX-C is unchanged. The runtime archives are rebuilt for the new llama.cpp;
the ones from `0.40.4-thinkbudget` do not match this build.

**Gemma 4 no longer leaks a channel tag into its reasoning.** When Gemma 4
opened its thought channel again while it was already thinking, the tag and
the channel's name (`<|channel>thought`) showed up in the reasoning text. The
parser now drops them and continues the reasoning on a new line.

**A model pulled for both runners runs on MLX when asked to.** With the GGUF
and the MLX copy of a model both downloaded, a request with `runner: "mlx"`
started the MLX runner on the GGUF copy and failed with `config.json not
found in manifest` (Windows and Linux; Apple silicon picked MLX already). The
MLX runner now always opens the MLX copy.

**Also in this build, from the 0.40.4 series:**

**An unreadable `think_budget` is refused with 400, not 500.** A word that
names no share (`"think_budget": "bogus"`), a fraction, zero, a negative
number or a value that is neither a number nor a string was already refused,
with the reason, but answered as a server error. It is the client's error, so
`/api/chat` and `/api/generate` now answer 400, with the same message.

**Also in this build, from the 0.40.3 series:**

**Agent steps with thinking off no longer re-read the previous step.** With
thinking off, the Qwen3.5 renderer (also used for tev1 and the Qwen3.6 tags)
starts each reply after an empty think block. The history then rendered that
reply without the block, so the next request's prompt changed right after
`assistant`. Qwen3.5 and 3.6 can only resume their cache at a saved
checkpoint before that point, so every tool-calling step evaluated the whole
previous step again. A reply after the last user message is now rendered
exactly as it was generated. Measured through xOllama on qwen3.5:2b, thinking
off, three agent steps: step 2 reuses 757 of 778 prompt tokens (315 before),
step 3 1,282 of 1,303 (770 before). Gemma 4's large renderer had the same
mismatch with its empty thought channel and gets the same rule. Earlier turns,
before the last user message, keep the model's template form.

**A thinking level is no longer a thinking budget.** Until now `think` did two
jobs: a level such as `"high"` was handed to the model as its reasoning level
and was also read as a cap on thinking (half the response for `"high"`), and
that cap overruled `think_budget`. A number in `think` was a cap too. They are
two settings now:

- **`think`** is what it is in stock Ollama: `true`, `false`, or one of the
  model's own levels, handed to the model as written. It never caps anything.
  A number in `think` is refused, as stock refuses it. `reasoning_effort` on
  the OpenAI-compatible route is stock again as well (`minimal` is `low`).
- **`think_budget`** is the only cap: a token count, or `minimal`, `low`,
  `medium`, `high` or `max` as a share of the response (a sixteenth, an eighth,
  a quarter, a half, four fifths). Set it per request in `options`, or per
  model with `PARAMETER think_budget`. A request's value replaces the model's.

What changes for you:

- **Models that carry `PARAMETER think_budget` behave as before** when the
  request sends `think: true` or no `think` at all.
- **A request that sent a level to get a cap gets no cap from it any more.**
  Send `options.think_budget` instead. Example: `"think": "high"` used to cap
  thinking at half the response; now send `"think": true, "options":
  {"think_budget": "high"}` for the same cap, or keep `"think": "high"` beside
  it if the model has that level.
- **A level and a budget together both apply.** `"think": "low"` with
  `"think_budget": 8000` asks the model for its low level and caps thinking at
  8,000 tokens. Before, the level won and the 8,000 was ignored.
- **`think: 4096` is now an error.** Use `options.think_budget: 4096`.
- **A `think_budget` word that names no share is refused** instead of being
  accepted and capping nothing. A count written as a string (`"4096"`) is read
  as a count.
- **`ollama run --think=<n>`** no longer takes a number; `--think` is stock.
  Use `/set parameter think_budget <n>`.
- **Anthropic-compatible requests:** `thinking.budget_tokens` still caps
  thinking; it now travels as `think_budget`.
- `think_budget` and `think_budget_tokens` in responses and in `/api/show`
  report the budget from `think_budget` only. `/api/show` still takes `think`,
  but only `false` changes its answer.

**MLX runtimes are on this release, for every platform**, with
`mlx-runtime.txt` listing each file's sha256. Safetensors models run on MLX.
`ollama-linux-amd64-mlx.tar.zst`, `ollama-windows-amd64-mlx.zip` and
`ollama-darwin-mlx.tgz` are upstream's 0.40.9 bytes, unchanged.

**Everything else is carried unchanged**: the response-scoped reasoning
budget, the line-boundary close, Gemma 4 E2B/E4B assistant drafters, the
Modelfile round-trip fixes, and the Gemma 4, Qwen 3.5, LFM2 and qwen3-coder
parser fixes. The full list, with every patch's branch and commit, is
`PATCHES.json` on the `think-budget` branch: 29 patches on the `v0.40.9` tag.

`go test ./...` passes in full on this tree. The carried llama.cpp patches
apply in full to a fresh `b11803` checkout, and llama.cpp's own
`test-reasoning-budget` passes against it.

## Updating (unchanged since 0.34.2)

The 0.34.2 builds shipped the desktop app with three changes, on the
understanding that the app was what replaced these builds with stock ones. The
app *is* one of the things that does it, and those three changes stand:

- The update check asks **this fork's releases**, not `ollama.com`. Since these
  releases carry a binary and the runtime rather than an installer, the honest
  answer today is always "no update" — the intended resting state, not a
  failure.
- A staged installer is **discarded** when automatic updates are off, so the
  setting also clears what was downloaded before you turned it off.
- Settings that cannot be read are no longer treated as permission. Upstream
  logs a warning and upgrades anyway; this build declines.

**They were necessary and they were not sufficient.** On 2026-09-17 a machine
running this series was upgraded to stock 0.34.2 anyway, fifteen hours after
`0.34.0-thinkbudget` was installed on it — `ollama.exe` and `ollama app.exe`
replaced four seconds apart. Nothing in Ollama did it.

The **Microsoft Store** did, through the Windows Package Manager. Stock
Ollama's Inno Setup installer leaves an Add/Remove Programs entry, the winget
manifest for `Ollama.Ollama` carries no ProductCode, so the correlation is made
on DisplayName and Publisher — and that entry survives whatever binaries are
copied over the top. The Store then upgrades on its own schedule, in a separate
process that consults none of the three changes above.

What made it hard to see: a running server keeps the binary it has already
loaded. The upgraded machine went on answering `0.34.0-thinkbudget` for another
fourteen hours and only failed when it was restarted — at which point stock
0.34.2 did not start at all (`Failed to start: Unable to init instance`).

So these builds carry **`scripts/thinkbudget-install.ps1`**, which claims an
Add/Remove Programs identity of its own — its own AppId GUID,
`Ollama think-budget`, publisher `mann1x` — so there is nothing left for the
Store to match. It backs up the stock key first, refuses to swap binaries under
a running process, and then asks winget whether it worked rather than assuming:
afterwards `winget list --id Ollama.Ollama` answers *"No installed package
found matching input criteria."*

If you are running an earlier build of this series on Windows, that script is
worth running on its own (`-IdentityOnly`) even if you do not take this build.

## Known limits of this build

`ollama app.exe` here is **unsigned**, so Windows SmartScreen will warn the
first time you run it. It is attached as **`ollama-app-windows-amd64.exe`** and
must be renamed to **`ollama app.exe`** when you copy it in — GitHub rewrites
spaces in asset names.

**`OllamaSetup.exe`** installs this build in place of a stock install, under the
`Ollama think-budget` identity the Store cannot match, and is what the tray's
updater applies on its own from now on. It is **unsigned**: the updater accepts
it on the sha256 in this release's `sha256sum.txt` and nothing else. It does not
carry MLX, which would put it over GitHub's 2 GiB asset limit; it downloads this
release's `ollama-windows-amd64-mlx.zip` while installing, checked against a
sha256 compiled in, and installs without MLX if that download fails (the setup
log says why).

On **macOS** only the binary and runtime are shipped; the stock app is
unchanged and will still replace this build.
