FROM --platform=$BUILDPLATFORM golang:1.22-alpine AS builder

ARG TARGETOS
ARG TARGETARCH

WORKDIR /app

COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN go mod verify && CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build -trimpath -o legit

FROM alpine:3.22

RUN apk add --no-cache git

WORKDIR /app

COPY --from=builder /app/legit ./
COPY --from=builder /app/static ./static
COPY --from=builder /app/templates ./templates
COPY --from=builder /app/config.yaml ./

EXPOSE 5555

CMD ["./legit"]
