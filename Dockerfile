# syntax=docker/dockerfile:1

FROM golang:1.27.5-alpine@sha256:5f45016684b61f62471a0fb44e9f5db16a4583df2cd2897c8e601123415c124d AS build

RUN apk add --no-cache ca-certificates gcc musl-dev \
	&& addgroup -g 65532 -S app \
	&& adduser -S -D -H -u 65532 -G app app \
	&& mkdir -p /data \
	&& touch /data/.keep \
	&& chown -R 65532:65532 /data

WORKDIR /src

COPY go.mod go.sum ./
RUN go mod download

COPY . .

ENV CGO_ENABLED=1 \
	GOPROXY=https://proxy.golang.org,direct \
	GOSUMDB=sum.golang.org

RUN go build -mod=readonly -trimpath -buildvcs=false \
		-tags "netgo,osusergo,sqlite_omit_load_extension" \
		-ldflags '-s -w -linkmode external -extldflags "-static"' \
		-o /out/github2telegram . \
	&& (ldd /out/github2telegram > /tmp/ldd.txt 2>&1 || true) \
	&& cat /tmp/ldd.txt \
	&& grep -Eq 'not a dynamic executable|Not a valid dynamic program' /tmp/ldd.txt

FROM scratch

COPY --from=build /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY --from=build /etc/passwd /etc/passwd
COPY --from=build /etc/group /etc/group
COPY --from=build --chown=65532:65532 /data /data
COPY --from=build /out/github2telegram /github2telegram

USER 65532:65532
WORKDIR /data
ENV SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt

ENTRYPOINT ["/github2telegram"]
CMD ["-c", "/config.yaml"]
