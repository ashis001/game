# Dev server with caching disabled, so edited ES modules always reload.
import functools, http.server, os, sys

class NoCache(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header('Cache-Control', 'no-store')
        super().end_headers()

http.server.ThreadingHTTPServer.request_queue_size = 256   # the default of 5 drops files when a page loads many at once
port = int(sys.argv[1]) if len(sys.argv) > 1 else 8770
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
http.server.ThreadingHTTPServer(('127.0.0.1', port), functools.partial(NoCache, directory=root)).serve_forever()
