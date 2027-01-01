#!/bin/sh
# Meldt gewijzigde pagina's bij IndexNow (Bing, Yandex e.a.), zodat ze sneller
# opnieuw gecrawld worden. Draai dit NA een deploy, met de gewijzigde URL's:
#
#   sh scripts/indexnow-ping.sh https://walkthrough-time.com/ https://walkthrough-time.com/privacy-policy.html
#
# Zonder argumenten worden alle URL's uit sitemap.xml gemeld.
# De sleutel staat in indexnow-<sleutel>.txt in de root; die is bewust publiek.

KEY="8ba69ea9d7c47fcfecfe92350c810b59"
HOST="walkthrough-time.com"

if [ "$#" -eq 0 ]; then
  set -- $(grep -o '<loc>[^<]*</loc>' "$(dirname "$0")/../sitemap.xml" | sed 's/<[^>]*>//g')
fi

# Bouw de JSON-lijst: "url1","url2",...
URLS=""
for u in "$@"; do
  URLS="$URLS${URLS:+,}\"$u\""
done

# --ssl-no-revoke: op Windows faalt curl anders met exit 35 (certificaatcontrole)
curl -sS --ssl-no-revoke -o /dev/null -w "IndexNow: HTTP %{http_code} (200/202 = ontvangen)\n" \
  -X POST https://api.indexnow.org/indexnow \
  -H "Content-Type: application/json; charset=utf-8" \
  -d "{\"host\":\"$HOST\",\"key\":\"$KEY\",\"keyLocation\":\"https://$HOST/indexnow-$KEY.txt\",\"urlList\":[$URLS]}"
