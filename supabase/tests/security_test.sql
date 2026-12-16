-- Kiểm tra quyền truy cập. Sai ở đâu thì psql dừng và CI báo đỏ ở đó.
\set ON_ERROR_STOP on

insert into auth.users (id, raw_user_meta_data) values
  ('00000000-0000-0000-0000-0000000000a1', '{"role":"teacher","full_name":"Cô A"}'),
  ('00000000-0000-0000-0000-0000000000a2', '{"role":"teacher","full_name":"Thầy B"}'),
  ('00000000-0000-0000-0000-0000000000b1', '{"role":"student","full_name":"An"}'),
  ('00000000-0000-0000-0000-0000000000b2', '{"role":"student","full_name":"Bình"}'),
  ('00000000-0000-0000-0000-0000000000b3', '{"role":"admin"}');

create schema test;
grant usage on schema test to authenticated, anon;

create function test.ok(p_ok boolean, p_name text) returns void language plpgsql as $$
begin
  if p_ok is not true then raise exception 'HỎNG: %', p_name; end if;
  raise notice 'đạt: %', p_name;
end $$;

-- Câu lệnh phải bị từ chối
create function test.denied(p_sql text, p_name text) returns void language plpgsql as $$
begin
  begin
    execute p_sql;
  exception when others then
    raise notice 'đạt: % (%)', p_name, sqlerrm;
    return;
  end;
  raise exception 'HỎNG: %', p_name;
end $$;

-- Câu lệnh chạy được nhưng không được đụng tới dòng nào
create function test.no_rows(p_sql text, p_name text) returns void language plpgsql as $$
declare n bigint;
begin
  execute p_sql;
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'HỎNG: %', p_name; end if;
  raise notice 'đạt: %', p_name;
end $$;
grant execute on all functions in schema test to authenticated, anon;

select test.ok((select role from public.profiles where id = '00000000-0000-0000-0000-0000000000b3') = 'student',
  'vai trò lạ thành học sinh');

-- Giáo viên A tạo lớp và đề
set role authenticated;
set request.uid = '00000000-0000-0000-0000-0000000000a1';
insert into public.classes (name) values ('12A1');
select id as class_id, join_code from public.classes \gset
select public.create_exam(:'class_id', 'Đề 1', 30,
  '[{"content":"1+1?","options":["1","2"],"correct_index":1,"explanation":"e"},
    {"content":"2+2?","options":["4","5"],"correct_index":0}]') as exam_id \gset
select test.ok(length(:'join_code') = 8, 'mã lớp 8 ký tự');
select test.denied(format($$select public.create_exam(%L, 'x', 30, '[{"content":"a","options":["1","2"],"correct_index":5}]')$$, :'class_id'),
  'đáp án ngoài phạm vi bị từ chối');
select test.ok((select count(*) from public.exams) = 1, 'đề lỗi không để lại rác');
select test.denied(format($$update public.classes set teacher_id = %L$$, '00000000-0000-0000-0000-0000000000a2'), 'không đổi được chủ lớp');

-- Giáo viên B không thấy gì
set request.uid = '00000000-0000-0000-0000-0000000000a2';
select test.ok((select count(*) from public.classes) + (select count(*) from public.exams)
  + (select count(*) from public.questions) = 0, 'giáo viên khác không thấy lớp, đề, câu hỏi');
select test.denied(format($$select public.create_exam(%L, 'x', 30, '[{"content":"a","options":["1","2"],"correct_index":0}]')$$, :'class_id'),
  'giáo viên khác không thêm được đề');
select test.no_rows(format($$delete from public.exams where id = %L$$, :'exam_id'), 'giáo viên khác không xoá được đề');
select test.denied($$select public.join_class('ABCDEFGH', '')$$, 'giáo viên không vào lớp như học sinh');

