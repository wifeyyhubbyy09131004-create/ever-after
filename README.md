# Ever After — Our Little World

A private shared space for Clementine and HubbyBubby.

## Current update: QOL

The website and installable PWA use the same responsive `index.html` interface.

### Included
- Existing purple-and-sage light theme.
- Optional dark plum-and-sage theme, available on the sign-in screen and inside the shared space.
- Theme choice saved locally on each device.
- Supabase email/password sign-in and couple-member profile lookup.
- Shared calendar, notebook, messages, memories, application, and soundtrack.
- Realtime shared-entry refresh and in-app partner notifications.
- Local notebook draft recovery and read-only offline memory view.
- PWA manifest and service worker app-shell caching.

## Before release

1. Apply the notification SQL migration in `supabase/migrations/202612260001_notifications.sql` if it has not already been applied from the corrected file.
2. Test sign-in separately with both member accounts.
3. Test light/dark switching and refresh persistence on both devices.
4. Test creating a calendar appointment, notebook note, message, and memory from each account.
5. Verify partner notifications and mark-as-read.
6. Test sign-out, sign-in, and offline read-only behavior.
7. Only after those checks, merge the QOL pull request into `main` and deploy the website.

## Notification limitation

In-app notifications and browser alerts while Ever After is open are included. True push delivery while the app is fully closed still needs VAPID keys, push-subscription storage, and a deployed server-side Web Push sender.

## Privacy and secrets

Never commit Supabase service-role keys, passwords, or private push credentials. The browser client must use only the project's publishable/anon key with Row Level Security enabled.
