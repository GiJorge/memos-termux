# memos-termux

## How it was built

Built natively in Termux from the upstream tag 26.11.3:

    go build -ldflags "-s -w \
      -X github.com/usememos/memos/internal/version.Version=26.11.3 \
      -X github.com/usememos/memos/internal/version.Commit=<commit sha of the tag>" \
      -o memos ./cmd/memos

The web frontend was built first with `pnpm release` in `web/`, which writes into `server/frontend/dist` and gets embedded in the binary.
