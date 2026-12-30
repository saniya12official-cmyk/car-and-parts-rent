# GearUp / RentGrid — সম্পূর্ণ প্রজেক্ট (Client + Server)

> এই ফোল্ডারে দুটি পাবলিক GitHub রিপোজিটরি থেকে কোড ডাউনলোড করে এক জায়গায় সাজানো হয়েছে:
> - `client/` ← https://github.com/oasif-ahmed/gearUp-client (Next.js ফ্রন্টএন্ড)
> - `server/` ← https://github.com/oasif-ahmed/gear-Up (Express + Prisma ব্যাকএন্ড)

---

## ১. সহজ বাংলায়: এই প্রজেক্টটা কী?

একটা **ভাড়ার প্ল্যাটফর্ম** (Rental Platform)। যেমন — ক্যামেরা, টেন্ট, ডম্বেল, সাইকেল, গাড়ি বা টুলস ভাড়া দেওয়া।

কিন্তু এর বেশি কিছু আছে: এটা **"White-label" (B2B) প্ল্যাটফর্ম**। মানে — একই সফটওয়্যার ব্যবহার করে অনেক ভাড়ার ব্যবসায়ী নিজের নামে আলাদা স্টোর চালাতে পারবে। যেমন একজন দেবে "CurHub" (গাড়ি ভাড়া), আরেকজন দেবে "GearUp" (ক্যামেরা ভাড়া)। নাম, রঙ, শব্দ ("Rent Now" / "Book Now"), হোমপেজের লেখা — সব অ্যাডমিন ড্যাশবোর্ড থেকে বদলানো যায়, কোড বদলাতে হয় না।

সরল কথায়: **Airbnb-র মতো, কিন্তু জিনিসপত্র ভাড়ার জন্য, আর ব্যবসায়ীদের নিজের ব্র্যান্ড দেওয়ার সুবিধাসহ।**

---

## ২. কীভাবে কাজ করে? (পুরো প্রক্রিয়া এক লাইনে)

```
ব্যবহারকারী জিনিস খোঁজে → তারিখ বেছে অর্ডার দেয় → স্টক কমে যায়
→ প্রোভাইডার অর্ডার কনফার্ম করে → কাস্টমার Stripe-এ টাকা দেয়
→ প্রোভাইডার জিনিস হস্তান্তর করে → ফেরত আসে → কাস্টমার রিভিউ লেখে
```

### ধাপে ধাপে:

| ধাপ | কী হয় | কে করে |
|---|---|---|
| ১ | হোমপেজ / ক্যাটাগরি থেকে জিনিস দেখা, সার্চ ও ফিল্টার | সবাই |
| ২ | রেজিস্ট্রেশন (Customer / Provider বেছে নিয়ে) + লগইন | ইউজার |
| ৩ | জিনিসের বিস্তারিত দেখে শুরু–শেষ তারিখ বেছে অর্ডার (`POST /api/rentals`) | Customer |
| ৪ | সার্ভার দাম হিসাব করে (`দিন × দৈনিক ভাড়া × পরিমাণ`), স্টক কমিয়ে দেয়, অর্ডার স্ট্যাটাস `PLACED` | Backend |
| ৫ | নিজের অর্ডার দেখা, বাতিল করা (শুধু `PLACED`/`CONFIRMED` হলে) | Customer |
| ৬ | নতুন জিনিস যোগ/বদল/মুছা, ছবি আপলোড (ImageBB), স্টক বাড়ানো | Provider |
| ৭ | আসা অর্ডার `CONFIRMED` → `PICKED_UP` → `RETURNED` করা | Provider |
| ৮ | `CONFIRMED` হলে Stripe Checkout লিংক তৈরি; পেমেন্ট সফল হলে webhook দিয়ে `PAID` | Backend + Stripe |
| ৯ | ফেরত দেওয়ার পর রিভিউ (১–৫ স্টার) লেখা/বদল/মুছা | Customer |
| ১০ | ইউজার ব্লক/অ্যাক্টিভ, সব জিনিস ও অর্ডার দেখা, ক্যাটাগরি বানানো, ব্র্যান্ড সেটিংস | Admin |

### অর্ডারের স্ট্যাটাস প্রবাহ

```
PLACED → CONFIRMED → PAID → PICKED_UP → RETURNED
   └─────── CANCELLED (পিকআপের আগে) ───────┘
```
`CANCELLED` বা `RETURNED` হলে স্টক আবার ফিরে আসে (`restoreOrderStock.ts`)।

