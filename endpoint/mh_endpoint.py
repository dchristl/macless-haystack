#!/usr/bin/env python3

import base64
import json
import logging
import os
import ssl
import subprocess
import sys
import time
from collections import OrderedDict
from datetime import datetime,  timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

import requests

import mh_config
from register import apple_cryptography, legacy_anisette, macos_findmy

logger = logging.getLogger()


def get_git_info():
    repository = Path(__file__).resolve().parents[1]
    try:
        commit = subprocess.run(
            ["git", "-C", str(repository), "rev-parse", "--short", "HEAD"],
            capture_output=True,
            check=True,
            text=True,
            timeout=2,
        ).stdout.strip()
        branch = subprocess.run(
            ["git", "-C", str(repository), "branch", "--show-current"],
            capture_output=True,
            check=True,
            text=True,
            timeout=2,
        ).stdout.strip() or "HEAD"
        return commit or "unknown", branch
    except (
        OSError,
        subprocess.CalledProcessError,
        subprocess.TimeoutExpired,
    ) as error:
        logger.warning("Unable to read Git metadata: %s", error)
        return "unknown", "unknown"


def get_authentication_backend():
    adi_auth = os.path.exists(mh_config.getConfigFile())
    legacy_auth = os.path.exists(mh_config.getLegacyConfigFile())
    if adi_auth:
        return "CoreADI (auth_adi.json)"
    if legacy_auth:
        return "Legacy Anisette (auth.json)"
    return "CoreADI registration pending"


def get_status_response():
    authentication_backend = get_authentication_backend()
    git_commit, git_branch = get_git_info()
    adi_mode = authentication_backend.startswith("CoreADI")
    coreadi_path = Path(mh_config.getConfigPath()) / "CoreADI.x86_64"
    coreadi_status = "present" if coreadi_path.is_file() else "missing"
    endpoint_auth = (
        mh_config.getEndpointUser() not in (None, "")
        or mh_config.getEndpointPass() not in (None, "")
    )
    tls = os.path.isfile(mh_config.getCertFile())
    binding_address = mh_config.getBindingAddress() or "0.0.0.0 (all interfaces)"

    lines = [
        "Macless-Haystack endpoint is running.",
        "",
        f"Git commit: {git_commit}",
        f"Git branch: {git_branch}",
        f"Authentication backend: {authentication_backend}",
        f"CoreADI library: {coreadi_status if adi_mode else 'not required (legacy mode)'}",
        "",
        "Settings:",
        f"Binding address: {binding_address}",
        f"Port: {mh_config.getPort()}",
        f"TLS: {'enabled' if tls else 'disabled'}",
        f"Endpoint authentication: {'enabled' if endpoint_auth else 'disabled'}",
        "",
        "API:",
        "GET /  status information",
        "POST / Find My reports",
        "",
        "No credentials or authentication tokens are displayed.",
        "",
    ]
    return "\n".join(lines)


