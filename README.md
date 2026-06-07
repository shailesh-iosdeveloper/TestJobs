# TestJobs — iOS Job Browser App

A clean and simple iOS app to browse, search and explore job listings from top companies around the world.

---

## 📱 What the App Does

| Feature | Description |
|---|---|
| **Browse Jobs** | Scroll through 25 job listings from companies like Apple, Google, Spotify and more |
| **Live Search** | Type a job title or company name — results update automatically as you type |
| **Job Details** | Tap any job to read the full description, salary range, location, requirements and benefits |
| **Loading Screen** | A smooth loading indicator appears while the app fetches data |
| **Empty & Error States** | Clear messages when no results are found or something goes wrong, with a retry button |
| **Pull to Refresh** | Swipe down on any screen to reload |

---

## 🖥️ What You Need

- A **Mac** (MacBook, iMac, or Mac Mini)
- **Xcode 16** or later — download it free from the [Mac App Store](https://apps.apple.com/app/xcode/id497799835)
- No iPhone required — the app can run inside a built-in iPhone Simulator on your Mac

---

## ▶️ How to Run

**Step 1 — Open the project**
- Find the file called **`TestJobs.xcodeproj`** in the project folder
- Double-click it — Xcode will open automatically

**Step 2 — Select a device**
- At the top of Xcode, find the device bar that reads something like **"TestJobs › iPhone 16"**
- Leave it as is to use the Simulator, or plug in your iPhone and select it from the list

**Step 3 — Press Play**
- Click the **▶ button** in the top-left corner of Xcode
- Or press **⌘ R** on your keyboard
- The app will build and launch in 10–20 seconds

---

## 📖 How to Use the App

1. **App opens** → a brief loading screen appears
2. **Job list loads** → scroll up and down to browse all available jobs
3. **Search** → tap the search bar at the top and type a job title (e.g. *"iOS"*) or company name (e.g. *"Google"*)
4. **View details** → tap any job card to open the full detail screen
5. **Go back** → tap the back arrow in the top-left to return to the list

---

## ❓ Common Issues

**Xcode says "Signing requires a development team"**
Go to the project settings in Xcode → click **TestJobs** in the left sidebar → under *Signing & Capabilities*, sign in with your Apple ID.

**iPhone shows "Untrusted Developer"**
On your iPhone go to **Settings → General → VPN & Device Management** → tap your Apple ID → tap **Trust**.

**App shows an error screen**
Tap **Try Again**. If it keeps happening, press the **■ Stop** button in Xcode and run again with **▶**.

---

## 📂 Inside the Project

```
TestJobs/
├── Models/       Data structures (Job details, loading states)
├── Services/     Loads job data from a local file
├── ViewModels/   Logic that sits between the data and the screens
├── Views/        All screens and UI components
├── Utilities/    Shared text constants used across the app
└── Resources/    jobs.json — the file containing all 25 job listings
```

---

*Built with Swift · SwiftUI · iOS 17+ · Xcode 16*
