// The browser time zone (an IANA name, Europe/Berlin) for the server: the app shows times in it,
// unless the user selects a zone in the profile. There is no request header for it, so we use a cookie
const timeZone = Intl.DateTimeFormat().resolvedOptions().timeZone
const current = document.cookie.match(/(?:^|; )time_zone=([^;]*)/)?.[1]

if (timeZone && decodeURIComponent(current ?? "") !== timeZone) {
  document.cookie = `time_zone=${encodeURIComponent(timeZone)}; path=/; max-age=31536000; samesite=lax`
}
