#!/usr/bin/env python3
"""Serve a Godot web build without caching, for local visual checks only."""
import functools
import http.server
import os
import pathlib
import sys

ROOT = pathlib.Path(os.environ.get("PALIM_WEB_ROOT", str(pathlib.Path(__file__).resolve().parents[1] / "build" / "web"))).resolve()


class Handler(http.server.SimpleHTTPRequestHandler):
    extensions_map = {
        **http.server.SimpleHTTPRequestHandler.extensions_map,
        ".wasm": "application/wasm",
        ".pck": "application/octet-stream",
        ".js": "text/javascript",
    }

    def end_headers(self) -> None:
        self.send_header("Cache-Control", "no-store, max-age=0")
        self.send_header("Cross-Origin-Opener-Policy", "same-origin")
        self.send_header("Cross-Origin-Embedder-Policy", "require-corp")
        super().end_headers()

    def log_message(self, fmt: str, *args) -> None:
        sys.stderr.write("%s\n" % (fmt % args))


def main() -> int:
    if not (ROOT / "index.html").exists():
        print("No web build at", ROOT)
        return 1
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 3000
    handler = functools.partial(Handler, directory=str(ROOT))
    http.server.ThreadingHTTPServer(("0.0.0.0", port), handler).serve_forever()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