-- Học sinh An
set request.uid = '00000000-0000-0000-0000-0000000000b1';
select test.denied($$insert into public.classes (name) values ('lớp giả')$$, 'học sinh không tạo được lớp');
select test.denied(format($$select public.start_exam(%L)$$, :'exam_id'), 'chưa vào lớp thì không thi được');
select test.denied($$update public.profiles set role = 'teacher'$$, 'học sinh không tự lên giáo viên');
select test.denied(format($$insert into public.class_members (class_id, student_id) values (%L, auth.uid())$$, :'class_id'), 'không vào lớp thiếu mã');
select public.join_class(lower(:'join_code'), 'HS01');
select test.ok((select count(*) from public.exams) = 1, 'vào lớp thì thấy đề');
select test.ok((select count(*) from public.questions) = 0, 'học sinh không đọc được câu hỏi và đáp án');
select public.start_exam(:'exam_id') as started \gset
select test.ok(jsonb_array_length(:'started'::jsonb -> 'questions') = 2, 'nhận đủ câu hỏi');
select test.ok(:'started' not like '%correct%' and :'started' not like '%explanation%', 'đề gửi xuống không có đáp án');
select test.denied($$update public.attempts set score = 10$$, 'học sinh không sửa được điểm');
select test.no_rows($$delete from public.attempts$$, 'học sinh không xoá được bài làm');
select test.denied(format($$select public.review_exam(%L)$$, :'exam_id'), 'chưa nộp thì không xem được đáp án');
select public.save_answers(:'exam_id', '{"1":1}', 2);
select test.ok(public.start_exam(:'exam_id') -> 'answers' = '{"1":1}'::jsonb, 'tải lại trang vẫn còn bài');
select test.ok((public.submit_exam(:'exam_id', '{"1":1,"2":1}', 3) ->> 'score')::numeric = 5, 'chấm đúng 5 điểm');
select test.ok((public.submit_exam(:'exam_id', '{"1":1,"2":0}', 0) ->> 'score')::numeric = 5, 'nộp lại không đổi điểm');
select test.denied(format($$select public.review_exam(%L)$$, :'exam_id'), 'giáo viên chưa công bố thì chưa xem được');
select test.denied(format($$select public.finish_expired(%L)$$, :'exam_id'), 'học sinh không gọi được hàm của giáo viên');
select test.denied($$select private.grade(gen_random_uuid())$$, 'không gọi được hàm chấm nội bộ');

-- Học sinh Bình ngoài lớp
set request.uid = '00000000-0000-0000-0000-0000000000b2';
select test.ok((select count(*) from public.attempts) = 0, 'không thấy bài của bạn khác');
select test.ok((select count(*) from public.profiles) = 1, 'chỉ thấy hồ sơ của mình');

-- Giáo viên A xem điểm, công bố đáp án, đóng đề
set request.uid = '00000000-0000-0000-0000-0000000000a1';
select test.ok((select score from public.attempts) = 5 and (select tab_switches from public.attempts) = 3, 'giáo viên thấy điểm');
select test.ok((select count(*) from public.profiles) = 2, 'giáo viên thấy tên học sinh của mình');
select test.denied($$update public.attempts set score = 10$$, 'giáo viên cũng không sửa thẳng điểm');
update public.exams set answers_visible = true, is_open = false;

set request.uid = '00000000-0000-0000-0000-0000000000b1';
select test.ok(public.review_exam(:'exam_id') -> 1 ->> 'correct_index' = '0', 'đã công bố thì xem được đáp án');

set request.uid = '00000000-0000-0000-0000-0000000000b2';
select public.join_class(:'join_code', '');
select test.denied(format($$select public.start_exam(%L)$$, :'exam_id'), 'đề đã đóng thì không bắt đầu được');

-- Quá giờ: bài nộp trễ chỉ tính phần đã lưu
set request.uid = '00000000-0000-0000-0000-0000000000a1';
update public.exams set is_open = true;
set request.uid = '00000000-0000-0000-0000-0000000000b2';
select public.start_exam(:'exam_id');
reset role;
update public.attempts set deadline = now() - interval '1 minute'
  where student_id = '00000000-0000-0000-0000-0000000000b2';
set role authenticated;
select test.ok((public.submit_exam(:'exam_id', '{"1":1,"2":0}', 0) ->> 'score')::numeric = 0, 'nộp sau giờ không được tính');

-- Chưa đăng nhập
set role anon;
set request.uid = '';
select test.denied($$select * from public.classes$$, 'khách không đọc được lớp');
select test.denied($$select * from public.questions$$, 'khách không đọc được câu hỏi');
select test.denied(format($$select public.start_exam(%L)$$, :'exam_id'), 'khách không gọi được hàm thi');
reset role;
select 'TẤT CẢ ĐẠT' as ket_qua;
