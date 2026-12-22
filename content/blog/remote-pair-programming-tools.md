---
title: 8 Remote Pair Programming Tools for Learners (Free Ones First)
description: Eight tools for pair programming remotely, from free screen sharing to shared editors and git handovers, with current free-plan limits and which one to pick.
date: 2026-12-05
---

Look up remote pair programming tools and two names come up again and again: VS Code Live Share and JetBrains Code With Me. Both are winding down. Microsoft has put Live Share into maintenance mode, and JetBrains is closing Code With Me in early 2027.

The good news is that you don't need either. Pairing remotely comes down to a voice call, a way for both of you to see the code, and a way to swap who's typing, and most pairs already have the tools for all three.

Below are eight options, starting with the free ones and ending with the paid tools and when they're worth it. Prices and limits are as of December 2026.

If you haven't paired before, our guide to [the driver/navigator technique](/blog/driver-navigator-pair-programming) covers how to run the session itself. This post is about the setup.

## What you actually need

Every setup below covers the same three things, just in a different way:

- **A voice call**, so you can think out loud together.
- **A way for both of you to see the code**, as it's being written.
- **A way to swap who's typing**, so both of you spend time at the keyboard.

Some tools cover all three, some cover one, and most pairs end up combining two of them.

## A call and a shared screen

The simplest setup. One person shares their screen with the editor open, the other watches and navigates. Nothing to install beyond the call app.

### 1. Discord

Many learners already have Discord open, which makes it the easiest place to start. Start a call, share your screen, and you're pairing. It's free, with one catch. On a free account, screen sharing runs at up to 720p and 30 frames per second ([Discord's support page](https://support.discord.com/hc/hi-in/articles/360040816151-Go-Live-and-Screen-Share)), so small code text can look blurry. Increase the editor's font size before you start. Your partner will thank you.

### 2. Google Meet

A good choice if one of you doesn't use Discord. On a free Google account, one-on-one calls can run for up to 24 hours, which is more than any pairing session needs. Calls with three or more people end after 60 minutes, so if you pair as a group, plan for a short break and a new link.

### 3. Zoom

Zoom works, but the free plan ends every meeting after 40 minutes, including one-on-one calls. If you use it, treat the cutoff as a built-in break and swap roles when it hits.

The limit of this whole setup: only the person sharing has the code. To swap, the other person needs the code on their own computer, which is where tools 4 to 6 come in.

## A shared editor

Instead of watching a video of someone's editor, both of you work in the same files, each in your own editor, with your own cursor.

### 4. VS Code Live Share

For years this was the standard answer. Live Share lets you [edit and debug together in real time](https://learn.microsoft.com/en-us/visualstudio/liveshare/), share a terminal, and even open the other person's local web app in your browser. Your partner doesn't need to install anything: they can join from a link in the browser.

It's still free and still works in VS Code. But Microsoft has put it into [maintenance mode, with no new features planned](https://learn.microsoft.com/en-us/visualstudio/liveshare/maintenance-mode), and removed it completely from Visual Studio 2026. Use it, but don't build a long-term routine that depends on it.

### 5. Zed

[Zed](https://zed.dev/) is a newer code editor with collaboration built in, and it's included in every plan, [including the free one](https://zed.dev/pricing). You sign in, share a project, and your partner can edit with you in real time. Zed's channels add voice chat, so you don't need a separate call. It runs on macOS, Windows and Linux.

One thing to know before you share: [sharing a project gives your partner access to those files on your computer](https://zed.dev/docs/collaboration). That's fine with someone you've agreed to pair with, but it's a reason not to share a project with a stranger. The bigger catch is that you both need to use Zed, which is a lot to ask if one of you is happy in VS Code.

A note on JetBrains: if you use IntelliJ, PyCharm or another JetBrains IDE, you may see Code With Me recommended. JetBrains is [shutting it down](https://blog.jetbrains.com/platform/2026/03/sunsetting-code-with-me/), with the service closing in the first quarter of 2027, so it's not worth starting with.

## Handing the code over with git

### 6. Git (and mob.sh)

This one isn't a pairing tool at all, which is exactly why it lasts. Put your project in a shared GitHub repository that you both can push to. Pair over a call with screen sharing, and when it's time to swap, the driver pushes and the new driver pulls:

```bash
# the driver, when it's time to swap
git add .
git commit -m "WIP: swap"
git push

# the new driver
git pull
```

Now the other person shares their screen and carries on from the same spot. It takes a few seconds, works with any editor and any call app, and both of you end up with the full history of what you built.

If you swap often, a small open-source tool like [mob.sh](https://mob.sh/) does the same handover in one command, so nobody has to commit and pull by hand.

## Paid tools

### 7. Tuple

[Tuple](https://tuple.app/pricing) is built specifically for pair programming: fast screen sharing with remote control, and one click to switch who's sharing. It costs $30 per user per month after a 14-day trial, and a guest can join for free if the host pays. It runs on macOS and Windows, with Linux in alpha.

It's aimed at professional teams. While you're learning, the free options above cover the same ground.

### 8. Replit

Replit runs your code in the browser, so neither of you has to install anything, and it has real-time collaboration. But [inviting collaborators needs a paid plan](https://docs.replit.com/replit-workspace/workspace-features/multiplayer), and the free Starter plan is [no longer open to new users](https://docs.replit.com/billing/plans/starter-plan). If you already pay for it, it's a convenient way to pair. If not, it's not the place to start.

## Which one to pick

- **You're just starting:** Discord or Google Meet, with one person sharing their screen. You can be pairing in five minutes.
- **You both want to type in the same files:** VS Code Live Share while it lasts, or Zed if you're both willing to try it.
- **You pair every week:** add git handovers on top of the call. It's the setup least likely to break when a tool changes.

The setup takes an evening to get right, and after that you'll stop thinking about it. The harder part is usually having someone to pair with in the first place. Our guide on [how to find a coding buddy](/blog/how-to-find-a-coding-buddy) covers where to look, and [Pairin](/users/sign_up?ref=blog-remote-pair-programming-tools-end) is built for that step: you post what you want to learn, talk to the people who apply, and commit only when it feels like a good fit.