class ServerHandler(BaseHTTPRequestHandler):
    request_timeout = 120

    def setup(self):
        super().setup()
        self.connection.settimeout(self.request_timeout)

    def addCORSHeaders(self):
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, OPTIONS')
        self.send_header("Access-Control-Allow-Headers", "X-Requested-With")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.send_header("Access-Control-Allow-Headers", "Authorization")
        self.send_header("Access-Control-Allow-Private-Network","true")

    def authenticate(self):
        endpoint_user = mh_config.getEndpointUser()
        endpoint_pass = mh_config.getEndpointPass()
        if (endpoint_user is None or endpoint_user == "") and (endpoint_pass is None or endpoint_pass == ""):
            return True

        auth_header = self.headers.get('authorization')
        if auth_header:
            auth_type, auth_encoded = auth_header.split(None, 1)
            if auth_type.lower() == 'basic':
                auth_decoded = base64.b64decode(auth_encoded).decode('utf-8')
                username, password = auth_decoded.split(':', 1)
                if username == endpoint_user and password == endpoint_pass:
                    return True

        return False

    def do_OPTIONS(self):
        self.send_response(200, "ok")
        self.addCORSHeaders()
        self.end_headers()

    def do_GET(self):
        if self.path == "/health":
            response = b"ok\n"
            self.send_response(200)
            self.send_header('Content-type', 'text/plain; charset=utf-8')
            self.send_header('Content-Length', str(len(response)))
            self.end_headers()
            self.wfile.write(response)
            return

        if not self.authenticate():
            self.send_response(401)
            self.addCORSHeaders()
            self.send_header('WWW-Authenticate', 'Basic realm="Auth Realm"')
            self.end_headers()
            return
        self.send_response(200)
        self.addCORSHeaders()
        response = get_status_response()
        self.send_header('Content-type', 'text/plain; charset=utf-8')
        self.send_header('Content-Length', str(len(response.encode('utf-8'))))
        self.end_headers()
        self.wfile.write(response.encode('utf-8'))

    def do_POST(self):
        if not self.authenticate():
            self.send_response(401)
            self.addCORSHeaders()
            self.send_header('WWW-Authenticate', 'Basic realm="Auth Realm"')
            self.end_headers()
            return
        if hasattr(self.headers, 'getheader'):
            content_len = int(self.headers.getheader('content-length', 0))
        else:
            content_len = int(self.headers.get('content-length'))

        post_body = self.rfile.read(content_len)

        logger.debug('Getting with post: ' + str(post_body))
        body = json.loads(post_body)
        if "days" in body:
            days = body['days']
        else:
            days = 7
        logger.debug('Querying for ' + str(days) + ' days')
        unixEpoch = int(datetime.now().strftime('%s'))
        startdate = unixEpoch - (60 * 60 * 24 * days)

        datetime.fromtimestamp(startdate)

        # Date is always 1, because it has no effect
        data = {"search": [
            {"startDate": 1, "ids": list(body['ids'])}]}

        try:
            with requests.post(
                "https://gateway.icloud.com/acsnservice/fetch",
                auth=getAuth(regenerate=False),
                headers=generate_headers(),
                json=data,
                timeout=(10, 60),
            ) as r:
                r.raise_for_status()

            logger.debug('Return from fetch service:')
            logger.debug(r.content.decode())
            result = json.loads(r.content.decode())
            results = result['results']

            newResults = OrderedDict()

            for idx, entry in enumerate(results):
                data = base64.b64decode(entry['payload'])
                timestamp = int.from_bytes(data[0:4], 'big') + 978307200
                if (timestamp > startdate):
                    newResults[timestamp] = entry

            sorted_map = OrderedDict(sorted(newResults.items(), reverse=True))

            result["results"] = list(sorted_map.values())
            self.send_response(200)
            # send response headers
            self.addCORSHeaders()
            self.end_headers()

            # send the body of the response
            responseBody = json.dumps(result)
            self.wfile.write(responseBody.encode())
        except requests.exceptions.Timeout:
            logger.error("Timeout while contacting Apple's Find My service")
            self.send_response(504)
            self.addCORSHeaders()
            self.end_headers()
        except Exception as e:
            logger.error(f"Unknown error occurred {e}", exc_info=True)
            self.send_response(501)
            self.addCORSHeaders()
            self.end_headers()

    def getCurrentTimes(self):
        clientTime = datetime.now(timezone.utc).replace(microsecond=0).isoformat() + 'Z'
        clientTimestamp = int(datetime.now().strftime('%s'))
        return clientTime, time.tzname[1], clientTimestamp


def getAuth(regenerate=False):
    if os.path.exists(mh_config.getConfigFile()) or not os.path.exists(
        mh_config.getLegacyConfigFile()
    ):
        return apple_cryptography.getAuth(regenerate=regenerate)

    with open(mh_config.getLegacyConfigFile(), "r") as stream:
        value = json.load(stream)
    return value["dsid"], value["searchPartyToken"]


def generate_headers():
    if os.path.exists(mh_config.getConfigFile()) or not os.path.exists(
        mh_config.getLegacyConfigFile()
    ):
        return macos_findmy.generate_headers()
    return legacy_anisette.generate_headers()



if __name__ == "__main__":
    adi_auth = os.path.exists(mh_config.getConfigFile())
    legacy_auth = os.path.exists(mh_config.getLegacyConfigFile())
    if adi_auth:
        logging.info("Using macOS CoreADI authentication")
    elif legacy_auth:
        logging.info("Using legacy auth.json with legacy Anisette headers")
    else:
        logging.info("No auth-token found; registering with macOS CoreADI")
        apple_cryptography.registerDevice()

    Handler = ServerHandler

    httpd = ThreadingHTTPServer(
        (mh_config.getBindingAddress(), mh_config.getPort()),
        Handler,
    )
    httpd.timeout = 30
    address = mh_config.getBindingAddress() + ":" + str(mh_config.getPort())
    if os.path.isfile(mh_config.getCertFile()):
        logger.info("Certificate file " + mh_config.getCertFile() +
                    " exists, so using SSL")
        ssl_context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
        ssl_context.load_cert_chain(certfile=mh_config.getCertFile(
        ), keyfile=mh_config.getKeyFile() if os.path.isfile(mh_config.getKeyFile()) else None)

        httpd.socket = ssl_context.wrap_socket(httpd.socket, server_side=True)

        logger.info("serving at " + address + " over HTTPS")
    else:
        logger.info("Certificate file " + mh_config.getCertFile() +
                    " not found, so not using SSL")
        logger.info("serving at " + address + " over HTTP")
    user = mh_config.getEndpointUser()
    passw = mh_config.getEndpointPass()
    if (user is None or user == "") and (passw is None or passw == ""):
        logger.warning("Endpoint is not protected by authentication")
    else:
        logger.info("Endpoint is protected by authentication")
    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        httpd.server_close()
        logger.info('Server stopped')
