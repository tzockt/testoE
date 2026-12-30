# Abhaengigkeiten installieren (reines JavaScript, daher auf der Build-Plattform)
FROM --platform=$BUILDPLATFORM node:26-alpine AS deps
WORKDIR /bot
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

# Laufzeit: nur Node aus Alpine, ohne npm und yarn (weniger Angriffsflaeche).
# Alpine liefert Node auch fuer arm/v7, das node-Image nicht mehr.
FROM alpine:3.25

# sqlite-libs aus edge: 3.55.0 behebt Luecken, fuer die 3.25 noch kein Paket hat.
# Kann weg, sobald Alpine 3.25 selbst mindestens 3.55.0 liefert.
RUN apk upgrade --no-cache && apk add --no-cache nodejs \
 && apk add --no-cache --repository=https://dl-cdn.alpinelinux.org/alpine/edge/main 'sqlite-libs>=3.55.0'

ENV NODE_ENV=production

WORKDIR /bot

COPY --from=deps /bot/node_modules ./node_modules
COPY . .

CMD ["node", "main.js"]
