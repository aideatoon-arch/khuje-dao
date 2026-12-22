# খুঁজে দাও — ফ্রি (ক্রেডিট কার্ড ছাড়া) ও কমার্শিয়াল-ফ্রেন্ডলি লাইভ গাইড

এই প্যাকেজে **Cloudflare Pages** (হোস্টিং) + **Supabase Free** (ডেটাবেজ, লগইন ও ছবি স্টোরেজ) ব্যবহারের জন্য সবকিছু রেডি করা আছে। **কোনোটিতেই ক্রেডিট কার্ড লাগে না** এবং **কমার্শিয়াল ব্যবহারেও সমস্যা নেই**।

---

## ধাপ ১: Supabase সেটআপ (সবার ফোনে একই বিজ্ঞপ্তি দেখানোর জন্য)

1. [supabase.com](https://supabase.com)-এ গিয়ে ফ্রি অ্যাকাউন্ট খুলুন (**ক্রেডিট কার্ড লাগবে না**)।
2. **New project** তৈরি করুন (Region হিসেবে **Singapore** বেছে নিলে বাংলাদেশের জন্য দ্রুত লোড হবে)।
3. বাম পাশের মেনু থেকে **SQL Editor → New query** খুলুন।
4. [supabase_setup.sql](./supabase_setup.sql) ফাইলের পুরো কোড কপি-পেস্ট করে **Run** বাটনে ক্লিক করুন।
   - এতে `reports` টেবিল, নিরাপত্তা নিয়ম (RLS), এবং ছবির জন্য `report-photos` বাকেট (সর্বোচ্চ ২ MB) অটো তৈরি হবে।
5. *(ঐচ্ছিক কিন্তু সহজ)* ইমেইল কনফার্মেশন ছাড়াই সাথে সাথে লগইন করতে চাইলে:
   **Authentication → Sign In / Providers → Email → `Confirm email` বন্ধ (OFF) করে Save দিন।**
6. **Project Settings → API** (বা **API Keys**) থেকে এই ২টি মান কপি করুন:
   - **Project URL** (যেমন: `https://xxxxxxxx.supabase.co`)
   - **anon / public key**
7. `index.html` ফাইলটি ওপেন করে `SUPABASE_CONFIG` অংশে বসিয়ে Save করুন:
   ```js
   const SUPABASE_CONFIG = {
     url: "https://xxxxxxxx.supabase.co",
     anonKey: "আপনার-anon-public-key"
   };
   ```

> **টিপ:** `anon / public` key ফ্রন্টএন্ডে রাখার জন্যই তৈরি। আপনার `supabase_setup.sql`-এ Row Level Security (RLS) চালু আছে বলে কেউ অন্যের পোস্ট এডিট বা ডিলিট করতে পারবে না। কখনো `service_role` key ফ্রন্টএন্ডে দেবেন না!

---

## ধাপ ২: Cloudflare Pages-এ ফ্রি হোস্টিং (কমার্শিয়াল অনুমোদিত)

1. [dash.cloudflare.com](https://dash.cloudflare.com)-এ ফ্রি অ্যাকাউন্ট খুলুন (**কার্ড লাগবে না**)।
2. বাম পাশ থেকে **Workers & Pages → Create → Pages → Upload assets** (অথবা GitHub রিপোজিটরি কানেক্ট করুন)।
3. আপনার প্রজেক্টের নাম দিন (যেমন: `khuje-dao`)।
4. `index.html` থাকা ফোল্ডারটি আপলোড করে **Deploy site** ক্লিক করুন।
5. কয়েক সেকেন্ডেই আপনি ফ্রি `https://khuje-dao.pages.dev` লিংক পেয়ে যাবেন—এখন যেকোনো ফোনে ওপেন করে নতুন বিজ্ঞপ্তি দিলে **সবার ফোনের ফিডে সাথে সাথে দেখা যাবে**!

---

## ছোট্ট নোট (৭ দিনের Pause নিয়ম)
- Supabase Free প্ল্যানে টানা **৭ দিন** কোনো ভিজিটর/ব্যবহার না থাকলে প্রজেক্ট pause হয়ে যায়। ড্যাশবোর্ডে গিয়ে ১ ক্লিকে **Restore** করলেই আবার চালু হয়। নিয়মিত ভিজিটর থাকলে কখনো pause হবে না।
