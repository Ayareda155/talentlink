# TalentLink demo video script

Target length: 3 minutes 50 seconds. Spoken words: about 415.
Read at a calm, normal pace. Do not rush. Pause for one second between beats.

Recording setup: screen recording on the laptop for the web demo beats, phone
screen recording for the biometric beat, and your face for the opening and the
closing shot.

---

## Beat 1 - 0:00 to 0:22 | On camera, app icon on screen

"Hi, I'm Aya Reda. This is TalentLink, my graduation project for the mobile app
development track. It's a Flutter app that helps learners join company training
sessions, track their progress, and prove they showed up in person. Everything
you'll see runs on the same code base you can open in the repository, and the
web demo is live if you want to try it yourself."

## Beat 2 - 0:22 to 0:45 | Screen: login screen

"Let me start where a learner starts: the sign-in screen. The fields are
validated as you type, and errors appear inline, so nobody gets stuck. I'll
create a new account here, with a name, an email and a password, and the app
opens straight into the dashboard."

## Beat 3 - 0:45 to 1:15 | Screen: dashboard, then open a module and mark it complete

"This is the learning dashboard. The progress bar at the top is calculated from
the modules below, it is not hard-coded. Each module comes from a REST payload
that is mapped into typed models. Watch what happens when I open a module and
mark it complete: the progress updates immediately, and it is saved per account,
so a different login sees different progress."

## Beat 4 - 1:15 to 1:45 | Screen: cohort events list, scroll slowly

"Next, the events screen. Each card shows the cover image, the trainer, the venue
and the start time. More importantly, every card states its check-in window. It
opens thirty minutes before the session and closes thirty minutes after it
starts. That rule lives in the domain layer, so the screen cannot drift from it."

## Beat 5 - 1:45 to 2:18 | Screen: open one event, show the map and the disabled check-in

"Here is the check-in page. The map shows the venue, my own position, and the
distance between us. Because the window has not opened yet, the check-in button
is disabled, and the page tells me exactly when it will open. That is deliberate:
the app explains the rule instead of failing silently."

## Beat 6 - 2:18 to 2:50 | Phone: profile screen, set photo, then fingerprint unlock

"On the profile screen I can set my photo from the camera or the gallery, and see
my account details. On the phone build there is also biometric sign-in. Here it
is on my device: fingerprint unlock, so I can get back into my account without
typing my password."

## Beat 7 - 2:50 to 3:25 | Screen: architecture diagram or the lib folder tree

"Behind the screens, the project uses Clean Architecture. Every feature has three
layers: data, domain and presentation, all wired through a single dependency
injection root. Business rules live in the domain layer, which is why the same
code runs against Firebase in production and against an offline demo backend
here, and why all twenty-eight tests pass."

## Beat 8 - 3:25 to 3:50 | On camera, app on screen behind you

"To close: TalentLink handles the whole learner journey, from sign-up to
learning, attending and checking in with a real location, with honest handling of
permissions and errors. Thank you for watching."

---

## Delivery notes

- Speak a little slower than you think you need to. The script is short on
  purpose; silence reads as confidence.
- Say the numbers plainly: "thirty minutes", "twenty-eight tests".
- If a beat runs long, cut the last sentence of Beat 3 or Beat 7 first.
- Keep the mouse movement slow and deliberate, and never show the browser
  toolbar jumping between tabs.
- Export as MP4 at 1080p. Check that the recording shows the app full screen,
  not a small window inside a desktop.