### ৩ ধরনের ইউজার (Role)

- **Customer (ক্রেতা):** ব্রাউজ, অর্ডার, পেমেন্ট, অর্ডার ট্র্যাক, বাতিল, রিভিউ।
- **Provider (বিক্রেতা/দোকানদার):** নিজের ইনভেন্টরি ও অর্ডার ম্যানেজমেন্ট।
- **Admin (প্ল্যাটফর্ম মালিক):** ইউজার, ক্যাটাগরি, সব ডাটা ও হোয়াইট-লেবেল সেটিংস নিয়ন্ত্রণ।

---

## ৩. ফোল্ডার স্ট্রাকচার

```
sania/
├── client/                     # Next.js 16 + React 19 + TypeScript + Tailwind v4
│   ├── app/                    # পেজ ও রাউট (App Router)
│   │   ├── (public)/           # হোম, gear-items, login, register
│   │   ├── dashboard/admin/    # অ্যাডমিন ড্যাশবোর্ড + সেটিংস
│   │   ├── dashboard/provider/ # প্রোভাইডার ড্যাশবোর্ড
│   │   ├── customer-cart/      # কাস্টমার অর্ডার/কার্ট
│   │   ├── payment/            # success / cancel পেজ
│   │   └── api/platform-settings/
│   ├── components/             # UI কম্পোনেন্ট, অ্যানিমেশন, Gear কার্ড
│   ├── services/               # Server Actions → Backend API কল
│   ├── lib/rental.config.ts    # ৩টি প্রিসেট: gear / car / equipment
│   ├── config/platform-settings.json
│   ├── proxy.ts                # JWT + Role ভিত্তিক রুট প্রটেকশন (Next.js 16)
│   └── .env.example            # ✏️ সম্পূর্ণ করা হয়েছে
│
└── server/                     # Express 5 + TypeScript + Prisma 7 + PostgreSQL
    ├── src/app.ts              # সব রাউট মাউন্ট, CORS, Stripe raw body
    ├── src/middleware/auth.ts  # JWT + Role চেক
    ├── src/modules/            # auth, user, categories, public, rentalOrder,
    │                           # payments, reviews, provider, admin
    ├── prisma/schema/          # User, Profile, Category, GearItem,
    │                           # RentalOrder, Payment, Review, ProviderSettings
    ├── prisma/migrations/      # ১৬টি ডাটাবেস মাইগ্রেশন
    ├── postman/                # API টেস্ট কollection
    └── .env.example            # ✏️ DEPLOYED_URL যোগ করা হয়েছে
```

### প্রধান API এন্ডপয়েন্ট

| ধরন | এন্ডপয়েন্ট |
|---|---|
| Auth | `POST /api/auth/login`, `POST /api/user/register`, `GET/PATCH /api/user/me` |
| Public | `GET /api/gear`, `GET /api/gear/:id`, `GET /api/categories` |
| Customer | `POST/GET /api/rentals`, `PATCH /api/rentals/:id/cancel`, `POST /api/payments/create`, `POST/GET/PATCH/DELETE /api/reviews` |
| Provider | `POST/PUT/DELETE /api/provider/gear`, `PATCH /api/provider/gear/:id/stock`, `GET /api/provider/orders`, `PATCH /api/provider/orders/:id` |
| Admin | `GET/PATCH /api/admin/users/:id`, `GET /api/admin/gear`, `GET /api/admin/rentals`, `POST/GET /api/admin/categories`, `POST /api/admin/provider-settings` |

**রেসপন্স ফরম্যাট:** `{ "success": true, "statusCode": 200, "message": "...", "data": { } }`

---

## ৪. নিজের কম্পিউটারে কীভাবে চালাবেন

### প্রয়োজনীয় জিনিস
- Node.js 20+ (`node -v`)
- PostgreSQL (লোকাল বা Neon/Supabase)
- একটি ImageBB API key (ফ্রি): https://api.imgbb.com/
- Stripe Test key (পেমেন্ট টেস্ট করতে): https://dashboard.stripe.com/test/apikeys

### Step 1 — Backend (`server/`)
```bash
cd server
npm install
cp .env.example .env
# .env ফাইলে DATABASE_URL, JWT_ACCESS_SECRET, JWT_REFRESH_SECRET, DEPLOYED_URL বসান
npx prisma migrate deploy      # বা নতুন DB হলে: npx prisma migrate dev
npm run dev                    # http://localhost:3000
```

