"""Local teaching server. Python standard library only; not a production server."""

import argparse
from datetime import datetime, timezone
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import json
import os
from pathlib import Path
import socket
import sys
from threading import Lock

LAB = Path(__file__).resolve().parent
LOG_LOCK = Lock()


class LabHTTPServer(ThreadingHTTPServer):
    # Windows SO_REUSEADDR can permit multiple listeners on the same address.
    allow_reuse_address = False

    def server_bind(self):
        if os.name == "nt":
            self.socket.setsockopt(socket.SOL_SOCKET, socket.SO_EXCLUSIVEADDRUSE, 1)
        super().server_bind()


def load_config(path):
    config = json.loads(Path(path).read_text(encoding="utf-8-sig"))
    if not isinstance(config, dict):
        raise ValueError("configuration must be a JSON object")
    if config.get("host") != "127.0.0.1":
        raise ValueError("host must be 127.0.0.1 for this local lab")
    port = config.get("port")
    if type(port) is not int or not 1024 <= port <= 65535:
        raise ValueError("port must be an integer between 1024 and 65535")
    if not isinstance(config.get("site_root"), str) or not config["site_root"].strip():
        raise ValueError("site_root must be a non-empty path string")
    site_root = (LAB / config["site_root"]).resolve()
    allowed = [LAB / "site", LAB / "runtime" / "sites"]
    if not any(site_root.is_relative_to(root.resolve()) for root in allowed):
        raise ValueError("site_root must be inside lab/site or lab/runtime/sites")
    if not (site_root / "index.html").is_file():
        raise ValueError(f"index.html not found in {site_root}")
    return config["host"], port, site_root


class Handler(SimpleHTTPRequestHandler):
    server_version = "ISP-Lab/1.0"

    def list_directory(self, path):
        self.send_error(404, "Directory listing disabled")
        return None

    def send_head(self):
        target = Path(self.translate_path(self.path)).resolve()
        if not target.is_relative_to(Path(self.directory).resolve()):
            self.send_error(403, "Outside site root")
            return None
        return super().send_head()

    def end_headers(self):
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Cache-Control", "no-cache")
        super().end_headers()

    def log_request(self, code="-", size="-"):
        record = {
            "timestamp": datetime.now(timezone.utc).isoformat(),
            "client": self.client_address[0],
            "method": self.command,
            "path": self.path,
            "status": int(code) if str(code).isdigit() else str(code),
        }
        with LOG_LOCK:
            with (LAB / "runtime" / "logs" / "access.jsonl").open(
                "a", encoding="utf-8"
            ) as output:
                output.write(json.dumps(record, ensure_ascii=True) + "\n")
        print(f'{record["method"]} {record["path"]} {code}', flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--config", type=Path, default=LAB / "config" / "server.json")
    args = parser.parse_args()
    try:
        host, port, site_root = load_config(args.config)
        (LAB / "runtime" / "logs").mkdir(parents=True, exist_ok=True)
        handler = partial(Handler, directory=str(site_root))
        with LabHTTPServer((host, port), handler) as server:
            print(f"LAN Party: http://{host}:{port}", flush=True)
            print(f"Site: {site_root}\nStop: Ctrl+C", flush=True)
            try:
                server.serve_forever()
            except KeyboardInterrupt:
                print("\nServer stopped.", flush=True)
        return 0
    except (OSError, ValueError, KeyError, TypeError) as error:
        print(f"Startup failed: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())

