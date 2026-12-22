#!/usr/bin/env python3
"""Serves preview/ and rs-hud/ (nothing else from the repository) for the browser preview."""
import functools
import http.server
import pathlib
import posixpath
import sys
import urllib.parse

ROOT = pathlib.Path(__file__).resolve().parent.parent


class Handler(http.server.SimpleHTTPRequestHandler):
    def send_head(self):
        path = posixpath.normpath(urllib.parse.unquote(self.path.split('?', 1)[0].split('#', 1)[0]))
        if path == '/':
            self.send_response(302)
            self.send_header('Location', '/preview/')
            self.send_header('Content-Length', '0')
            self.end_headers()
            return None
        if path.split('/')[1] not in ('preview', 'rs-hud'):
            self.send_error(404)
            return None
        return super().send_head()

    def end_headers(self):
        self.send_header('Cache-Control', 'no-store')
        super().end_headers()


port = int(sys.argv[1]) if len(sys.argv) > 1 else 8000
handler = functools.partial(Handler, directory=str(ROOT))
print(f'Preview: http://localhost:{port}/preview/')
http.server.ThreadingHTTPServer(('0.0.0.0', port), handler).serve_forever()
