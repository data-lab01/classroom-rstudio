# Custom sign-in page (optional)

Most institutions only need the settings in `.env` (`INSTITUTION_NAME`, `LOGIN_TAGLINE`,
`LOGIN_FEATURES`, `LOGIN_HELP`, `LOGIN_USERNAME_EXAMPLE`).

For complete control, put your own HTML (and CSS in a `<style>` block) in a file named
`login.html` in this folder, then run `sudo ./manage.sh start`. It is shown on the RStudio
sign-in page instead of the built-in design. Delete the file to go back to the built-in design.
