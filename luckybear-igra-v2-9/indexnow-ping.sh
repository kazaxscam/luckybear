#!/usr/bin/env bash
# IndexNow — мгновенно сообщает Яндексу (и Bing) о новых/изменённых страницах.
# Запускайте ПОСЛЕ деплоя сайта на боевой домен. Требует, чтобы файл ключа
# 02ba67918d884a40b0bc3bfcf60152fb.txt лежал в корне сайта (он уже добавлен в архив).
#
# Использование:  bash indexnow-ping.sh
set -e

HOST="luckybear-igra.ru"
KEY="02ba67918d884a40b0bc3bfcf60152fb"
KEYLOC="https://${HOST}/${KEY}.txt"

URLS=(
  "https://${HOST}/"
  "https://${HOST}/bonus.html"
  "https://${HOST}/registraciya.html"
  "https://${HOST}/zerkalo.html"
  "https://${HOST}/promokod.html"
  "https://${HOST}/sloty.html"
  "https://${HOST}/skachat.html"
  "https://${HOST}/otzyvy.html"
  "https://${HOST}/ne-otkryvaetsya.html"
  "https://${HOST}/vyvod-deneg.html"
  "https://${HOST}/bonus-bez-depozita.html"
)

# Собираем JSON
LIST=$(printf '"%s",' "${URLS[@]}")
LIST="[${LIST%,}]"
BODY=$(cat <<JSON
{"host":"${HOST}","key":"${KEY}","keyLocation":"${KEYLOC}","urlList":${LIST}}
JSON
)

echo "Отправляю ${#URLS[@]} URL в IndexNow (Яндекс + Bing)..."
# Яндекс IndexNow endpoint
curl -sS -X POST "https://yandex.com/indexnow" \
  -H "Content-Type: application/json; charset=utf-8" \
  -d "$BODY" -w "\nЯндекс HTTP: %{http_code}\n"

# Универсальный endpoint (дублирует в Bing и партнёров)
curl -sS -X POST "https://api.indexnow.org/indexnow" \
  -H "Content-Type: application/json; charset=utf-8" \
  -d "$BODY" -w "\nIndexNow HTTP: %{http_code}\n"

echo "Готово. Код 200/202 = принято."
