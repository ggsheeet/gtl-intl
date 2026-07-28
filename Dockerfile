# Build stage
FROM golang:1.23-alpine AS builder
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -tags !dev -ldflags="-w -s" -o gtl-intl .

# Final stage - using alpine instead of scratch for CA certificates
FROM alpine:latest AS production
# Install CA certificates for SSL/TLS connections
RUN apk --no-cache add ca-certificates
WORKDIR /root/
COPY --from=builder /app/gtl-intl .
ENV PORT=8080
EXPOSE 8080
CMD ["./gtl-intl"]