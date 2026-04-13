# FocusBoy Xcode Setup Guide (MVP)

Follow these steps to deploy FocusBoy to your physical device. Note: Using Screen Time APIs requires a **paid Apple Developer Account** to set up the necessary capabilities.

## 1. Project Info & Capabilities
1.  Open `FocusBoyApp.xcodeproj` in Xcode.
2.  Select the **FocusBoyApp** target in the Project Navigator.
3.  Go to the **Signing & Capabilities** tab.
4.  Add the **Family Controls** capability.
5.  Add the **App Groups** capability.
    *   Click `+` to add a new group.
    *   Name it `group.com.placeholder.FocusBoy` (or anything unique).
    *   **CRITICAL**: If you change the name, update the `appGroupId` in `FocusManager.swift`, `MonitorExtension.swift`, and `ShieldConfiguration.swift`.

## 2. Add System Extensions
You need to add two new targets to the project:

### A. Device Activity Monitor (Blocking Logic)
1.  Go to **File > New > Target**.
2.  Select **Device Activity Monitor Extension**.
3.  Product Name: `FocusBoyMonitor`.
4.  Once created, go to its **Signing & Capabilities** tab and add the **App Groups** capability. Select the same group you created in Step 1.
5.  Replace the contents of `MonitorExtension.swift` with the code I provided.

### B. Shield Configuration (Block Screen UI)
1.  Go to **File > New > Target**.
2.  Select **Shield Configuration Extension**.
3.  Product Name: `FocusBoyShieldUI`.
4.  Add the **App Groups** capability (same group).
5.  Replace the contents of `ShieldConfiguration.swift` with the code I provided.

## 3. Run the App
1.  Connect your physical iPhone.
2.  Select your device as the run destination in Xcode.
3.  Build and Run.
4.  Tap **"Grant Screen Time Access"** on your phone.
5.  Tap **"Select Apps to Block"** and choose Instagram.
6.  Tap **"Start Focus Session"**.

---
**Note on Fixed Range**: The current MVP is hardcoded to block apps between **09:00 AM and 05:00 PM (17:00)** if the session is active. You can change this in `FocusManager.swift`.
