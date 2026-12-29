# syntax=docker/dockerfile:1.29@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183
FROM germannewsmaker/myspeed:1.0.9@sha256:3a3e774b3f78d930a5a962d625b99bcb3d71730bfeb4a6b93e04fd38cfe7d9a9 AS upstream

# MySpeed 1.0.9 ships the packages of its release day. A fresh install takes
# the newest versions its own ranges allow. bcrypt 5 and sqlite3 pin a tar
# release line without fixes, which bcrypt 6 and the override replace.
# Sequelize asks for uuid 8, whose fixes start at 11.
FROM node:24-alpine@sha256:deb5d6677935319519001805859a80efb24b45a7e9e291f574809f3b938eba6f AS deps
WORKDIR /myspeed
COPY --from=upstream /myspeed/package.json ./
RUN npm pkg set dependencies.bcrypt=^6.0.0 overrides.tar=^8.1.12 overrides.uuid=^11.1.1 \
    && npm install --omit=dev --omit=optional --no-audit --no-fund \
    && node -e "require('bcrypt'); require('sqlite3'); require('sequelize')"

FROM node:24-alpine@sha256:deb5d6677935319519001805859a80efb24b45a7e9e291f574809f3b938eba6f

LABEL org.opencontainers.image.title="MySpeed" \
      org.opencontainers.image.description="MySpeed on a current Alpine and Node.js, rebuilt every week" \
      org.opencontainers.image.source="https://github.com/junkerderprovinz/myspeed" \
      org.opencontainers.image.version="1.0.9" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.vendor="junkerderprovinz"

# MySpeed only needs node itself, so npm and yarn stay out of the image.
RUN apk upgrade --no-cache \
    && apk add --no-cache tzdata \
    && rm -rf /opt/yarn-* /usr/local/lib/node_modules \
        /usr/local/bin/corepack /usr/local/bin/npm /usr/local/bin/npx \
        /usr/local/bin/yarn /usr/local/bin/yarnpkg

ENV NODE_ENV=production \
    TZ=Etc/UTC

WORKDIR /myspeed
COPY --from=upstream /myspeed/build ./build
COPY --from=upstream /myspeed/server ./server
COPY --from=deps /myspeed/package.json ./
COPY --from=deps /myspeed/node_modules ./node_modules
ADD https://raw.githubusercontent.com/gnmyt/MySpeed/v1.0.9/LICENSE /usr/share/licenses/myspeed/LICENSE

VOLUME ["/myspeed/data"]
EXPOSE 5216

CMD ["node", "server"]
