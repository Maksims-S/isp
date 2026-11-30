"""Server contract checks, independent of the student AI experiments."""

from functools import partial
from http.client import HTTPConnection
import json
from pathlib import Path
import sys
import tempfile
from threading import Thread
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import server


class ConfigTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        (self.root / "site").mkdir()
        (self.root / "site" / "index.html").write_text("LAN Party", encoding="utf-8")
        self.config = self.root / "server.json"
        self.patch = patch.object(server, "LAB", self.root)
        self.patch.start()

    def tearDown(self):
        self.patch.stop()
        self.temp.cleanup()

    def write(self, **overrides):
        config = {"host": "127.0.0.1", "port": 8080, "site_root": "site"}
        config.update(overrides)
        self.config.write_text(json.dumps(config), encoding="utf-8-sig")

    def test_valid_config_accepts_bom(self):
        self.write()
        self.assertEqual(server.load_config(self.config), ("127.0.0.1", 8080, self.root / "site"))

    def test_rejects_non_loopback_host(self):
        self.write(host="0.0.0.0")
        with self.assertRaises(ValueError):
            server.load_config(self.config)

    def test_rejects_invalid_ports(self):
        for port in [0, 80, 65536, "8080", True, None]:
            with self.subTest(port=port):
                self.write(port=port)
                with self.assertRaises(ValueError):
                    server.load_config(self.config)

    def test_rejects_root_outside_site(self):
        for root in ["..", "config", "runtime/logs", "site-other"]:
            with self.subTest(root=root):
                self.write(site_root=root)
                with self.assertRaises(ValueError):
                    server.load_config(self.config)

    def test_requires_index(self):
        self.write(site_root="site/missing")
        with self.assertRaises(ValueError):
            server.load_config(self.config)

    def test_accepts_runtime_site_copy(self):
        target = self.root / "runtime" / "sites" / "copy"
        target.mkdir(parents=True)
        (target / "index.html").write_text("test", encoding="utf-8")
        self.write(site_root="runtime/sites/copy")
        self.assertEqual(server.load_config(self.config)[2], target)

    def test_rejects_non_object_and_invalid_site_root(self):
        self.config.write_text('[]', encoding="utf-8")
        with self.assertRaises(ValueError):
            server.load_config(self.config)
        for value in [None, "", 42]:
            self.write(site_root=value)
            with self.assertRaises(ValueError):
                server.load_config(self.config)


class HttpTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp = tempfile.TemporaryDirectory()
        cls.root = Path(cls.temp.name)
        cls.site = cls.root / "site"
        cls.site.mkdir()
        (cls.site / "index.html").write_text("LAN Party", encoding="utf-8")
        (cls.site / "empty").mkdir()
        (cls.site / "health.json").write_text('{"service":"isp-lab"}', encoding="utf-8")
        (cls.root / "runtime" / "logs").mkdir(parents=True)
        cls.patch = patch.object(server, "LAB", cls.root)
        cls.patch.start()
        cls.http = server.LabHTTPServer(("127.0.0.1", 0), partial(server.Handler, directory=str(cls.site)))
        cls.thread = Thread(target=cls.http.serve_forever, daemon=True)
        cls.thread.start()

    @classmethod
    def tearDownClass(cls):
        cls.http.shutdown()
        cls.http.server_close()
        cls.thread.join()
        cls.patch.stop()
        cls.temp.cleanup()

    def request(self, path, method="GET"):
        connection = HTTPConnection("127.0.0.1", self.http.server_port, timeout=5)
        connection.request(method, path)
        response = connection.getresponse()
        result = response.status, dict(response.getheaders()), response.read()
        connection.close()
        return result

    def test_home_and_headers(self):
        status, headers, body = self.request("/")
        self.assertEqual(status, 200)
        self.assertEqual(body, b"LAN Party")
        self.assertEqual(headers["X-Content-Type-Options"], "nosniff")

    def test_head(self):
        status, _, body = self.request("/", "HEAD")
        self.assertEqual(status, 200)
        self.assertEqual(body, b"")

    def test_second_listener_cannot_share_port(self):
        with self.assertRaises(OSError):
            server.LabHTTPServer(("127.0.0.1", self.http.server_port), server.Handler)

    def test_missing_file(self):
        self.assertEqual(self.request("/missing.jpg")[0], 404)

    def test_directory_listing_disabled(self):
        self.assertEqual(self.request("/empty/")[0], 404)

    def test_json_content(self):
        status, headers, body = self.request("/health.json")
        self.assertEqual(status, 200)
        self.assertIn("application/json", headers["Content-type"])
        self.assertEqual(json.loads(body)["service"], "isp-lab")

    def test_real_request_written_to_log(self):
        self.request("/health.json?check=log")
        records = [json.loads(line) for line in (self.root / "runtime" / "logs" / "access.jsonl").read_text().splitlines()]
        record = next(item for item in records if item["path"] == "/health.json?check=log")
        self.assertEqual(record["status"], 200)
        self.assertEqual(record["method"], "GET")


if __name__ == "__main__":
    unittest.main()
