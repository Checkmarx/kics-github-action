FROM node:26.14.0-alpine3.24@sha256:0b8e30cad39525bc7475b098af04fae90f37a981945a51bc129288087ec9129f AS builder

WORKDIR /build

COPY package.json package-lock.json ./
# Optional npmrc secret, only used on runners that cannot reach registry.npmjs.org directly
RUN --mount=type=secret,id=npmrc,target=/root/.npmrc,required=false npm ci

COPY src ./src
RUN npm run build

FROM docker.io/checkmarx/kics:v2.2.3@sha256:3a4b37f6dc3e76b0169130e670f439f6d58e3a297734ff9ce1ceac5430634120 AS kics-env

FROM cgr.dev/chainguard/node:latest@sha256:0f518d4688fef60228758d34d779aad41f26cc67c96c2f40a729588145d26dca

USER root

COPY --from=kics-env /app /app
COPY --from=builder /build/dist /app/dist

COPY ./entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