### Step 2 — Frontend (`client/`)
```bash
cd client
npm install
cp .env.example .env.local
# BACKEND_API_URL=http://localhost:3000
# JWT_ACCESS_SECRET= সার্ভারের সাথে একই রাখতে হবে
npm run dev -- -p 3001         # http://localhost:3001
```
> ⚠️ দুটোই ডিফল্টে পোর্ট 3000 ব্যবহার করে। তাই ফ্রন্টএন্ডকে **3001**-এ চালাতে হবে (নাহলে পোর্ট কনফ্লিক্ট হবে)।

### Step 3 — প্রথম Admin বানান
রেজিস্ট্রেশনের সময় `role: ADMIN` দিয়ে একটা অ্যাকাউন্ট বানান, তারপর লগইন করুন। (নিচে নিরাপত্তা সতর্কতা দেখুন)

### Step 4 — Stripe Webhook (পেমেন্ট টেস্ট করতে)
```bash
cd server
npm run stripe:listen
# স্ট্রাইট ড্যাশবোর্ড থেকে whsec_... কী .env-এ বসান
```

---

## ৫. ডাউনলোডের সময় য्या ছোট fix করা হয়েছে

মূল রিপোজিটরি দুটোর কোড যেমন ছিল প্রায় তেমনিই রাখা হয়েছে, শুধু চালানোর জন্য প্রয়োজনীয় কয়েকটি জায়গা ঠিক করা হয়েছে:

1. `client/.env.example` — মূল ফাইলে `BACKEND_API_URL`, `IMAGE_BB_API_KEY`, `JWT_ACCESS_SECRET` ছিল না, অথচ কোডে এগুলো ব্যবহার হয়। সম্পূর্ণ লিস্ট যোগ করা হয়েছে।
2. `server/.env.example` — `DEPLOYED_URL` যোগ করা হয়েছে (Stripe-এর success/cancel URL-এর জন্য দরকার, না থাকলে `undefined/payment/success` হতো)।
3. `client/services/rental-order.service.ts` ও `review.service.ts` — এখানে ব্যাকএন্ডের URL হার্ডকোডেড ছিল (`https://gear-up-ivory-nine.vercel.app`)। সেটা বদলে `process.env.BACKEND_API_URL` করা হয়েছে, যাতে আপনার নিজের সার্ভারের সাথে কাজ করে।
4. `.DS_Store`, `tsconfig.tsbuildinfo` — অপ্রয়োজনীয় ফাইল বাদ দেওয়া হয়েছে।

---

## ৬. ফাইনাল প্রজেক্ট সাবমিশনের জন্য ভালো আইডিয়া কি? (সৎ মতামত)

**ছোট উত্তর: ধারণাটা খুব ভালো, কিন্তু এই কোড হুবহু নিজের বলে জমা দেওয়া ঝুঁকিপূর্ণ।**

### ✅ কেন ধারণাটা ভালো
- বাস্তব সমস্যা সমাধান করে (ভাড়া ব্যবসার জন্য স্টোর + অর্ডার + পেমেন্ট)।
- পুরো **Full-Stack** প্রজেক্ট: Frontend + Backend + Database + Payment + Auth + Role-based access।
- আধুনিক টেকস্ট্যাক (Next.js 16, React 19, TypeScript, Prisma 7, PostgreSQL, Stripe)।
- White-label / multi-tenant ধারণা জজ/টিচারদের কাছে আকর্ষণীয় — শুধু "একটা CRUD অ্যাপ" নয়।
- ডেমো দেখানো সহজ: ৩টি রোল দিয়ে ৩টি ড্যাশবোর্ড দেখাতে পারবেন।

