// Five shadcn Typeset builder fixtures, adapted to native Typst.
// See LICENSE and README.md for the upstream source and image credits.
#import "typeset.typ": typeset, tasks
#set document(title: "shadcn Typeset · Five examples")
#show: typeset.with(
  measure: "70ch",
  heading-font: "Geist",
  body-font: "Geist",
  mono-font: "Geist Mono",
  size: 15,
  leading: 1.6,
  flow: 1.25em,
  page-width: 210mm,
  page-height: 297mm,
  margin: 0.5in,
)

// Docs
= Building a Streaming Chatbot
The `useChat` hook makes it effortless to create a conversational user interface for your chatbot application. It enables the streaming of chat messages from your AI provider, manages the chat state, and updates the UI automatically as new messages arrive.

To summarize, the `useChat` hook provides the following features:

- *Message Streaming*: All the messages from the AI provider are streamed to the chat UI in real-time.
- *Managed States*: The hook manages the states for input, messages, status, error and more for you.
- *Seamless Integration*: Easily integrate your chat AI into any design or layout with minimal effort.

In this guide, you will learn how to use the `useChat` hook to create a chatbot application with real-time message streaming. Check out our #link("https://ai-sdk.dev/docs/ai-sdk-ui/chatbot-tool-usage")[chatbot with tools guide] to learn how to use tools in your chatbot.

== Example
The request flow works like this:

+ The user submits a message and `sendMessage` posts it to your API route.
+ Your route calls the provider and returns a UI message stream.
+ The hook appends chunks to the last message as they arrive, re-rendering as it goes.

```
'use client';

import { useChat } from '@ai-sdk/react';

export default function Chat() {
  const { messages, sendMessage, status } = useChat();

  return (
    <>
      {messages.map(message => (
        <Message key={message.id} message={message} />
      ))}
      <ChatInput
        onSubmit={text => sendMessage({ text })}
        disabled={status !== 'ready'}
      />
    </>
  );
}
```

```
import { openai } from '@ai-sdk/openai';
import { convertToModelMessages, streamText } from 'ai';

export async function POST(req: Request) {
  const { messages } = await req.json();

  const result = streamText({
    model: openai('gpt-4o'),
    messages: await convertToModelMessages(messages),
  });

  return result.toUIMessageStreamResponse();
}
```

#quote(block: true)[
The UI messages have a new `parts` property that contains the message parts. We recommend rendering the messages using the `parts` property instead of the `content` property. The parts property supports different message types, including text, tool invocation, and tool result, and allows for more flexible and complex chat UIs.
]

In the `Page` component, the `useChat` hook will request to your AI provider endpoint whenever the user sends a message using `sendMessage`. The messages are then streamed back in real-time and displayed in the chat UI.

== Customized UI
`useChat` also provides ways to manage the chat message states via code, show status, and update messages without being triggered by user interactions.

=== Status
The `useChat` hook returns a `status`. It has the following possible values:

- `submitted`: The message has been sent to the API and we're awaiting the start of the response stream.
- `streaming`: The response is actively streaming in from the API, receiving chunks of data.
- `ready`: The full response has been received and processed; a new user message can be submitted.
- `error`: An error occurred during the API request, preventing successful completion.

```
const { messages, sendMessage, status, stop } = useChat({
  transport: new DefaultChatTransport({ api: '/api/chat' }),
});

// ...

{(status === 'submitted' || status === 'streaming') && (
  <div>
    {status === 'submitted' && <Spinner />}
    <button type="button" onClick={() => stop()}>
      Stop
    </button>
  </div>
)}
```

=== Error State
Similarly, the `error` state reflects the error object thrown during the fetch request. It can be used to display an error message, disable the submit button, or show a retry button:

#quote(block: true)[
We recommend showing a generic error message to the user, such as "Something went wrong." This is a good practice to avoid leaking information from the server.
]

```
const { messages, sendMessage, error, regenerate } = useChat({
  transport: new DefaultChatTransport({ api: '/api/chat' }),
});

// ...

{error && (
  <>
    <div>An error occurred.</div>
    <button type="button" onClick={() => regenerate()}>
      Retry
    </button>
  </>
)}
```

=== Cancellation and regeneration
It's also a common use case to abort the response message while it's still streaming back from the AI provider. You can do this by calling the `stop` function returned by the `useChat` hook.

```
const { stop, status } = useChat();

  Stop
```

#divider()

== API reference
=== useChat(options)
Creates a chat helper. All options are optional; the defaults talk to `/api/chat` and render at native stream speed.

#table(
  columns: (0.9fr, 1.55fr, 1.55fr),
  table.header(text(weight: 500, [Prop]), text(weight: 500, [Type]), text(weight: 500, [Description])),
  [`transport`], [`ChatTransport<`#h(0pt, weak: true)`UIMessage>`], [How messages reach your API route],
  [`messages`], [`UIMessage[]`], [Initial messages to seed the conversation],
  [`onFinish`], [`(event: FinishEvent)` `=> void`], [Runs when the assistant response completes],
  [`onError`], [`(error: Error)` `=> void`], [Runs when the fetch request fails],
  [`throttle`], [`number`], [Milliseconds between UI updates while streaming],
)

