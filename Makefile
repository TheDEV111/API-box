BINARY  := apibox
PKG     := github.com/TheDEV111/API-box
VERSION ?= $(shell git describe --tags --always --dirty 2>/dev/null || echo dev)
COMMIT  ?= $(shell git rev-parse --short HEAD 2>/dev/null || echo none)
DATE    ?= $(shell date -u +%Y-%m-%dT%H:%M:%SZ)
LDFLAGS := -s -w \
	-X $(PKG)/internal/version.Version=$(VERSION) \
	-X $(PKG)/internal/version.Commit=$(COMMIT) \
	-X $(PKG)/internal/version.Date=$(DATE)

.PHONY: all build run test test-race cover fmt fmt-check vet lint tidy clean help

all: fmt-check vet lint test build ## Run every local quality gate

build: ## Build bin/apibox
	go build -trimpath -ldflags "$(LDFLAGS)" -o bin/$(BINARY) ./cmd/apibox

run: build ## Build and print version
	./bin/$(BINARY) version

test: ## Run unit tests
	go test ./...

test-race: ## Run tests with the race detector
	go test -race ./...

cover: ## Run tests with coverage summary
	go test -coverprofile=coverage.out ./...
	go tool cover -func=coverage.out | tail -n 1

fmt: ## Format code
	gofmt -s -w .

fmt-check: ## Fail if code is not gofmt-clean
	@out=$$(gofmt -s -l .); if [ -n "$$out" ]; then echo "gofmt needed:"; echo "$$out"; exit 1; fi

vet: ## Run go vet
	go vet ./...

lint: ## Run golangci-lint
	golangci-lint run

tidy: ## Tidy go.mod/go.sum
	go mod tidy

clean: ## Remove build artefacts
	rm -rf bin coverage.out dist

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-12s %s\n", $$1, $$2}'
