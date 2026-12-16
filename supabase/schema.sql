-- ExamCheck: cơ sở dữ liệu cho mục "Lớp học trực tuyến".
-- Cách dùng: mở Supabase > SQL Editor, dán toàn bộ tệp này rồi bấm Run. Chỉ chạy một lần.
--
-- Nguyên tắc:
--  * Học sinh không đọc được bảng câu hỏi. Đề chỉ ra qua start_exam, không kèm đáp án.
--  * Điểm do máy chủ chấm. Không ai ghi thẳng được vào bảng attempts.
--  * Giáo viên chỉ thấy lớp của mình, học sinh chỉ thấy lớp đã vào và bài của mình.

begin;

create schema if not exists private;

-- ---------- Bảng ----------

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  role text not null check (role in ('teacher', 'student')),
  full_name text not null check (char_length(full_name) between 1 and 80),
  created_at timestamptz not null default now()
);

-- Mã vào lớp: 8 ký tự, bỏ 0 O 1 I L để học sinh không gõ nhầm
create function private.new_join_code() returns text
language sql volatile set search_path = '' as $$
  select string_agg(
    substr('23456789ABCDEFGHJKMNPQRSTUVWXYZ',
      1 + (get_byte(uuid_send(gen_random_uuid()), 0) % 31), 1), '')
  from generate_series(1, 8);
$$;

create table public.classes (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  name text not null check (char_length(btrim(name)) between 1 and 80),
  join_code text not null unique default private.new_join_code(),
  created_at timestamptz not null default now()
);
create index on public.classes (teacher_id);

create table public.class_members (
  class_id uuid not null references public.classes (id) on delete cascade,
  student_id uuid not null references public.profiles (id) on delete cascade,
  student_code text not null default '' check (char_length(student_code) <= 30),
  joined_at timestamptz not null default now(),
  primary key (class_id, student_id)
);
create index on public.class_members (student_id);

create table public.exams (
  id uuid primary key default gen_random_uuid(),
  class_id uuid not null references public.classes (id) on delete cascade,
  title text not null check (char_length(btrim(title)) between 1 and 200),
  duration_minutes int not null check (duration_minutes between 1 and 300),
  question_count int not null check (question_count between 1 and 200),
  is_open boolean not null default true,
  answers_visible boolean not null default false,
  created_at timestamptz not null default now()
);
create index on public.exams (class_id);

create table public.questions (
  exam_id uuid not null references public.exams (id) on delete cascade,
  number int not null,
  content text not null,
  options jsonb not null,
  correct_index int not null,
  explanation text not null default '',
  primary key (exam_id, number)
);

create table public.attempts (
  id uuid primary key default gen_random_uuid(),
  exam_id uuid not null references public.exams (id) on delete cascade,
  student_id uuid not null references public.profiles (id) on delete cascade,
  started_at timestamptz not null default now(),
  deadline timestamptz not null,
  submitted_at timestamptz,
  answers jsonb not null default '{}'::jsonb,
  correct_count int,
  score numeric(4, 2),
  tab_switches int not null default 0,
  unique (exam_id, student_id)
);
create index on public.attempts (student_id);

-- ---------- Hàm kiểm tra quyền ----------

create function private.is_teacher_of(p_class uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.classes where id = p_class and teacher_id = auth.uid());
$$;

create function private.is_member_of(p_class uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.class_members where class_id = p_class and student_id = auth.uid());
$$;

create function private.is_teacher_of_exam(p_exam uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.exams e join public.classes c on c.id = e.class_id
    where e.id = p_exam and c.teacher_id = auth.uid());
$$;

create function private.teaches(p_student uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.class_members m join public.classes c on c.id = m.class_id
    where m.student_id = p_student and c.teacher_id = auth.uid());
$$;

create function private.my_role() returns text
language sql stable security definer set search_path = '' as $$
  select role from public.profiles where id = auth.uid();
$$;

-- ---------- Hồ sơ tự tạo khi đăng ký ----------

