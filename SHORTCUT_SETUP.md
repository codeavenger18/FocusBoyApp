# The Intelligent Instagram Kickback

To make FocusBoy "Smart"—so it only blocks you when a session is actually active—you need to add a simple **If** statement to your Automation.

### Step 1: Open Your Existing Automation
1.  Go to the **Automation** tab in the Shortcuts app.
2.  Tap on your **"When Instagram is opened"** automation.

### Step 2: Add the "Smart" Logic
Replace your current action with these 3 steps:

1.  **Search for "FocusBoy"** and select the action **"Is FocusBoy Session Active?"**.
2.  **Search for "If"** and add the **If** action. 
    - It should look like this: `If [Is FocusBoy Session Active?] [has any value]` or `[is true]`.
3.  **Inside the "If" block** (between "If" and "Otherwise"), add your second action:
    - **"Log Instagram Attempt"** (This is what opens the app and counts the attempt).

### Your Shortcut should look EXACTLY like this:
> 🟦 **Is FocusBoy Session Active?**
>
> 📂 **If** [Is FocusBoy Session Active?] is true
> &nbsp;&nbsp;&nbsp;&nbsp;🟦 **Log Instagram Attempt**
> 📂 **Otherwise**
> &nbsp;&nbsp;&nbsp;&nbsp;*(Leave this empty)*
> 📂 **End If**

---
### What was missing in your screenshot:
In your screenshot, you have the actions stacked one after another. That means they run **every time**. By wrapping the "Log Instagram Attempt" inside an **If** block, it will only trigger when FocusBoy tells the shortcut that a session is actually on!
