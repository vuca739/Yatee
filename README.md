# YouTube (unofficial iPad client)

A lightweight, unofficial YouTube browsing and playback client for iPad, targeting iPadOS 15 and 16. The home-screen display name is YouTube; this project is not affiliated with or endorsed by Google or YouTube.

## Design

- No user-operated server, computer, Docker container, or Yattee Server is required.
- YouTube search, trending results, video details, and playback are obtained through a public Invidious API instance.
- The app can switch between public instances listed by the Invidious project and supports a custom instance URL.
- Video playback uses Apple's AVPlayer/AVPlayerViewController. The app does not bundle MPV or other large player frameworks.
- The interface uses iOS 15-compatible SwiftUI APIs and is designed for iPad.

Important: no server means no server that you operate. The app still depends on a public Invidious server to retrieve YouTube metadata and stream URLs. Public instances can be overloaded, blocked, or unavailable, and YouTube may change its systems. If one instance stops working, choose another in Settings. The official Invidious instance list is at https://docs.invidious.io/instances/.

## Included in this first rewrite

- Trending videos for Vietnam
- Search videos
- Video details and recommendations
- HLS playback with progressive MP4 fallback
- Stream quality selection when the instance provides separate formats
- Configurable public Invidious instance
- Split-view navigation for iPad

This is a focused rewrite, not a feature-for-feature port of every Yattee 2 feature. External websites that depend on yt-dlp/Yattee Server, account sync, SponsorBlock, and full subscription management are not included in this initial version.

## Build

Open YouTube.xcodeproj in Xcode 15 or newer, select the YouTube scheme, and run on an iPad with iPadOS 15 or newer. No third-party Swift packages are required.

## License and attribution

This is an independent rewrite created for the iPadOS 15-16 compatibility goal after reviewing Yattee 2.0.0-beta.278. It retains the AGPL-3.0 license; see LICENSE. This rewrite is unofficial and is not affiliated with Google or YouTube.