### ⚠️ কী কী সমস্যা আছে (জমা দেওয়ার আগে ঠিক করবেন)
1. **অন্যের কোড:** এ দুটো অন্য একজনের পাবলিক রিপোজিটরি (78 + 30 কমিট)। হুবহু কপি করে নিজের নামে দিলে প্ল্যাজারিসম/অ্যাকাডেমিক ইস্যু হতে পারে। **সোর্স ক্রেডিট দিন**, অথবা এর ওপর নিজের নতুন ফিচার যোগ করে নিজের সংস্করণ বানান। সবচেয়ে নিরাপদ: নিজে ফর্ক করে উল্লেখযোগ্য পরিবর্তন করুন + রিপোতে ক্রেডিট রাখুন।
2. **নিরাপত্তা ত্রুটি:** `POST /api/user/register`-এ যে কেউ `role: "ADMIN"` দিয়ে রেজিস্টার করতে পারে! জমা দেওয়ার আগে এটা বন্ধ করুন (শুধু CUSTOMER/PROVIDER অনুমোদন, Admin বানানোর আলাদা নিয়ম)।
3. **ডাটাবেস সিড নেই:** ফ্রেশ ডাটাবেসে কোনো জিনিস/ক্যাটাগরি/অ্যাডমিন থাকবে না → হোমপেজ খালি দেখাবে। একটা `prisma/seed.ts` লিখে ১০–১৫টা ডেমো জিনিস, ক্যাটাগরি ও ১টা অ্যাডমিন যোগ করুন। এটা নিজের কন্ট্রিবিউশন হিসেবেও দেখানো যাবে।
4. **ডকুমেন্টেশনে ভুল:** মূল client README-এ ক্লোন কমান্ড ভুল (`Apollo-Level2-Web-Dev/B7A5.git`) এবং `NEXT_PUBLIC_API_URL` লেখা, কিন্তু কোডে `BACKEND_API_URL` ব্যবহৃত। server README-এ `/api/auth/register` লেখা, আসল রুট `/api/user/register`। আমাদের এই README সঠিক তথ্য দেয়।
5. **Refresh token বাস্তবায়িত নেই:** `client/services/refreshToken.ts`-এ শুধু `TODO` আছে।
6. **স্টক মডেল:** অর্ডার দেওয়ার সময়ই স্টক কমে যায় (তারিখ-ভিত্তিক অ্যাভেইলেবিলিটি নয়)। দুই কাস্টমার একই তারিখে বুক করতে পারবে। বড় প্রজেক্টে এটা উন্নতি করা যায়।
7. **Stripe ছাড়া পেমেন্ট ফ্লো চলবে না:** Test key ও webhook সেট না করলে `CONFIRMED → PAID` ধাপ আটকে যাবে। সাবমিশনে স্ক্রিনশট/ভিডিওর জন্য test mode ঠিক রাখুন।
8. **পুরোনো/অব্যবহৃত ফাইল:** `apply_dark_mode_fixes.py`, `fix_colors.py`, `ProviderDashboard-updated.tsx`, `ProviderDashboard-aligned.tsx` ইত্যাদি পরিষ্কার করলে প্রজেক্ট আরও পrofessional লাগবে।

### 🎯 সুপারিশ
**"GearUp / RentGrid" ধারণাটা সাবমিট করার জন্য ভালোই — তবে নিজের নতুন অবদান যোগ করে।** যেমন:
- নিজের নামে একটা নতুন প্রিসেট/ব্র্যান্ড (যেমন "BanglaGear" বা আপনার কলেজের ইভেন্ট রেন্টাল) যোগ করুন
- `prisma/seed.ts` + ডেমো ডাটা লিখুন
- Admin রেজিস্ট্রেশনের সিকিউরিটি বাগ ফিক্স করুন
- একটা নতুন ফিচার যোগ করুন (যেমন: ড্যাশবোর্ডে মাসিক আয়ের চার্ট, বা PDF ইনভয়েস, বা নোটিফিকেশন)
- রিপোর README-তে মূল সোর্সের ক্রেডিট দিয়ে লিখুন: *"Based on GearUp by oasif-ahmed, extended with ..."*

এতে আপনার প্রজেক্টও চলবে, নিজের কাজও প্রমাণিত হবে, জজও খুশি হবেন।

---

## ৭. GitHub-এ আপলোড করার উপায়

`push-to-github.sh` স্ক্রিপ্টটা ব্যবহার করুন, অথবা নিজে চালান:

```bash
cd "/Users/sania_sana/Documents/Default Project/sania"
git init
git add .
git commit -m "GearUp/RentGrid full-stack rental platform (client + server)"
git branch -M main
git remote add origin https://github.com/<YOUR_USERNAME>/<YOUR_REPO>.git
git push -u origin main
```

> GitHub-এ আগে একটা **নতুন Empty Repository** বানিয়ে নিন (README/`.gitignore` ছাড়া)। Private/Public যেকোনো একটা হতে পারে। Push করার সময় GitHub পাসওয়ার্ডের বদলে **Personal Access Token (PAT)** দিতে হবে।
