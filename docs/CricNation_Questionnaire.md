# CricNation – Requirements Gathering Questionnaire

How to use: write your answer under each question. Skip what you don't know yet, and write "TBD" so it is visible. Items marked **(Pre-filled)** come from your earlier notes, so confirm or correct them. Once filled, this becomes the input for the PRD, user stories and the mobile app design.

## 1. Vision and Goals

**1.1 In one sentence, what problem does CricNation solve, and for whom?** 
Answer: A platform for amateur cricket teams covering team creation, ground booking, scoring, stats and take pictures/video snippets to share.

**1.2 What is the single most important outcome for the first 12 months? (users, bookings, revenue, data)** 
Answer: Ground Bookings and associated data

**1.3 Why would a player choose this over WhatsApp groups, CricHeroes or similar apps? What is your unfair advantage?**
Answer: Teams still need to book grounds, find opponents, and manage teams for each team

**1.4 Which city or region will you launch in first? Why?** 
Answer: Hyderabad. Home town with contacts to get started with the app, and also there is a rise in demand for such grounds here.

**1.5 What does success look like at 3, 6 and 12 months? (numbers)** 
Answer: Assuming we will be able to complete the MVP with the help of AI, here are the success criteria:

3 months: Complete MVP development, and testing. Launch the app by March 1st week
6 Months: Gather grounds info and have the teams onboard
12 months: Hit 100 bookings in a single week

## 2. Users and Personas

**2.1 List every type of user.** 
Answer: Here is the list:
1. Ground owner
2. Pitch Curator
3. Player 
4. Team Captain
5. Team manager
6. Scorer
7. Umpire 
8. Tournament organiser
9. Corporate organiser 
10. Viewer
11. Admin

**2.2 For each type: what are their top 3 needs and top 3 frustrations today?** 
Answer:

| User            | Needs                                                                                                                                                                     | Frustrations                                                                                                                                                                                                                 |
| --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Ground owner    | 1. Hassle free ground booking<br>2. Reminders to prepare pitch and amenities for the match<br>3. Send notifications to the teams                                          | 1. Double bookings / conflicts<br>2. Slow games and game going beyond slot time<br>3. Week day bookings                                                                                                                      |
| Player          | 1. Personal statistics<br>2. Game analysis<br>3. Ways to share peronal achievements or pictures over social media                                                         | 1. Basic info like personal stats, ground analysis require payment<br>2. Ads and overwhelmng screens<br>3. No basic amenities in the ground                                                                                  |
| Captain/Manager | 1. Ability to book ground<br>2. Have the team availability<br>3. Communication from ground and opposition teams<br>4. Need a way to sort batting/bowling order in the app | 1. Booking conflicts and confirmation<br>2. Player uncertainity<br>3. Cost splitting among teams<br>4. Communication from the grounds<br>5. Ability to use a single app for all rather than going to whatsapp for team comms |
| Scorer / Umpire | 1. Ability to score the match like how we do in the cricheroes or other apps.<br>2. Rules in case of any conflicts in the game                                            | 1. Usually no internet in the grounds so ability to score n sync it without network<br>2. Ability to undo/edit any ball of an over rather than undoing all the work till the ball.                                           |
| Organizer       | 1. Tournament Fixtures and scheduling<br>2. Grounds availability and slot blocking<br>3. Ledger/accounting<br>4. Supplies like match balls and cricket kits               |                                                                                                                                                                                                                              |
| Viewer          | 1. Ability to look for a team or player<br>2. View pictures or videos of any special moments<br>3. Live scores of ongoing matches                                         | 1. Ads                                                                                                                                                                                                                       |

**2.3 Who is the primary user for the first release? Who is secondary?**
Answer: Ground owner and Team Captains are both the primary users as the purpose of the app is to create a transaction between these two users.

**2.4 Age group, languages, device types and internet quality of the primary user?** 
Answer:

**2.5 Can one person hold multiple roles (e.g. player and captain and scorer)?** 
Answer:

## 3. Scope and Phasing

