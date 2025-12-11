# iOS Video Player - Production Grade Architecture

Welcome to the **Scalable & Robust** implementation of the Video Player challenge.

While the MVP version (linked below) focused on speed, this repository demonstrates how I structure a feature for a **real-world production environment** where maintainability, testability, and user experience are critical.

### 🔙 Looking for the MVP?
If you want to see the rapid prototype version (Single ViewModel, speed-focused), check the sister repository:
👉 **[https://github.com/alex4861/VideoPlayer-MVP]**

---

## The Engineering Mindset: Why this complexity?

In a professional environment, a Video Player is rarely a standalone view. It interacts with the audio session, network conditions, device orientation, and app lifecycle.

This solution applies **Clean Architecture principles** to solve common pitfalls that simple implementations often ignore, such as:
* Race conditions during playback state changes.
* Memory leaks when observing `AVPlayer`.
* Poor user experience during buffering or network stalling.
* Inconsistent rotation behavior in SwiftUI.

## Architecture Breakdown

I separated responsibilities into three distinct layers to ensure the code is modular and testable.

### 1. The Service Layer: `PlaybackManager`
**Role:** The core engine of the feature". It encapsulates all `AVKit` logic.
* **Protocol Oriented:** Defined via `PlaybackManagerProtocol` to allow mocking in Unit Tests.
* **Reactive State:** Exposes playback state (`buffering`, `playing`, `stopped`) using **Combine** publishers, not just simple booleans.
* **Robustness:**
    * **Buffering & Stalling:** It listens to `isPlaybackBufferEmpty` and `isPlaybackLikelyToKeepUp`. If the network drops, the UI knows immediately to show a loading spinner.
    * **Audio Session:** Configures `AVAudioSession` to ensure audio plays correctly even if the device is in silent mode.

### 2. The ViewModel: `ViewModel`
**Role:** The "Binder". It adapts the Service layer data for the UI.
* **State Management:** It transforms raw `CMTime` values into user-friendly strings (e.g., "00:15 / 10:00").
* **User Intent vs. System State:** It distinguishes between what the user *wants* (e.g., "Pause for scrubbing") and what the system *is doing* (e.g., "Buffering"), preventing UI glitches during seeking.
* **Auto-Hide Logic:** Includes a debounced timer (`Combine`) to hide controls automatically after 4 seconds of inactivity.

### 3. The UI Layer: `ContentView` & Components
**Role:** The "Face". Dumb components that only render state.
* **Separation:** The Slider and Buttons are reusable components (`TrackOnlySlider`, `VideoButton`).
* **Orientation Handling:** SwiftUI can be tricky with rotation. I implemented a forced rotation mechanism via `AppDelegate` and `UIWindowScene` to ensure the fullscreen experience works flawlessly on both iOS 15 and 16+.

---

## Key Technical Decisions

### Why Combine and not Async/Await?
Targeting **iOS 15.6** ensures broad device compatibility. For this version, **Combine** is the industry standard for handling continuous streams of data (like video progress updates). It offers superior stability and memory management for this specific use case compared to early implementations of Swift Concurrency.

### Orientation Management
Video players require specific orientation behaviors (force landscape on fullscreen, revert on dismiss). Since SwiftUI's native tools for this were limited in iOS 15, I implemented a bridge to `UIInterfaceOrientationMask` to give us full control over the device rotation, providing a polished native feel.

## Features Checklist
This version goes beyond the basics:
* ✅ **Resilience:** Handles network stalls and buffering states gracefully.
* ✅ **Lifecycle Safe:** Pauses video automatically when the view disappears or app goes to background.
* ✅ **Architecture:** Decoupled logic (MVVM + Service Pattern).
* ✅ **UX Polish:** Auto-hiding controls and smooth seeking.

## Requirements
* **Minimum Target:** iOS 15.6
* **Dependencies:** None (Pure Swift/AVFoundation).

