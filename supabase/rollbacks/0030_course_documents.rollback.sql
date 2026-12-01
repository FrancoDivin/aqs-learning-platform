-- ROLLBACK for migration 0030 (course-level documents, A10). Prepared 1 December 2026 as a reference for
-- Owen; NOT a migration and never run automatically. Run only with Owen's explicit authorisation, in one
-- transaction, and only if 0030 is applied and must be undone.
-- DATA: course-level documents (lesson_id is null) cannot exist after the rollback. Their rows are deleted
-- here; their files stay in the course-files bucket and fall to the 0017 orphan clean-up after its grace
-- period. Export them first if they must be kept.
begin;
drop function public.finish_course_resource_upload(uuid, text, boolean);
drop function public.begin_course_resource_upload(uuid, text, text, bigint);
delete from private.pending_uploads where kind = 'course_resource';
alter table private.pending_uploads drop constraint pending_uploads_check;
alter table private.pending_uploads add constraint pending_uploads_check check ((kind = 'thumbnail') = (lesson_id is null));
alter table private.pending_uploads drop constraint pending_uploads_kind_check;
alter table private.pending_uploads
  add constraint pending_uploads_kind_check check (kind in ('video', 'thumbnail', 'submission', 'caption', 'resource'));
-- course_content_guard refuses deletes on published courses; this administrative rollback runs with
-- the trigger disabled for this one statement only.
alter table public.lesson_resources disable trigger lesson_resources_guard;
delete from public.lesson_resources where lesson_id is null;
alter table public.lesson_resources enable trigger lesson_resources_guard;
drop index public.lesson_resources_course_level;
comment on column public.lesson_resources.lesson_id is null;
alter table public.lesson_resources drop constraint lesson_resources_course_fk;
alter table public.lesson_resources alter column lesson_id set not null;
commit;
