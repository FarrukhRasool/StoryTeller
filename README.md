<div align="center">

# 🎅 StoryTeller

### Bedtime stories, told to your child by a living, breathing Santa Claus.

An iOS app that pairs an AI story engine with a real-time streaming avatar, so children don't *read* a story — they watch Santa tell it to them, and talk back.

<br>

![Platform](https://img.shields.io/badge/platform-iOS%2018.2%2B-black?style=for-the-badge&logo=apple)
![Swift](https://img.shields.io/badge/Swift-5-F05138?style=for-the-badge&logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-0071e3?style=for-the-badge&logo=swift&logoColor=white)
![LiveKit](https://img.shields.io/badge/LiveKit-WebRTC-1FD5A2?style=for-the-badge)
![LiveAvatar](https://img.shields.io/badge/LiveAvatar-FULL%20Mode-6E56CF?style=for-the-badge)

<br>

<img src="Pics/Screenshot%202026-08-04%20at%203.49.04%E2%80%AFAM.png" width="380" alt="Santa telling a story live in the app">

<sub><i>Santa, live. The glowing border means he's mid-sentence.</i></sub>

</div>

<br>

## 📽️ See it running

**[▶ Watch the demo (Pics/Demo.mov)](Pics/Demo.mov)** — a full session end to end: sign in, pick a story, and Santa starts talking.

<br>

## ✨ What it does

Most kids' story apps hand you a wall of text and a *Read Aloud* button. StoryTeller replaces that with a face.

You ask for a story. A Python story engine writes one — pulling from Project Gutenberg's public-domain library when a real book fits the request, or generating an original when it doesn't. The finished story is then handed to a photoreal Santa avatar who performs it in real time over WebRTC, lips synced, in his own fireplace-lit study.

And because the avatar is a live conversational session rather than a video file, the child can interrupt and ask questions. Santa answers in character.

|  |  |
| :-- | :-- |
| 🎭 **A real avatar, not a video** | Sub-second streaming video and audio over LiveKit. Santa reacts, blinks, and gestures while he speaks. |
| 📖 **Real books when they exist** | The story engine reaches for Project Gutenberg first, so classics arrive as their authors wrote them. |
| ✍️ **Original stories when they don't** | No matching book? An LLM writes one tuned to the child's age and chosen themes. |
| 💬 **Interruptible** | Ask Santa something mid-story. He replies in character, then picks the thread back up. |
| 🗂️ **Every story is kept** | Conversations persist server-side and can be reopened, continued, or deleted. |
| 👶 **Built around the child** | Age and favourite genres are captured at signup and shape everything that follows. |

<br>

## 📱 The app

<div align="center">

| Sign in | Create account | Story categories | Conversations |
| :---: | :---: | :---: | :---: |
| <img src="Pics/Simulator%20Screenshot%20-%20iPhone%2017%20Pro%20-%202026-08-04%20at%2003.00.48.png" width="190"> | <img src="Pics/Simulator%20Screenshot%20-%20iPhone%2017%20Pro%20-%202026-08-04%20at%2003.03.45.png" width="190"> | <img src="Pics/Simulator%20Screenshot%20-%20iPhone%2017%20Pro%20-%202026-08-04%20at%2003.03.49.png" width="190"> | <img src="Pics/Simulator%20Screenshot%20-%20iPhone%2017%20Pro%20-%202026-08-04%20at%2003.34.45.png" width="190"> |
| Santa-themed dark UI | Age and genre shape the stories | Eight genres to pick from | Saved stories, with their source |

</div>

<br>

## 🏗️ How it works

Three moving parts. The iOS app is the only one in this repository.

```mermaid
flowchart LR
    subgraph app["📱 iOS App"]
        UI["SwiftUI Views"]
        VM["InteractiveAvatarView.ViewModel"]
        UI <--> VM
    end

    subgraph backend["🐍 Story Engine — external"]
        AUTH["/auth/*"]
        STORY["/stories/create"]
        CONV["/conversations"]
    end

    subgraph la["☁️ LiveAvatar"]
        REST["Session REST API"]
        ROOM["LiveKit Room"]
    end

    VM -->|"1 · prompt"| STORY
    STORY -->|"2 · story text"| VM
    VM -->|"3 · avatar.speak_text"| ROOM
    ROOM -->|"4 · video + audio"| UI
    ROOM -.->|"events"| VM
    VM -->|"session lifecycle"| REST
    REST -.->|"room credentials"| ROOM
    VM <--> AUTH
    VM <--> CONV

    style app fill:#1a1a2e,stroke:#6E56CF,color:#fff
    style backend fill:#1a2e1a,stroke:#4CAF50,color:#fff
    style la fill:#2e1a2e,stroke:#E91E63,color:#fff
```

### The design decision that matters

LiveAvatar's FULL mode ships with its own LLM, STT and TTS — point it at a prompt and it will hold a conversation by itself. **StoryTeller deliberately bypasses that brain.**

Stories come from the Python engine instead, and are pushed to the avatar *verbatim* using the `avatar.speak_text` command. The avatar is treated as a mouth, not a mind.

That keeps the story logic — Gutenberg lookups, age filtering, intent routing, conversation memory — entirely in the backend where it can be tested, versioned and improved, while the avatar layer stays swappable. The hosted persona is left with just two small jobs: the opening greeting, and answering off-script questions in Santa's voice.

### A session, start to finish

```mermaid
sequenceDiagram
    participant U as 👧 Child
    participant A as 📱 App
    participant S as 🐍 Story Engine
    participant L as ☁️ LiveAvatar
    participant R as 🎥 LiveKit Room

    A->>L: POST /v1/sessions/token
    L-->>A: session_token
    A->>L: POST /v1/sessions/start
    L-->>A: livekit_url + client_token
    A->>R: connect
    R-->>A: 🎅 video track subscribed
    Note over A,R: Santa greets the child

    U->>A: "Tell me a story about a dragon"
    A->>S: POST /stories/create
    S-->>A: { title, story, source }
    A->>R: publish avatar.speak_text
    R-->>U: 🔊 Santa performs the story
    R-->>A: transcription + speaking events

    loop every 45s
        A->>L: POST /v1/sessions/keep-alive
    end

    A->>L: POST /v1/sessions/stop
```

### Talking to the avatar

Commands and events travel over LiveKit **data channels**, split across two topics:

| Direction | Topic | Carries |
| :-- | :-- | :-- |
| App → Avatar | `agent-control` | `avatar.speak_text`, `avatar.interrupt` |
| Avatar → App | `agent-response` | speech, transcription and session events |

Events the app decodes today:

```
avatar.speak_started          avatar.speak_ended
avatar.transcription.chunk    avatar.transcription
user.started_speaking         user.stopped_speaking
user.transcription.chunk      user.transcription
session.state_updated         session.stopped
```

Transcriptions arrive twice — streamed word-by-word as `.chunk` events for a live caption feel, then once more in full. `StreamingEventDecoder` marks the latter with `isFinal` so the UI replaces rather than duplicates.

<br>

## 📂 Project structure

```
InteractiveAvatarDemo/
├── App/
│   ├── InteractiveAvatarDemoApp.swift   # entry point, NavigationStack routing
│   ├── HomeLandingView.swift
│   ├── AppTheme.swift
│   └── User.swift                       # LoggedInUser, SessionManager
│
├── AIAgent/
│   ├── Api/
│   │   ├── ApiConfig.swift              # base URL, context, topics, intervals
│   │   ├── ApiRequest.swift             # generic async request + ApiError
│   │   ├── Streaming.swift              # LiveAvatar session endpoints
│   │   ├── BedTimeAPIs.swift            # story engine: auth, stories, conversations
│   │   ├── Secrets.example.swift        # template — committed
│   │   └── Secrets.swift                # your API key — gitignored
│   │
│   ├── Model/
│   │   ├── InteractiveAvatarPreview.swift   # avatar definition + session params
│   │   ├── StreamingEventDecoder.swift      # agent-response event parsing
│   │   └── InteractiveAvatarChatMessage.swift
│   │
│   ├── ViewModel/
│   │   ├── InteractiveAvatarView+ViewModel.swift  # session lifecycle, speak()
│   │   └── ViewModel+RoomDelegate.swift           # LiveKit callbacks
│   │
│   └── Views/
│       ├── InteractiveAvatarView.swift            # avatar screen
│       ├── InteractiveAvatarVideoView.swift       # the video surface
│       ├── InteractiveAvatarChatControlView.swift
│       ├── InteractiveAvatarChatHistoryView.swift
│       ├── Conversations/                         # list, detail, row
│       └── SigIn/                                 # sign in, sign up
│
└── Utilities/
```

<br>

## 🚀 Getting started

### You'll need

- **Xcode 16+** and an iOS 18.2 simulator or device
- A **LiveAvatar account** — [app.liveavatar.com](https://app.liveavatar.com) (the free tier includes 10 credits)
- The **story engine** running locally on port `8000` *(separate repository)*

### 1 · Add your API key

`Secrets.swift` is gitignored so keys never reach the repository. Create it from the template:

```bash
cp InteractiveAvatarDemo/AIAgent/Api/Secrets.example.swift \
   InteractiveAvatarDemo/AIAgent/Api/Secrets.swift
```

Then uncomment the body and drop in your key:

```swift
import Foundation

enum Secrets {
    static let liveAvatarApiKey: String = "<your-liveavatar-api-key>"
}
```

### 2 · Create a context

A **context** is the avatar's persona — its prompt and opening line. Contexts belong to a single account, so you need your own:

```bash
curl -X POST https://api.liveavatar.com/v1/contexts \
  -H "X-API-KEY: <your-liveavatar-api-key>" \
  -H "content-type: application/json" \
  -d '{
    "name": "Santa Storyteller",
    "prompt": "You are Santa Claus, a warm and jolly storyteller for children. Nearly everything you say is supplied to you verbatim to speak aloud, so simply deliver it with warmth and character.",
    "opening_text": "Ho ho ho! Hello there, my friend. Settle in — I have a story just for you."
  }'
```

Copy the returned `id` into `ApiConfig.contextId`.

> [!IMPORTANT]
> Contexts are account-scoped. Change the API key and the old context ID stops resolving — token creation fails with `Context not found`.

### 3 · Start the story engine

The app expects it at `http://localhost:8000`. If yours lives elsewhere, update the URLs in `BedTimeAPIs.swift`.

### 4 · Run

```bash
open InteractiveAvatarDemo.xcodeproj
```

Dependencies resolve through Swift Package Manager on first build. Sign up inside the app, pick a genre, and Santa appears.

<br>

## ⚙️ Configuration

Everything lives in `AIAgent/Api/ApiConfig.swift`:

| Key | Purpose |
| :-- | :-- |
| `baseUrl` | LiveAvatar API root — `https://api.liveavatar.com` |
| `apiKey` | Reads from `Secrets.liveAvatarApiKey` |
| `contextId` | The persona the avatar runs with |
| `agentControlTopic` | Outbound data-channel topic |
| `agentResponseTopic` | Inbound data-channel topic |
| `keepAliveInterval` | Ping cadence, `45s`, comfortably inside the session cap |

The avatar itself is defined in `InteractiveAvatarPreview.santa` — currently **Santa Fireplace Front** (`1c690fe7-…`), a public 1080p avatar with its own matching voice. Swap the ID to change who tells the story.

<br>

## 💳 Credits & sessions

LiveAvatar bills by the minute of live session time, and only once a session actually starts.

| | |
| :-- | :-- |
| **FULL mode** | 2 credits / minute |
| **LITE mode** | 1 credit / minute |
| **Free tier** | 10 credits ≈ 5 minutes, no overage |

Worth knowing while developing:

- **Minting a token is free.** `POST /v1/sessions/token` costs nothing, so it's a safe way to validate your key, avatar and context before spending anything. `POST /v1/sessions/start` is the billing event.
- **Sandbox mode is free.** Pass `is_sandbox: true` to test the whole pipeline without credits. It only runs the Wayne avatar (`dd73ea75-…`) and caps sessions at roughly a minute.
- **Sessions outlive the app.** Backgrounding or killing the app doesn't stop the session server-side; it bills on until it times out. Call `stop()`, or check for strays:

```bash
curl -H "X-API-KEY: <key>" "https://api.liveavatar.com/v1/sessions?type=active"
curl -H "X-API-KEY: <key>" "https://api.liveavatar.com/v1/users/credits"
```

<br>

## 🩺 Troubleshooting

<details>
<summary><b>404 on every <code>/v1/streaming.*</code> call</b></summary>

<br>

You're on HeyGen's retired Interactive Avatar API. The entire `/v1/streaming.*` namespace was sunset and now returns a plain HTML 404 — no API key will bring it back, and HeyGen's own docs redirect real-time avatars to LiveAvatar. This app targets `api.liveavatar.com`, which is the successor.

</details>

<details>
<summary><b><code>403 — No credits available for start session</code></b></summary>

<br>

The account is out of credits, or below the one-minute minimum a session needs to start. Check the balance, and note that LiveAvatar settles billing after the fact, so a balance read during a session can look healthier than it is.

</details>

<details>
<summary><b><code>404 — Context not found</code></b></summary>

<br>

`ApiConfig.contextId` belongs to a different account than the current API key. Create a fresh context (step 2 above) and update the ID.

</details>

<details>
<summary><b>Audio plays but the avatar never appears</b></summary>

<br>

A LiveAvatar room holds two remote participants: a control agent publishing only muted audio, and `heygen`, which publishes the video. Dictionary ordering isn't stable, so selecting "the first remote participant" picks the wrong one about half the time — while audio still plays, because LiveKit plays every subscribed audio track regardless of what any view is bound to.

Select on what a participant actually publishes:

```swift
room.remoteParticipants.values.first { $0.mainVideoPublication != nil }
```

</details>

<details>
<summary><b>Sessions ending on their own, mid-story</b></summary>

<br>

`InteractiveAvatarChatControlView.message` is a computed property SwiftUI evaluates during body rendering, and it calls `viewModel.stop()`. It fires whenever `shouldShowRoomView` is false while `isPreparingRoom` is false and there's no error — which happens for real if the avatar's video track arrives later than the fixed 4-second preparing timer. Session teardown belongs in a lifecycle callback, not a getter.

</details>

<br>

## 🧰 Built with

| | |
| :-- | :-- |
| [LiveKit Swift SDK](https://github.com/livekit/client-sdk-swift) `2.15.3` | WebRTC transport, room state, data channels |
| [Alamofire](https://github.com/Alamofire/Alamofire) `5.12.0` | HTTP for both APIs |
| [SDWebImageSwiftUI](https://github.com/SDWebImage/SDWebImageSwiftUI) `3.1.4` | Avatar preview loading |
| [LiveAvatar](https://docs.liveavatar.com) FULL mode | The real-time avatar itself |
| SwiftUI + Combine | UI and state |

<br>

---

<div align="center">
<sub>Built with ❤️ and a lot of ☕ — so that bedtime always has a storyteller.</sub>
</div>
