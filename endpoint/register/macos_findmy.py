"""Use os-findmy-e's emulated macOS CoreADI for Find My authentication."""

import json
import os
import subprocess
import sys
import time
import logging
from pathlib import Path

from endpoint import mh_config

logger = logging.getLogger(__name__)

MAC_USER_AGENT = "akd/1.0 CFNetwork/1404.0.5 Darwin/22.3.0"
MAC_CLIENT_INFO = (
    "<MacBookPro13,2> <Mac OS X;13.1;22C65> "
    "<com.apple.AuthKit/1 (com.apple.akd/1.0)>"
)
_headers_cache = None
_headers_window = None


def _select_second_factor():
    while True:
        try:
            print(
                "Second factor [trusteddevice/sms] (default: trusteddevice): ",
                end="",
                flush=True,
            )
            value = input().strip().lower()
        except EOFError:
            return "trusteddevice"
        if not value:
            return "trusteddevice"
        if value in {"trusteddevice", "sms"}:
            return value
        print("Please enter 'trusteddevice' or 'sms'.")


def _project_path():
    candidates = [
        Path(__file__).resolve().parents[1] / "external/os-findmy-e",
        Path("/opt/os-findmy-e"),
        Path(__file__).resolve().parents[3] / "os-findmy-e",
    ]
    for candidate in candidates:
        if candidate and (candidate / "tools/machoadi/mac_anisette.py").exists():
            logger.debug("Using os-findmy-e checkout at %s", candidate)
            return candidate
    raise RuntimeError(
        "os-findmy-e was not found in endpoint/external/os-findmy-e or at "
        "/opt/os-findmy-e. The external component is required."
    )


def _state_path():
    return Path(mh_config.getConfigPath()) / "macos-adi"


def _environment():
    environment = os.environ.copy()
    coreadi = Path(mh_config.getConfigPath()) / "CoreADI.x86_64"
    if not coreadi.is_file():
        raise RuntimeError(
            "CoreADI library not found at "
            f"{coreadi}. Place the extracted x86_64 CoreADI library there "
            "to use new CoreADI authentication. See the README section "
            "'Download and extract CoreADI' for instructions."
        )
    environment["COREADI_PATH"] = str(coreadi)
    return environment


def _run(script, *arguments, environment=None):
    command = [sys.executable, str(_project_path() / script), *arguments]
    return subprocess.run(
        command,
        env=environment or _environment(),
        check=True,
        text=True,
    )


def _ensure_provisioned():
    state = _state_path()
    identity = state / "identity.json"
    if identity.exists():
        logger.debug("CoreADI state already provisioned at %s", state)
        return
    logger.info("Provisioning emulated macOS CoreADI state at %s", state)
    state.mkdir(parents=True, exist_ok=True)
    _run(
        "tools/machoadi/mac_anisette.py",
        "provision",
        "--state",
        str(state),
    )


def get_auth(regenerate=False):
    state = _state_path()
    session = Path(str(state) + "-session.json")
    auth_file = Path(mh_config.getConfigFile())
    if auth_file.exists() and not regenerate:
        logger.info("Using existing CoreADI authentication file %s", auth_file)
        with auth_file.open() as stream:
            value = json.load(stream)
        return value["dsid"], value["searchPartyToken"]

    _ensure_provisioned()
    if regenerate or not session.exists():
        logger.info("Starting CoreADI Apple registration")
        if session.exists():
            logger.debug("Removing previous CoreADI session %s", session)
            session.unlink()
        state_dir = Path(str(state) + "-auth")
        state_dir.mkdir(parents=True, exist_ok=True)
        environment = _environment()
        environment["APPLE_ID"] = mh_config.getUser() or ""
        environment["APPLE_PASSWORD"] = mh_config.getPass() or ""
        second_factor = _select_second_factor()
        factor_arguments = (
            ["--sms", "0"] if second_factor == "sms" else []
        )
        _run(
            "tools/machoadi/auth_probe.py",
            "--macadi",
            str(state),
            "--state-dir",
            str(state_dir),
            "--auto-resync",
            "--consistent-user-agent",
            "--client-info",
            MAC_CLIENT_INFO,
            *factor_arguments,
            "--save-session",
            str(session),
            environment=environment,
        )

    logger.debug("Reading CoreADI session %s", session)
    with session.open() as stream:
        value = json.load(stream)
    token = value.get("searchPartyToken")
    if not value.get("dsid") or not token:
        raise RuntimeError(
            "os-findmy-e completed without a searchPartyToken. "
            "The macOS CoreADI machine was not accepted by Apple."
        )
    auth = {"dsid": value["dsid"], "searchPartyToken": token}
    auth_file.parent.mkdir(parents=True, exist_ok=True)
    with auth_file.open("w") as stream:
        json.dump(auth, stream)
    logger.info("Stored CoreADI authentication in %s", auth_file)
    return auth["dsid"], auth["searchPartyToken"]


def generate_headers():
    global _headers_cache, _headers_window
    window = int(time.time()) // 30
    if _headers_cache is None or _headers_window != window:
        _ensure_provisioned()
        logger.debug("Refreshing CoreADI Anisette headers")
        result = subprocess.run(
            [
                sys.executable,
                str(_project_path() / "tools/machoadi/mac_anisette.py"),
                "headers",
                "--state",
                str(_state_path()),
            ],
            env=_environment(),
            check=True,
            capture_output=True,
            text=True,
        )
        _headers_cache = json.loads(result.stdout)
        _headers_cache["X-MMe-Client-Info"] = MAC_CLIENT_INFO
        _headers_window = window
        logger.debug("CoreADI Anisette headers refreshed")
    headers = dict(_headers_cache)
    headers["User-Agent"] = MAC_USER_AGENT
    return headers