create function private.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, role, full_name)
  values (
    new.id,
    case when new.raw_user_meta_data ->> 'role' = 'teacher' then 'teacher' else 'student' end,
    coalesce(nullif(left(btrim(new.raw_user_meta_data ->> 'full_name'), 80), ''), 'Chưa đặt tên')
  );
  return new;
end;
$$;

create trigger on_auth_user_created after insert on auth.users
  for each row execute function private.handle_new_user();

-- ---------- Quyền truy cập ----------

alter table public.profiles enable row level security;
alter table public.classes enable row level security;
alter table public.class_members enable row level security;
alter table public.exams enable row level security;
alter table public.questions enable row level security;
alter table public.attempts enable row level security;

-- Supabase mặc định cấp rộng: thu lại hết rồi chỉ cấp thứ cần dùng
revoke all on public.profiles, public.classes, public.class_members,
  public.exams, public.questions, public.attempts from anon, authenticated;

grant select on public.profiles, public.classes, public.class_members,
  public.exams, public.questions, public.attempts to authenticated;
grant insert (name), update (name), delete on public.classes to authenticated;
grant delete on public.class_members, public.exams, public.attempts to authenticated;
grant update (is_open, answers_visible) on public.exams to authenticated;
grant update (full_name) on public.profiles to authenticated;

create policy "xem hồ sơ mình và học sinh mình dạy" on public.profiles
  for select to authenticated using (id = auth.uid() or private.teaches(id));
create policy "sửa tên mình" on public.profiles
  for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

create policy "xem lớp" on public.classes
  for select to authenticated using (teacher_id = auth.uid() or private.is_member_of(id));
create policy "giáo viên tạo lớp" on public.classes
  for insert to authenticated with check (teacher_id = auth.uid() and private.my_role() = 'teacher');
create policy "giáo viên sửa lớp" on public.classes
  for update to authenticated using (teacher_id = auth.uid()) with check (teacher_id = auth.uid());
create policy "giáo viên xoá lớp" on public.classes
  for delete to authenticated using (teacher_id = auth.uid());

create policy "xem thành viên" on public.class_members
  for select to authenticated using (student_id = auth.uid() or private.is_teacher_of(class_id));
create policy "giáo viên xoá học sinh khỏi lớp" on public.class_members
  for delete to authenticated using (private.is_teacher_of(class_id));

create policy "xem đề" on public.exams
  for select to authenticated using (private.is_teacher_of(class_id) or private.is_member_of(class_id));
create policy "giáo viên sửa đề" on public.exams
  for update to authenticated using (private.is_teacher_of(class_id)) with check (private.is_teacher_of(class_id));
create policy "giáo viên xoá đề" on public.exams
  for delete to authenticated using (private.is_teacher_of(class_id));

create policy "chỉ giáo viên xem câu hỏi" on public.questions
  for select to authenticated using (private.is_teacher_of_exam(exam_id));

create policy "xem bài làm" on public.attempts
  for select to authenticated using (student_id = auth.uid() or private.is_teacher_of_exam(exam_id));
create policy "giáo viên cho làm lại" on public.attempts
  for delete to authenticated using (private.is_teacher_of_exam(exam_id));

-- ---------- Thao tác ----------

create function public.join_class(p_code text, p_student_code text default '') returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_class uuid;
begin
  if private.my_role() is distinct from 'student' then
    raise exception 'Chỉ tài khoản học sinh mới vào lớp bằng mã.';
  end if;
  select id into v_class from public.classes where join_code = upper(btrim(p_code));
  if v_class is null then
    raise exception 'Không có lớp nào dùng mã này. Em kiểm tra lại với giáo viên nhé.';
  end if;
  insert into public.class_members (class_id, student_id, student_code)
  values (v_class, auth.uid(), left(btrim(coalesce(p_student_code, '')), 30))
  on conflict (class_id, student_id) do nothing;
  return v_class;
end;
$$;

