FROM golang:1.15 as builder
WORKDIR /go/src/github.com/team-rocket
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -v -o app

FROM alpine
RUN apk update && apk add --no-cache ca-certificates && adduser -D -H -u 10001 appuser
COPY --from=builder /go/src/github.com/team-rocket/app /app
USER appuser
CMD ["/app"]
