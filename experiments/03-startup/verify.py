"""Repeat experiment 03 checks with Python stdlib and Windows PowerShell 5.1.

Run from any directory: python <repo>/experiments/03-startup/verify.py
Creates fresh isolated fixtures under lab/runtime/03-startup; no global changes.
The bounded HTTP fixture stops on a timer. It does NOT replace the manual Ctrl+C check.
"""

import argparse
import json
from pathlib import Path
import shutil
import socket
import subprocess
import sys
import tempfile
import time
from urllib.error import URLError
from urllib.request import urlopen

ROOT = Path(__file__).resolve().parents[2]
CASE = Path(__file__).resolve().parent
RUNTIME = ROOT / "lab" / "runtime" / "03-startup"
RESULTS = []


def command(script, *arguments):
    return ["powershell.exe", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(script), *map(str, arguments)]


def record(name, expected, actual, stdout="", stderr="", **details):
    passed = expected == actual
    RESULTS.append(dict(name=name, expected=expected, actual=actual, passed=passed, stdout=stdout, stderr=stderr, **details))
    print(f'{"PASS" if passed else "FAIL"}: {name} (expected {expected!r}, actual {actual!r})', flush=True)


def run(name, script, expected, *arguments, cwd=ROOT):
    cmd = command(script, *arguments)
    process = subprocess.run(cmd, cwd=cwd, capture_output=True, timeout=30)
    record(name, expected, process.returncode, process.stdout.decode("utf-8", errors="replace"), process.stderr.decode("utf-8", errors="replace"), command=cmd, cwd=str(cwd))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--report", type=Path, help="Optional JSON report destination; default: isolated fixture folder")
    args = parser.parse_args()
    RUNTIME.mkdir(parents=True, exist_ok=True)
    work = Path(tempfile.mkdtemp(prefix="recheck ", dir=RUNTIME))
    solution = CASE / "solution.ps1"
    python_args = ("-PythonPath", sys.executable)

    run("Original script reproduces failure with working Python", CASE / "solution.original.ps1", 10, *python_args)
    run("Missing Python", solution, 10, "-PythonPath", work / "not-present.exe")
    run("Missing config", solution, 11, *python_args, "-ConfigPath", work / "not-present.json")
    for name, content in [
        ("Invalid JSON", "{bad-json"),
        ("Invalid host", '{"host":"0.0.0.0","port":18305,"site_root":"site"}'),
        ("Invalid port", '{"host":"127.0.0.1","port":80,"site_root":"site"}'),
        ("Missing site index", '{"host":"127.0.0.1","port":18305,"site_root":"site/missing"}'),
    ]:
        config = work / (name + ".json")
        config.write_text(content, encoding="utf-8")
        run(name, solution, 1, *python_args, "-ConfigPath", config)

    copy_root = work / "checkout with spaces"
    copy_lab = copy_root / "lab"
    (copy_lab / "config").mkdir(parents=True)
    copy_script = copy_root / "experiments" / "03-startup" / "solution.ps1"
    copy_script.parent.mkdir(parents=True)
    shutil.copy2(solution, copy_script)
    shutil.copy2(ROOT / "lab" / "server.py", copy_lab / "server.py")
    (copy_lab / "config" / "server.json").write_text('{"host":"0.0.0.0","port":18305,"site_root":"site"}', encoding="utf-8")
    run("Real server validation in spaced checkout from different CWD", copy_script, 1, *python_args, cwd=ROOT.parent)
    (copy_lab / "server.py").rename(copy_lab / "server_impl.py")
    run("Missing server in isolated copy", copy_script, 11, *python_args)

    old = work / "old-python.cmd"
    old.write_text("@echo off\r\necho 3 9 0\r\n", encoding="ascii")
    run("Synthetic Python 3.9 version response", solution, 10, "-PythonPath", old)

    (copy_lab / "server.py").write_text('import sys\nprint("SYNTHETIC server received:", repr(sys.argv[1:]), flush=True)\nraise SystemExit(23)\n', encoding="utf-8")
    run("Synthetic exit 23 forwarded from spaced checkout", copy_script, 23, *python_args, cwd=ROOT.parent)

    # Actual unchanged server implementation + actual site; a fixture-only wrapper
    # adds a six-second shutdown timer so no background process is left behind.
    shutil.copytree(ROOT / "lab" / "site", copy_lab / "site")
    (copy_lab / "server.py").write_text(
        'import threading\nimport server_impl\n'
        'original_serve = server_impl.LabHTTPServer.serve_forever\n'
        'def bounded_serve(self, *args, **kwargs):\n'
        '    timer = threading.Timer(6, self.shutdown)\n'
        '    timer.daemon = True\n'
        '    timer.start()\n'
        '    try:\n'
        '        return original_serve(self, *args, **kwargs)\n'
        '    finally:\n'
        '        timer.cancel()\n'
        'server_impl.LabHTTPServer.serve_forever = bounded_serve\n'
        'raise SystemExit(server_impl.main())\n', encoding="utf-8")
    with socket.socket() as reserve:
        reserve.bind(("127.0.0.1", 0))
        port = reserve.getsockname()[1]
    config = copy_lab / "config" / "server.json"
    config.write_text(json.dumps(dict(host="127.0.0.1", port=port, site_root="site")), encoding="utf-8-sig")
    cmd = command(copy_script, *python_args)
    process = subprocess.Popen(cmd, cwd=ROOT.parent, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    observed = False
    try:
        for attempt in range(60):
            if process.poll() is not None:
                break
            try:
                with urlopen(f"http://127.0.0.1:{port}/", timeout=.3) as response:
                    observed = response.status == 200 and b"LAN Party" in response.read()
                if observed:
                    break
            except (OSError, URLError):
                time.sleep(.1)
        stdout, stderr = process.communicate(timeout=15)
    except BaseException:
        # A failed check is reported as a failure, never as a successful shutdown.
        # The fixture timer bounds the Python child; terminate only this captured parent.
        process.kill()
        process.wait(timeout=10)
        raise
    record("Real site HTTP 200 in spaced checkout from different CWD", True, observed, stdout.decode("utf-8", errors="replace"), stderr.decode("utf-8", errors="replace"), command=cmd, cwd=str(ROOT.parent), fixture="Actual server_impl.py with timer-controlled serve_forever wrapper; not Ctrl+C")
    record("Timer-bounded server normal exit forwarded", 0, process.returncode)
    try:
        with urlopen(f"http://127.0.0.1:{port}/", timeout=.5):
            closed = False
    except (OSError, URLError):
        closed = True
    record("Fixture HTTP port unavailable after shutdown", True, closed)

    report = args.report or work / "report.json"
    report.parent.mkdir(parents=True, exist_ok=True)
    report.write_text(json.dumps(dict(python=sys.version, fixture_root=str(work), checks=RESULTS, manual_ctrl_c="Not repeated by this runner; see evidence/manual-console.txt"), ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Report: {report}", flush=True)
    print(f"{sum(item['passed'] for item in RESULTS)}/{len(RESULTS)} checks matched expected outcomes.", flush=True)
    return 0 if all(item["passed"] for item in RESULTS) else 1


if __name__ == "__main__":
    raise SystemExit(main())
