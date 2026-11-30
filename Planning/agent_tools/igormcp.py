"""Minimal stdio MCP client for the Igor Pro MCP server (running under CrossOver).

Usage:
    python igormcp.py list
    python igormcp.py call <tool_name> '<json args>'
"""
import json
import subprocess
import sys
import threading
import queue

CMD = [
    "/Applications/CrossOver.app/Contents/SharedSupport/CrossOver/bin/wine",
    "--bottle", "IgorPro10", "--cx-app",
    r"C:\users\crossover\AppData\Local\Programs\WaveMetrics\Igor Pro MCP Server\igor-mcp-server.exe",
]


def main():
    proc = subprocess.Popen(CMD, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                            stderr=subprocess.DEVNULL, text=True, bufsize=1)
    q: queue.Queue = queue.Queue()

    def reader():
        for line in proc.stdout:
            line = line.strip()
            if line.startswith("{"):
                q.put(json.loads(line))

    threading.Thread(target=reader, daemon=True).start()

    def send(msg):
        proc.stdin.write(json.dumps(msg) + "\n")
        proc.stdin.flush()

    def request(mid, method, params, timeout):
        send({"jsonrpc": "2.0", "id": mid, "method": method, "params": params})
        while True:
            msg = q.get(timeout=timeout)
            if msg.get("id") == mid:
                return msg

    try:
        request(1, "initialize", {"protocolVersion": "2025-06-18", "capabilities": {},
                                  "clientInfo": {"name": "cli-client", "version": "0.1"}}, 60)
        send({"jsonrpc": "2.0", "method": "notifications/initialized"})
        if sys.argv[1] == "list":
            r = request(2, "tools/list", {}, 60)
            for t in r["result"]["tools"]:
                print("==", t["name"])
                print("  ", t.get("description", "")[:400].replace("\n", " "))
                print("   params:", json.dumps(t.get("inputSchema", {}).get("properties", {}))[:400])
        else:
            timeout = float(sys.argv[4]) if len(sys.argv) > 4 else 150
            r = request(2, "tools/call", {"name": sys.argv[2],
                                           "arguments": json.loads(sys.argv[3])}, timeout)
            if "error" in r:
                print("RPC ERROR:", json.dumps(r["error"], indent=1))
            else:
                res = r["result"]
                if res.get("isError"):
                    print("[isError=true]")
                for c in res.get("content", []):
                    if c.get("type") == "text":
                        print(c["text"])
                    else:
                        print(f"<{c.get('type')} content>")
    finally:
        proc.stdin.close()
        try:
            proc.wait(timeout=5)
        except subprocess.TimeoutExpired:
            proc.kill()


if __name__ == "__main__":
    main()
