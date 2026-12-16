alter table public.quiz_attempts
  drop constraint if exists quiz_attempts_score_check,
  drop constraint if exists quiz_attempts_answers_check;

alter table public.quiz_attempts
  add column if not exists question_count smallint not null default 5
    check (question_count between 1 and 5),
  add column if not exists quiz_mode text not null default 'random'
    check (quiz_mode in ('random', 'wrong')),
  add column if not exists solved_ids integer[] not null default '{}',
  add column if not exists wrong_ids integer[] not null default '{}';

alter table public.quiz_attempts
  add constraint quiz_attempts_score_check check (score between 0 and 100),
  add constraint quiz_attempts_answers_check check (
    jsonb_typeof(answers) = 'array'
    and jsonb_array_length(answers) between 1 and 5
    and jsonb_array_length(answers) = question_count
  );

drop policy if exists "Students can submit quiz attempts" on public.quiz_attempts;
create policy "Students can submit quiz attempts"
  on public.quiz_attempts for insert to anon
  with check (
    char_length(trim(student_name)) between 1 and 30
    and class_no between 1 and 99
    and student_no between 1 and 99
    and score between 0 and 100
    and max_score = 100
    and question_count between 1 and 5
    and quiz_mode in ('random', 'wrong')
    and jsonb_typeof(answers) = 'array'
    and jsonb_array_length(answers) = question_count
  );