== Event Callbacks
`useChat` provides optional event callbacks that you can use to handle different stages of the chatbot lifecycle:

- `onFinish`: Called when the assistant response is completed. The event includes the response message, all messages, and flags for abort, disconnect, and errors.
- `onError`: Called when an error occurs during the fetch request.
- `onData`: Called whenever a data part is received.

These callbacks can be used to trigger additional actions, such as logging, analytics, or custom UI updates.

```
const { messages } = useChat({
  onFinish: ({ message }) => saveToHistory(message),
  onError: error => console.error(error),
});
```

#divider()

== Math
Display math sits in the flow rhythm and scrolls when it runs long. Inline math like $e^(i pi) + 1 = 0$ rides the line without stretching it.

=== Display
The quadratic formula, as a block:

$ x = frac(- b plus.minus sqrt(b^2 - 4 a c), 2 a) $

Prose continues after the block at the normal distance, so equations read as part of the argument, not decoration.

=== Overflow
A long expansion scrolls inside its own box instead of breaking the column:

$ (a + b)^4 = a^4 + 4 a^3 b + 6 a^2 b^2 + 4 a b^3 + b^4 $

#pagebreak(weak: true)

// Chat
= Next.js startup profiling

#quote(block: true)[My Next.js dev server takes forever to start. How do I figure out what's actually slow?]

Slow dev startup in Next.js almost always comes down to one of three things: module count, heavy config work at boot, or something outside the compiler entirely. Here's how to narrow it down fast.

=== 1. Get a baseline
Start the server with profiling on and note the two numbers it prints:

```
NEXT_TURBOPACK_TRACING=1 next dev
```

- *Startup time*: everything before "Ready". Config loading, env files, plugins.
- *First compile*: the time after you hit a route. Module graph size lives here.

=== 2. Check the usual suspects
#table(
  columns: (1fr, 2fr),
  table.header(text(weight: 500, [Symptom]), text(weight: 500, [Likely cause])),
  [Slow before "Ready"], [Heavy `next.config`, sync I/O in config, large `.env` cascade],
  [Slow first page], [Barrel files pulling in whole icon or UI libraries],
  [Slow every save], [Type checking or lint running in the dev loop],
)

The barrel-file one is the classic. A single `import { Check } from "lucide-react"` through a barrel can pull thousands of modules into the graph. Fix it with:

```
// next.config.ts
const nextConfig = {
  experimental: {
    optimizePackageImports: ["lucide-react", "@acme/ui"],
  },
}
```

=== 3. Measure, don't guess
If neither jumps out, generate a trace and look at the actual spans:

```
next dev
# reproduce the slow start, then:
next internal trace .next/trace
```

#quote(block: true)[
Compare against a bare `create-next-app` on the same machine first. If that's also slow, the problem is your machine or antivirus scanning `node_modules`, not your app.
]

Want to paste the first few lines of your trace output? I can point at the exact span that's eating the time.

#pagebreak(weak: true)

// Article
= A Morning at the Letterpress Museum
The first thing you notice is the smell: machine oil, paper dust, and a century of ink that never fully dries. The second thing is the sound. A working letterpress shop is not quiet, and the museum on Greer Street keeps three presses working, because, as the docent told me within a minute of my arrival, _a silent press is just furniture_.

I went because I write software that arranges text on screens, and I had started to suspect that everything hard about my job had been solved a hundred years ago by people with steel tools and no undo. I left four hours later with ink on my sleeve and a notebook full of confirmations.

#figure(
  image("assets/ink.jpg", width: 100%, alt: "Textured surface, worn by use."),
  caption: [Ink before it becomes language.],
)

== The composing room
Type lives in shallow wooden drawers called cases, and the layout of a case is itself a piece of interface design: the letters you reach for most sit nearest your hand, in the biggest compartments. Nobody alphabetized them. The arrangement was settled by frequency, argued over for a generation, and then never changed again, which is roughly the story of every good default I have ever shipped.

A compositor working at full speed sets about two thousand characters an hour, reading the manuscript with one eye while the other confirms each pick. The docent, a retired compositor named *Ruth Okafor*, demonstrated without looking down once. When I asked how long that took to learn she said, "The hands take a year. Knowing when a line is wrong takes ten."

#quote(block: true)[
Every em of space in this room is a physical object. You want more air between two lines, you go get the lead and you carry it back. It keeps your opinions about spacing very honest.
]

