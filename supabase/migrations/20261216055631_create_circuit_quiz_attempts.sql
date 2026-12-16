create table if not exists public.quiz_attempts (
  id uuid primary key default gen_random_uuid(),
  student_name text not null check (char_length(trim(student_name)) between 1 and 30),
  class_no smallint not null check (class_no between 1 and 99),
  student_no smallint not null check (student_no between 1 and 99),
  score smallint not null check (score between 0 and 100 and score % 20 = 0),
  max_score smallint not null default 100 check (max_score = 100),
  answers jsonb not null check (jsonb_typeof(answers) = 'array' and jsonb_array_length(answers) = 5),
  created_at timestamptz not null default now()
);

create index if not exists quiz_attempts_student_idx
  on public.quiz_attempts (class_no, student_no, student_name, created_at desc);

alter table public.quiz_attempts enable row level security;
grant insert on public.quiz_attempts to anon;
grant select on public.quiz_attempts to authenticated;

create policy "Students can submit quiz attempts"
  on public.quiz_attempts for insert to anon
  with check (
    char_length(trim(student_name)) between 1 and 30
    and class_no between 1 and 99
    and student_no between 1 and 99
    and score between 0 and 100 and score % 20 = 0
    and max_score = 100
    and jsonb_typeof(answers) = 'array'
    and jsonb_array_length(answers) = 5
  );

create policy "Teachers can view quiz attempts"
  on public.quiz_attempts for select to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'teacher');
