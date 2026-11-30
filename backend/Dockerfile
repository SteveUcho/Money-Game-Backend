FROM golang:1.26.10 AS builder
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -o /app/backend .

FROM cgr.dev/chainguard/static:latest
COPY --from=builder /app/backend /backend

EXPOSE 8080

ENTRYPOINT ["/backend"]
