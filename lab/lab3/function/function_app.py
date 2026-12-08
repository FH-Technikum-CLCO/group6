import json
import logging
import os
import time
import urllib.error
import urllib.request
from datetime import datetime, timezone

import azure.functions as func
from azure.storage.blob import BlobServiceClient, ContentSettings

app = func.FunctionApp()


def check(url: str):
    """Call a URL once and return (HTTP status code, duration in ms). Code 0 = not reachable."""
    start = time.time()
    try:
        request = urllib.request.Request(url, headers={"User-Agent": "group6-status-checker"})
        with urllib.request.urlopen(request, timeout=10) as response:
            code = response.status
    except urllib.error.HTTPError as error:
        code = error.code
    except Exception:
        code = 0
    return code, int((time.time() - start) * 1000)


# Runs every minute (NCRONTAB: second minute hour day month weekday).
@app.timer_trigger(schedule="0 */1 * * * *", arg_name="timer", run_on_startup=True)
def check_sites(timer: func.TimerRequest) -> None:
    targets = json.loads(os.environ["CHECK_TARGETS"])
    results = []

    for target in targets:
        code, ms = check(target["url"])
        up = 200 <= code < 400
        status = "UP" if up else "DOWN"
        # Fixed log format: the Log Analytics query and the alert rely on it.
        logging.info("CHECK name=%s status=%s code=%s ms=%s", target["name"], status, code, ms)
        results.append({"name": target["name"], "url": target["url"], "status": status, "code": code, "ms": ms})

    payload = {"checked_at": datetime.now(timezone.utc).isoformat(), "results": results}

    # The status page (static website) reads this file from the $web container.
    client = BlobServiceClient.from_connection_string(os.environ["AzureWebJobsStorage"])
    client.get_blob_client("$web", "status.json").upload_blob(
        json.dumps(payload),
        overwrite=True,
        content_settings=ContentSettings(content_type="application/json", cache_control="no-cache"),
    )
