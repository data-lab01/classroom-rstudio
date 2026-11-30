# Lecturer guide -- Classroom RStudio

*Classroom RStudio packaged by Robert Bakyayita*

Lecturer accounts work like student accounts, plus they can **publish course materials** to every student.

## Sharing course materials
- Everything in your `course-materials` folder is visible to **all users, read-only**.
- **Add files:** in the Files panel open `course-materials` → **Upload**, or save a script/report straight
  into it (**File → Save As…** → `~/course-materials`).
- Organise by course, for example `course-materials/BST2101/week01/`.
- Students can't change these files. Tell them to **copy** a file into their own folder before editing it.

## Suggested workflow for a practical session
1. Before class: put a template report (e.g. `practical-03.Rmd`) and its data in `course-materials/<course>/`.
2. Students copy it to their home folder, fill it in, and click **Knit** to produce a PDF or Word file.
3. Students submit the PDF or Word file through the university's usual system (for example the LMS or email).

## Examples you can reuse
Your `examples` folder contains the same examples students get (`START-HERE.md`, the R script, the research
report and the map). Copy them into `course-materials` and adapt them for your teaching.

## Accounts and passwords
Accounts are created by the system administrator (`manage.sh add-users`). Send them your class list as a
text file with one `studentID, Full Name` per line. Password resets also go through the administrator.

## Fair use of the server
Everyone shares the server's memory and processors. For very large datasets or long simulations,
talk to the administrator first. Idle sessions are paused automatically after 2 hours.
