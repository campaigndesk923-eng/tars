# Moving to the new database: the 4 clicks (Divij, about 2 minutes)

Do this only when you are ready. The Google Sheet stays as the frozen backup. Nothing is deleted.

0. (Once, done by the helper) In Supabase SQL Editor run `002_kv.sql` and then `003_grants_kv.sql`. Without 003 the move stops with "missing a permission".
1. Open the app, press **Setup**, scroll to **6. New database**.
2. Type the **new login password** you set in Supabase (the one that is not the exposed one) into the password box. The URL, key and email are already filled in. Press **Save details**.
3. Press **Copy data and switch**. Wait for "Done. 6,076 members and N marks copied and checked. Reloading…". If it says anything else, it stopped and changed nothing.
4. After the reload, open **People** and check the Home numbers are the same as before. Every other phone or laptop switches by itself within a minute or when it next opens.

Undo: Setup > 6. New database > **Go back to the Google Sheet**. It copies new work back first, then every device follows.

What I checked on a test copy: wrong password stops safely; move copies every member and mark and compares them exactly before switching; four and ten devices marking at once with 5% failures lose nothing; nothing is written to the Sheet after the move; rollback brings every mark back and devices follow.
Not checked: the real Supabase server itself (I cannot sign in). The first real tap is the first real test.
