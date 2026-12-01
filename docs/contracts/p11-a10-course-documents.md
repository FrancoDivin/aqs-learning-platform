# Contract p11-a10: course-level documents

Plan tasks: A10 (P11 gap: documents for the whole course, not one lesson)
Status: draft (2 December 2026, prepared by Claude for Franco to review and Owen to approve). Not agreed.
Migration number reserved: none yet. The reference uses 0030 (`be/a10-course-documents` `910a85c`), after
0029. Owen reserves the real number and authors the migration (A-19).

A course document is a `lesson_resources` row with `lesson_id` null. The rules for who may see and open a
file are the existing ones (0007, 0010, 0027), unchanged.

## Function: public.begin_course_resource_upload(p_course uuid, p_file_name text, p_content_type text, p_size_bytes bigint)

Who may call:
- course staff of a course that is an editable draft (`private.lock_course_for_edit`);
- everyone else gets the same generic refusal: unknown course, not staff, another organisation, a
  suspended organisation, a published or archived course, or a course waiting for approval.

Returns: `text`, the storage path to upload to, `{course id}/{new id}/{file name}`, in bucket
`course-files`.

Errors (`invalid`, 22023):
- "AQS: the file name must be 1 to 255 characters without slashes"
- "AQS: this type of file cannot be added to a course" (the same types as lesson files)
- "AQS: files can be at most 100 MB"
- "AQS: too many files are uploading for this course; wait for them to finish, then try again" (at most
  50 pending lesson and course files together; pending course files older than 24 hours are cleared)

`forbidden` (42501): the generic refusal above.

pgTAP contract check: `089_course_documents` tests 1–17.

## Function: public.finish_course_resource_upload(p_course uuid, p_path text, p_downloadable boolean)

Who may call: as above.

Returns: `uuid`, the new document id (the id in the path).

Errors (`invalid`, 22023):
- "AQS: this upload was not started or was cancelled; upload the file again" (also when a lesson file's
  path is used here)
- "AQS: the file did not arrive; upload it again"
- "AQS: files can be at most 100 MB" (the stored size is checked again)

`p_downloadable` null means not downloadable (L7a).

pgTAP contract check: `089_course_documents` tests 3–8.

## Existing functions used unchanged

| Function | Purpose |
| --- | --- |
| `public.cancel_pending_upload(p_path text)` (0018) | After a failed upload; works for any kind |
| `public.update_lesson_resource(uuid, text, boolean)` (0010) | Rename; allow or stop downloads. Keyed on the course, so course documents work (089 #26) |
| `public.delete_lesson_resource(uuid)` (0010) | Remove (089 #27) |
| `public.media_access('resource', uuid)` (0010), through the `media-url` Edge Function | Open or download. Learners only for downloadable files; staff for any (089 #19, #30, #31) |

## Table columns the frontend reads directly

`lesson_resources`: `id, file_name, content_type, size_bytes, downloadable` (learners);
`storage_path` as well (staff panel only).

Filter: `course_id = <course>` and `lesson_id is null`. The row rules decide who sees rows:
- staff and the organisation's admins;
- enrolled learners of a published or archived course.

Nobody else sees any row (089 #18, #20, #21, #28, #29, #32).

## Edge Function: media-url (unchanged)

Request: `{ kind: 'resource', id, download? }`. Response: `{ url, expiresAt }` (a 15-minute signed link).
Caller check: the signed-in caller's session; the database decides through `media_access`.

## Screens that use it

- Course editor, Details tab: "Course documents" card (staff; add only while the course is an editable
  draft).
- Course page `/courses/:courseId`: "Course documents" list for enrolled learners (downloadable files
  only).

Frontend reference: `fe/a10-course-documents-ui` `f8bc80d` (no database files).

## Evidence

- Sandbox (reference 0030, PostgreSQL 16): 089 32/32; database 1,833 tests in 35 files; rollback check
  passes. Direct Storage access by a learner is refused (probe on the Storage shim).
- Staging: not yet. Real Storage, the `media-url` link and the browser flows are P9/P11 checks.
