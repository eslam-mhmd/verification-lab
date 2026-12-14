-- معمل التحقق الشرعي — الجلسة 1: الأساس
-- الصق الملف كله في Supabase SQL Editor وشغّله مرة واحدة.
-- بيانات تجريبية فقط: دومينات .example.test وأسماء وهمية،
-- مفيش إيميلات أو مستندات أو أجهزة حقيقية.
-- آمن للتشغيل أكتر من مرة: الجداول بتتنشأ لو مش موجودة،
-- والبيانات التجريبية مش بتتكرر (on conflict do nothing).

create extension if not exists pgcrypto;

-- 1) الدومينات المعتمدة: مين المنظمات اللي النظام يعرفها؟
create table if not exists public.approved_domains (
  id uuid primary key default gen_random_uuid(),
  domain text not null unique,
  organization_name text not null,
  organization_country text not null,          -- كود بلد من حرفين: EG / US
  domain_type text not null check (domain_type in ('university','company','temporary','unknown')),
  is_approved boolean not null default false,
  created_at timestamptz not null default now()
);

-- 2) محاولات التحقق: كل محاولة سطر، وفيها النتيجة المتوقعة
--    عشان نقارنها بنتيجة محرك الفحص في الجلسة 2 و4.
create table if not exists public.verification_attempts (
  id uuid primary key default gen_random_uuid(),
  scenario_name text not null unique,
  email_domain text not null,
  organization_name text,
  document_status text not null default 'not_checked'
    check (document_status in ('valid','expired','missing','not_checked')),
  residence_country text,
  payment_country text,
  organization_country text,
  ip_country_signal text,                      -- إشارة مساعدة، مش إثبات إقامة
  device_id_hash text,                         -- هاش تجريبي، مش معرّف جهاز حقيقي
  offer_code text,
  final_decision text check (final_decision in ('approved','rejected','manual_review')),
  stopped_at_check text,
  expected_decision text not null
    check (expected_decision in ('approved','rejected','manual_review')),
  expected_stopped_at text,
  created_at timestamptz not null default now()
);

-- 3) سجل الفحوصات: كل فحص على كل محاولة سطر، بالترتيب والسبب.
--    ده قلب المعمل: القرار من غير سبب مكتوب = صندوق أسود.
create table if not exists public.verification_checks (
  id uuid primary key default gen_random_uuid(),
  attempt_id uuid not null references public.verification_attempts(id) on delete cascade,
  check_order int not null,
  check_name text not null,
  input_summary text,
  rule_applied text,
  result text not null check (result in ('pass','fail','review')),
  reason text,
  created_at timestamptz not null default now(),
  unique (attempt_id, check_order)
);

-- 4) تفعيلات الأجهزة: نفس الجهاز فعّل نفس العرض قبل كده؟
create table if not exists public.device_redemptions (
  id uuid primary key default gen_random_uuid(),
  device_id_hash text not null,
  offer_code text not null,
  attempt_id uuid references public.verification_attempts(id) on delete set null,
  redeemed_at timestamptz not null default now(),
  status text not null default 'active' check (status in ('active','revoked','expired')),
  unique (device_id_hash, offer_code)
);

-- RLS مفعّلة من غير أي policy: الجداول مقفولة على أي وصول
-- من المتصفح، والشغل كله من SQL Editor أو service role.
-- لو احتجنا داشبورد في الجلسة 3 هنفتح قراءة محدودة وقتها بس.
alter table public.approved_domains enable row level security;
alter table public.verification_attempts enable row level security;
alter table public.verification_checks enable row level security;
alter table public.device_redemptions enable row level security;

-- دومينات تجريبية
insert into public.approved_domains (domain, organization_name, organization_country, domain_type, is_approved) values
  ('students.us-university.example.test', 'US University (تجريبي)', 'US', 'university', true),
  ('students.eg-university.example.test', 'EG University (تجريبي)', 'EG', 'university', true),
  ('temp-mail.example.test',             'Temporary Mail (تجريبي)', 'US', 'temporary', false)
on conflict (domain) do nothing;

-- السيناريوهات الستة من الخطة، بالنتيجة المتوقعة لكل واحد
insert into public.verification_attempts
  (scenario_name, email_domain, organization_name, document_status,
   residence_country, payment_country, organization_country, ip_country_signal,
   device_id_hash, offer_code, expected_decision, expected_stopped_at) values
  -- 1: إيميل مؤقت + إشارة موقع أمريكية: يقف عند الدومين،
  --    إشارة الـ IP مش بتعوّض دومين مش معتمد.
  ('01-temp-email', 'temp-mail.example.test', 'US University (تجريبي)', 'missing',
   'EG', 'EG', 'US', 'US', 'device-hash-01', 'student-offer-us', 'rejected', 'domain'),
  -- 2: دومين معتمد بس مفيش مستند: الإيميل وحده مش إثبات حالة حالية.
  ('02-no-document', 'students.us-university.example.test', 'US University (تجريبي)', 'missing',
   'US', 'US', 'US', 'US', 'device-hash-02', 'student-offer-us', 'rejected', 'document'),
  -- 3: جامعة أمريكية + إقامة ودفع في مصر: عرض أمريكا مش بيطلع،
  --    والبديل هو عرض بلد الإقامة.
  ('03-country-mismatch', 'students.us-university.example.test', 'US University (تجريبي)', 'valid',
   'EG', 'EG', 'US', 'EG', 'device-hash-03', 'student-offer-us', 'rejected', 'country_match'),
  -- 4: كل الإشارات متطابقة: approved.
  ('04-all-match', 'students.eg-university.example.test', 'EG University (تجريبي)', 'valid',
   'EG', 'EG', 'EG', 'EG', 'device-hash-04', 'student-offer-eg', 'approved', null),
  -- 5: نفس الجهاز فعّل نفس العرض قبل كده (شوف device_redemptions تحت).
  ('05-device-reused', 'students.eg-university.example.test', 'EG University (تجريبي)', 'valid',
   'EG', 'EG', 'EG', 'EG', 'device-hash-04', 'student-offer-eg', 'rejected', 'device'),
  -- 6: كل إشارة لوحدها سليمة، بس النمط (محاولات كتير من نفس الجهاز)
  --    بيحوّلها لمراجعة يدوية بدل قبول تلقائي.
  ('06-velocity-review', 'students.eg-university.example.test', 'EG University (تجريبي)', 'valid',
   'EG', 'EG', 'EG', 'EG', 'device-hash-06', 'student-offer-eg', 'manual_review', 'device')
on conflict (scenario_name) do nothing;

-- التفعيل السابق اللي هيوقف سيناريو 5
insert into public.device_redemptions (device_id_hash, offer_code, status) values
  ('device-hash-04', 'student-offer-eg', 'active')
on conflict (device_id_hash, offer_code) do nothing;

-- تحقق سريع بعد التشغيل: المفروض 3 دومينات و6 سيناريوهات وتفعيل واحد
select
  (select count(*) from public.approved_domains)    as domains,
  (select count(*) from public.verification_attempts) as scenarios,
  (select count(*) from public.device_redemptions)  as redemptions;