-- p_questions: [{"content": "...", "options": ["..."], "correct_index": 0, "explanation": "..."}]
create function public.create_exam(p_class uuid, p_title text, p_duration int, p_questions jsonb) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_exam uuid;
  v_question jsonb;
  v_number int := 0;
  v_options int;
  v_correct int;
begin
  if not private.is_teacher_of(p_class) then
    raise exception 'Bạn không phải giáo viên của lớp này.';
  end if;
  if jsonb_typeof(p_questions) is distinct from 'array'
    or jsonb_array_length(p_questions) not between 1 and 200 then
    raise exception 'Đề cần từ 1 đến 200 câu hỏi.';
  end if;

  insert into public.exams (class_id, title, duration_minutes, question_count)
  values (p_class, btrim(p_title), p_duration, jsonb_array_length(p_questions))
  returning id into v_exam;

  for v_question in select value from jsonb_array_elements(p_questions) loop
    v_number := v_number + 1;
    if jsonb_typeof(v_question -> 'options') is distinct from 'array' then
      raise exception 'Câu % chưa có các lựa chọn.', v_number;
    end if;
    v_options := jsonb_array_length(v_question -> 'options');
    v_correct := (v_question ->> 'correct_index')::int;
    if v_options not between 2 and 6 then
      raise exception 'Câu % cần từ 2 đến 6 lựa chọn.', v_number;
    end if;
    if v_correct is null or v_correct < 0 or v_correct >= v_options then
      raise exception 'Câu % chưa có đáp án đúng.', v_number;
    end if;
    if coalesce(btrim(v_question ->> 'content'), '') = '' or length(v_question::text) > 10000 then
      raise exception 'Câu % đang trống hoặc quá dài.', v_number;
    end if;
    insert into public.questions (exam_id, number, content, options, correct_index, explanation)
    values (v_exam, v_number, btrim(v_question ->> 'content'), v_question -> 'options',
      v_correct, coalesce(v_question ->> 'explanation', ''));
  end loop;
  return v_exam;
end;
$$;

create function private.check_answers(p_answers jsonb) returns void
language plpgsql immutable set search_path = '' as $$
begin
  if jsonb_typeof(p_answers) is distinct from 'object' or length(p_answers::text) > 10000 then
    raise exception 'Bài làm gửi lên không hợp lệ.';
  end if;
end;
$$;

-- Chấm từ câu trả lời đã lưu trong attempts
create function private.grade(p_attempt uuid) returns void
language sql security definer set search_path = '' as $$
  with result as (
    select a.id, count(*) as total,
      count(*) filter (where a.answers ->> q.number::text = q.correct_index::text) as correct
    from public.attempts a join public.questions q on q.exam_id = a.exam_id
    where a.id = p_attempt
    group by a.id
  )
  update public.attempts a
  set correct_count = r.correct,
      score = round(10.0 * r.correct / r.total, 2),
      submitted_at = least(now(), a.deadline)
  from result r
  where a.id = r.id and a.submitted_at is null;
$$;

-- Bắt đầu hoặc vào lại bài thi. Đồng hồ tính theo máy chủ, tải lại trang không được thêm giờ.
create function public.start_exam(p_exam uuid) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  v_exam public.exams;
  v_attempt public.attempts;
begin
  select * into v_exam from public.exams where id = p_exam;
  if v_exam.id is null or not private.is_member_of(v_exam.class_id) then
    raise exception 'Em chưa vào lớp có đề này.';
  end if;

  select * into v_attempt from public.attempts
    where exam_id = p_exam and student_id = auth.uid();
  if v_attempt.id is null then
    if not v_exam.is_open then
      raise exception 'Giáo viên đã đóng đề này.';
    end if;
    insert into public.attempts (exam_id, student_id, deadline)
    values (p_exam, auth.uid(), now() + make_interval(mins => v_exam.duration_minutes))
    on conflict (exam_id, student_id) do nothing;
    select * into v_attempt from public.attempts
      where exam_id = p_exam and student_id = auth.uid();
  end if;

  if v_attempt.submitted_at is null and now() > v_attempt.deadline then
    perform private.grade(v_attempt.id);
    return jsonb_build_object('submitted', true);
  end if;
  if v_attempt.submitted_at is not null then
    return jsonb_build_object('submitted', true);
  end if;

  return jsonb_build_object(
    'submitted', false,
    'remaining_seconds', floor(extract(epoch from v_attempt.deadline - now()))::int,
    'answers', v_attempt.answers,
    'questions', (
      select jsonb_agg(jsonb_build_object(
        'number', q.number, 'content', q.content, 'options', q.options) order by q.number)
      from public.questions q where q.exam_id = p_exam));
