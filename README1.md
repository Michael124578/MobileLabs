## Task 6: Security Rules & Database Architecture

### Questions
1. **Why is presence in Realtime Database and profiles in Firestore?**
   Presence is stored in Realtime Database because it natively supports `.info/connected` and server-side `onDisconnect()` hooks for low-latency connection state updates, whereas profiles are stored in Cloud Firestore because it provides structured document collections that can be easily queried and sorted (such as ordering gamers by `name`).

2. **Which line of your rules stops traveler A from editing traveler B's profile, and what could A do if that line were missing?**
   The condition `request.auth.uid == userId` stops traveler A from editing traveler B's profile, and if that line were missing, any signed-in user could overwrite or spoof another traveler's profile fields (such as changing their name or game style) as long as the payload kept `userId` matching the document ID.