That line rearranged something in my head. The strips of lead that printers wedged between lines of type are why we still say #link("https://en.wikipedia.org/wiki/Leading")[leading]. On my screen, spacing is a number I can change in a keystroke, and so I change it constantly, carelessly. Ruth's shop had exactly four widths of lead, and the whole trade agreed on them, and a hundred years of books came out beautiful anyway. Constraint was not the obstacle to the craft. It was the craft.

== What the metal knows
#figure(
  image("assets/paper.jpg", width: 57%, alt: "Recycled paper, up close."),
  caption: [Space is material.],
)

Three things the metal insists on, which screens let us forget:

- *Space is material.* Word spaces, line leads, and margins are objects with widths. Nothing is "auto." Someone chose everything.
- *Hierarchy is expensive.* Changing size means walking to a different case. Printers built emphasis from weight and space first because size was the costly move, and their pages read better for it.
- *The page is finished before it is printed.* A locked-up chase either holds together or it doesn't. There is a satisfying finality to it that no deploy has ever given me.

None of this is nostalgia, or not only. The constraints were real costs, and digital type was right to remove them. But removal has a second-order effect: when nothing is expensive, nothing forces a decision, and unforced decisions drift. The printers' defaults survived because changing them was work. Ours have to survive on discipline, which is a weaker material.

#divider()

== Field notes
Practical things I wrote down, in the order I wrote them:

+ Ruth sets solid (no leading) only for lines shorter than the alphabet. Anything longer gets air. Our line-length rules agree, which pleased me more than it should have.
+ The shop's "house style" fits on an index card taped inside a cabinet door. Four leads, two faces, three sizes. An entire design system, physically enumerable.
+ Apprentices learn distribution (putting type away) before composition. You learn a system by returning things to it.

The museum runs open studio on the first Saturday of every month, and they will let you set your own name if you ask. Mine came out crooked. Ruth looked at it for a moment and said it was a common beginner's error: I had been so careful choosing the letters that I forgot to check the spaces. I have been thinking about that all week.

_The Greer Street Press Museum is open Thursday through Sunday. If you go, bring a jacket; the composing room is kept cold for the metal._

#pagebreak(weak: true)

// Changelog
#let release-date(body) = block(above: 0pt, below: 2em, sticky: true, emph(body))

= Changelog
== v2.4.0
#release-date[June 18, 2026]

- *Added:* `store.batch(fn)` groups multiple writes into a single notification. Listeners observe only the final state.
- *Added:* a `name` option for devtools traces; anonymous stores now display as `store#3` instead of `undefined`.
- *Changed:* selectors are memoized per subscriber, cutting re-render counts roughly in half on wide stores.
- *Fixed:* subscribing during a notification no longer skips the next update.
- *Fixed:* `equals` is respected for the initial `useStore` read, matching the documented behavior.

=== Breaking changes
The deprecated `store.update()` alias is removed. Replace it with `store.set()`\; the signature is identical:

```
- store.update((s) => ({ count: s.count + 1 }))
+ store.set((s) => ({ count: s.count + 1 }))
```

== v2.3.1
#release-date[May 30, 2026]

- *Fixed:* a race where two synchronous writes in the same tick could notify in reverse order under React's concurrent rendering.
- *Docs:* clarified that stores must be hoisted out of components, with a lint rule to catch it.

== v2.3.0
#release-date[May 12, 2026]

- *Added:* React Native support; `useStore` no longer touches `window`.
- *Deprecated:* `store.update()`, removed in v2.4.0. A console warning links to the migration note.
- *Performance:* subscription bookkeeping moved from an array to a Set; unsubscribe is now O(1).

#pagebreak(weak: true)

// Notes
= Platform sync: week 27
_July 3, 2026 · 25 min · recording available_

== Decisions
- Ship the streaming endpoint behind a flag on Tuesday; full rollout gated on the p95 latency holding under 800ms for 48 hours.
- Adopt cursor pagination for the activity feed. Offset stays on the admin tables only, capped at page 500.
- Postpone the queue migration to Q3. Nobody could name a current failure it fixes.

== Action items
#tasks(
  (true, [*Mia:* flag config + kill switch for the streaming endpoint]),
  (false, [*Devon:* latency dashboard with the 800ms line drawn on it]),
  (false, [*Sam:* write the cursor encoding RFC, one page max]),
  (false, [*Priya:* close out the three stale runbook pages before Friday]),
)

== Discussion
- Streaming rollout
  - Retry behavior on disconnect is still client-defined; server sends `retry-after` but nobody reads it.
  - Agreement: the SDK should honor it, apps that hand-roll fetch are on their own.
    - Devon volunteered to add it to the SDK changelog as a “behavior change” callout.
- On-call load
  - Pages are down 40% since the alert dedup work. Two of the remaining alerts are known-noisy and owned by nobody.
  - Priya takes both; if they can't be fixed in an hour each, they get deleted.

#quote(block: true)[
“If an alert has fired twelve times and been actioned zero times, it isn't an alert, it's a screensaver.”
]