end;
$$;

create function public.save_answers(p_exam uuid, p_answers jsonb, p_tab_switches int default 0) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform private.check_answers(p_answers);
  update public.attempts
  set answers = p_answers,
      tab_switches = greatest(tab_switches, least(coalesce(p_tab_switches, 0), 9999))
  where exam_id = p_exam and student_id = auth.uid()
    and submitted_at is null and now() <= deadline + interval '15 seconds';
end;
$$;

-- Nộp bài. Quá giờ 15 giây thì chấm theo lần lưu cuối. Nộp lại không đổi được điểm.
create function public.submit_exam(p_exam uuid, p_answers jsonb, p_tab_switches int default 0) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  v_attempt public.attempts;
begin
  select * into v_attempt from public.attempts
    where exam_id = p_exam and student_id = auth.uid() for update;
  if v_attempt.id is null then
    raise exception 'Em chưa bắt đầu bài thi này.';
  end if;
  perform public.save_answers(p_exam, p_answers, p_tab_switches);
  perform private.grade(v_attempt.id);
  select * into v_attempt from public.attempts where id = v_attempt.id;
  return jsonb_build_object('score', v_attempt.score, 'correct_count', v_attempt.correct_count);
end;
$$;

-- Giáo viên mở bảng điểm: chấm nốt các bài đã hết giờ mà học sinh không bấm nộp
create function public.finish_expired(p_exam uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not private.is_teacher_of_exam(p_exam) then
    raise exception 'Bạn không phải giáo viên của lớp này.';
  end if;
  perform private.grade(id) from public.attempts
    where exam_id = p_exam and submitted_at is null and now() > deadline + interval '15 seconds';
end;
$$;

-- Học sinh xem đáp án: chỉ khi đã nộp và giáo viên đã công bố
create function public.review_exam(p_exam uuid) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  v_answers jsonb;
begin
  select a.answers into v_answers
  from public.attempts a join public.exams e on e.id = a.exam_id
  where a.exam_id = p_exam and a.student_id = auth.uid()
    and a.submitted_at is not null and e.answers_visible;
  if v_answers is null then
    raise exception 'Giáo viên chưa công bố đáp án đề này.';
  end if;
  return (
    select jsonb_agg(jsonb_build_object(
      'number', q.number, 'content', q.content, 'options', q.options,
      'correct_index', q.correct_index, 'explanation', q.explanation,
      'chosen_index', v_answers -> q.number::text) order by q.number)
    from public.questions q where q.exam_id = p_exam);
end;
$$;

-- ---------- Quyền gọi hàm ----------

revoke all on all functions in schema private from public, anon, authenticated;
grant usage on schema private to authenticated;
grant execute on function private.is_teacher_of(uuid), private.is_member_of(uuid),
  private.is_teacher_of_exam(uuid), private.teaches(uuid), private.my_role(),
  private.new_join_code() to authenticated;

revoke all on function public.join_class(text, text), public.create_exam(uuid, text, int, jsonb),
  public.start_exam(uuid), public.save_answers(uuid, jsonb, int),
  public.submit_exam(uuid, jsonb, int), public.review_exam(uuid),
  public.finish_expired(uuid) from public, anon;
grant execute on function public.join_class(text, text), public.create_exam(uuid, text, int, jsonb),
  public.start_exam(uuid), public.save_answers(uuid, jsonb, int),
  public.submit_exam(uuid, jsonb, int), public.review_exam(uuid),
  public.finish_expired(uuid) to authenticated;

commit;
