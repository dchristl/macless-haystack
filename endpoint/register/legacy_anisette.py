"""Legacy Anisette headers for existing auth.json files only."""

import base64
import json
import locale
import uuid
from datetime import datetime, timezone
import logging

import requests

from endpoint import mh_config

logger = logging.getLogger(__name__)

USER_ID = uuid.uuid4()
DEVICE_ID = uuid.uuid4()


def generate_headers():
    logger.debug("Requesting legacy Anisette headers from %s", mh_config.getAnisetteServer())
    with requests.get(mh_config.getAnisetteServer(), timeout=5) as response:
        response.raise_for_status()
        values = response.json()

    logger.debug("Legacy Anisette headers received")
    return {
        "X-Apple-I-MD": values["X-Apple-I-MD"],
        "X-Apple-I-MD-M": values["X-Apple-I-MD-M"],
        "X-Apple-I-Client-Time": (
            datetime.now(timezone.utc).replace(microsecond=0).isoformat() + "Z"
        ),
        "X-Apple-I-TimeZone": str(datetime.now(timezone.utc).astimezone().tzinfo),
        "loc": locale.getdefaultlocale()[0] or "en_US",
        "X-Apple-Locale": locale.getdefaultlocale()[0] or "en_US",
        "X-Apple-I-MD-RINFO": "17106176",
        "X-Apple-I-MD-LU": base64.b64encode(str(USER_ID).upper().encode()).decode(),
        "X-Mme-Device-Id": str(DEVICE_ID).upper(),
        "X-Apple-I-SRL-NO": "0",
    }