**3.1 Which features must be in the MVP, and which are explicitly later?** (Your notes list: team creation, ground and equipment booking with payment, offline scoring, stats, live telecast, then social profiles, tournaments, ground leasing or partnering.) Answer:

**3.2 If you could ship only ONE feature in 3 months, which would it be?** Answer:

**3.3 What is deliberately out of scope for now?** Answer:

**3.4 Are there deadlines or events driving the schedule (season start, a tournament, a pilot with a ground)?** Answer:

## 4. Team and Player Management

**4.1 How are teams created and joined? (invite link, QR, search, approval by captain)** Answer:

**4.2 What does a player profile contain? (photo, role, batting and bowling style, jersey number, location, availability)** Answer:

**4.3 Can a player belong to multiple teams? Can teams be merged or archived?** Answer:

**4.4 Do you need team chat, announcements, availability polls or squad selection?** Answer:

**4.5 How are players verified? (phone OTP, ID, none)** Answer:

## 5. Ground and Equipment Booking

**5.1 Who lists grounds? (you, ground owners self-serve, both) How will you onboard the first 10 grounds?** Answer:

**5.2 What information does a ground listing need? (photos, pitch type, turf or matting, nets, lights, facilities, slots, price, rules)** Answer:

**5.3 How does availability work? (fixed slots, hourly, full day, calendar sync with the owner's existing system)** Answer:

**5.4 Payment flow: full prepayment, advance, pay at ground? Who collects the money and when does the owner get paid?** Answer:

**5.5 Commission model (percentage, flat fee, tiered)? Different rates for partnered or low-performing grounds?** Answer:

**5.6 Cancellation, rescheduling, rain-out and no-show policy? Refund rules?** Answer:

**5.7 Equipment: rent, buy or both? Who owns the inventory, and how are delivery, return and damage handled?** Answer:

**5.8 Do ground owners need their own app or dashboard? What should it show?** Answer:

## 6. Match Scoring

**6.1 Who scores a match? (anyone on either team, a neutral scorer, both)** Answer:

**6.2 Match formats to support (T10, T20, ODI, box cricket, tennis ball, hardball, custom overs, Test)? Which rules (powerplay, free hit, super over, DLS)?** Answer:

**6.3 How detailed is ball-by-ball data? (runs, extras, wicket type, fielders, shot direction, bowling speed or type)** Answer:

**6.4 Offline scoring: how long must it work without network? How should sync and conflict handling behave?** Answer:

**6.5 Can two scorers score the same match? Can scores be edited, disputed or locked after the match?** Answer:

**6.6 Do you need scorecards, commentary, PDF or shareable images, and scoreboards for display screens?** Answer:

## 7. Stats and Premium Insights

**7.1 Which stats matter most? (batting, bowling, fielding, partnerships, wagon wheel, head-to-head, trends)** Answer:

**7.2 Premium player stats: what exactly is free vs paid? Who is the paying user?** Answer:

**7.3 Premium ground stats: what do you show, and to whom? (players, owners, organisers)** Answer:

**7.4 Leaderboards and rankings: by team, ground, city, tournament? Any fraud or inflation controls?** Answer:

**7.5 Who owns the data, and can users export or delete it?** Answer:

## 8. Video Clips and Live Streaming

**8.1 Clips: who uploads batting, bowling and fielding clips? Max length, size and quality? Moderation needed?** Answer:

**8.2 Should clips link to a specific ball or over in the scorecard?** Answer:

**8.3 Live telecast: using phone cameras, fixed cameras or third-party streaming? Which quality and latency are acceptable?** Answer:

**8.4 Is streaming free, paid per match or subscription? Who pays?** Answer:

**8.5 Is stream recording and replay needed? How long is it stored?** Answer:

## 9. Social, Tournaments and Community (later phases)

**9.1 What social features are planned? (follow, feed, comments, likes, sharing)** Answer:

**9.2 Tournament management: fixtures, points table, knockouts, registration fees, sponsor slots?** Answer:

**9.3 Corporate and team tournaments: what do organisers need from you? (full service, tools only)** Answer:

**9.4 Will you lease or partner with grounds directly? What data from the app supports that decision?** Answer:

## 10. Monetisation

**10.1 Rank your revenue sources: booking commission, premium subscriptions, tournament fees, equipment, ads, sponsorships, streaming.** Answer:

**10.2 Price points you have in mind and any benchmark you used?** Answer:

**10.3 When do you want to start charging? (from day one or after reaching a usage threshold)** Answer:

**10.4 Will the app run ads? If yes, where?** Answer:

## 11. Platform, UX and Design

**11.1 Android only, iOS too, or both? Which first? Is a web or admin panel needed?** Answer:

**11.2 Native, Flutter, React Native or no preference?** Answer:

**11.3 Languages and localisation (English plus which regional languages)?** Answer:

**11.4 Any apps whose look and flow you like or dislike? Please list 3 references.** Answer:

**11.5 Brand: name, logo, colours, tone? Any existing assets?** Answer:

**11.6 Accessibility needs and low-end device support (minimum Android version, RAM, app size limit)?** Answer:

**11.7 Notifications needed (booking confirmation, match start, score updates, reminders, offers)? Channels: push, SMS, WhatsApp, email?** Answer:

## 12. Technical and Integrations

**12.1 Login method (phone OTP, Google, Apple, email)?** Answer:

**12.2 Payment gateway preference (Razorpay, PhonePe, Paytm, Cashfree, Stripe)? UPI required? Payouts or split payments to ground owners?** Answer:

**12.3 Maps and location (Google Maps, search by distance, directions)?** Answer:

**12.4 Any third-party integrations (SMS gateway, WhatsApp Business API, video streaming provider, analytics, crash reporting)?** Answer:

**12.5 Hosting and cloud preference or constraints (OCI, AWS, GCP, Azure)? Monthly infra budget?** Answer:

**12.6 Existing data to import (teams, players, grounds, historical scores)?** Answer:

**12.7 Who will build it: you, a freelancer, an agency, AI-assisted development? What skills exist in your team today?** Answer:

## 13. Non-Functional Requirements

**13.1 Expected users and concurrent matches at launch and after 12 months?** Answer:

**13.2 Performance expectations (app start time, score update latency, stream delay)?** Answer:

**13.3 Availability expectation (uptime), backups and disaster recovery?** Answer:

**13.4 Security needs (payment data, personal data, admin access, audit logs)?** Answer:

## 14. Legal, Compliance and Policies

**14.1 Business entity registered? GST, payment-aggregator and other registrations needed?** Answer:

**14.2 Data protection: which personal data do you collect, and how will you handle consent, deletion and minors' data (DPDP Act in India)?** Answer:

**14.3 Terms of service, privacy policy, refund policy, ground owner agreement: who prepares them?** Answer:

**14.4 Player safety and liability (injury, ground damage, disputes between teams and owners)?** Answer:

**14.5 Music, branding or broadcast rights concerns when streaming matches?** Answer:

## 15. Operations and Support

**15.1 Who handles customer support, ground onboarding, disputes and refunds? Which hours?** Answer:

**15.2 Do you need an admin panel for approvals, reports, payouts and content moderation?** Answer:

**15.3 What reports do you need daily or weekly? (bookings, revenue, active users, ground utilisation)** Answer:

## 16. Launch, Marketing and Metrics

**16.1 How will you get your first 100 teams and 10 grounds? (clubs, WhatsApp groups, college leagues, ground owners, corporate leagues)** Answer:

**16.2 Referral, discounts or launch offers planned?** Answer:

**16.3 Key metrics to track (installs, weekly active teams, bookings per ground, matches scored, repeat booking rate, paid conversion)?** Answer:

**16.4 Pilot plan: which city, ground or tournament will be the first test?** Answer:

## 17. Budget, Timeline and Risks

**17.1 Budget for development, infra and marketing for the first 6 and 12 months?** Answer:

**17.2 Target dates for prototype, pilot and public launch?** Answer:

**17.3 Biggest risks you see (ground supply, user adoption, payment disputes, streaming cost, competition)? How would you reduce each?** Answer:

**17.4 What would make you stop or pivot?** Answer:

## 18. Open Items

Anything else the app must or must not do? Answer:
