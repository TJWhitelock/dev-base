#!/bin/sh
# Fails unless .github/grype-accepted.yaml has exactly one real '# expires: YYYY-MM-DD' date (UTC) that is today or
# later, and no more than 92 days away, so accepted findings are always looked at again within three months.
# Every check is written so that an error lands on the failing side.
set -eu
file=.github/grype-accepted.yaml
expires=$(sed -n 's/^# expires: *\([0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\}\) *$/\1/p' "$file")
case $expires in
  [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) ;;
  *) echo "$file needs exactly one '# expires: YYYY-MM-DD' line." >&2; exit 1 ;;
esac
if [ "$(date -u -d "$expires" +%Y-%m-%d 2>/dev/null || true)" != "$expires" ]; then
  echo "$file: '$expires' is not a real date." >&2; exit 1
fi
today=$(date -u +%Y%m%d)
limit=$(date -u -d '+92 days' +%Y%m%d)
until=$(echo "$expires" | tr -d -)
if [ "$today" -le "$until" ] && [ "$until" -le "$limit" ]; then
  echo "Accepted findings valid until the end of $expires (UTC)."
elif [ "$today" -le "$until" ]; then
  echo "$file: the expiry $expires is more than 92 days away; set one within three months." >&2; exit 1
else
  echo "The accepted findings in $file expired on $expires. Check whether a fix is out, then remove or renew them." >&2
  exit 1
fi
