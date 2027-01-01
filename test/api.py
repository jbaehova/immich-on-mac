#!/usr/bin/env python3
"""Checks a running immich-on-mac through its API.

usage: api.py <address> <folder of photos that Immich only reads>

It makes the first account if there is none, adds that folder as an external library, scans it, uploads a photo,
searches, and deletes what it uploaded. Every step prints a line; the first failure stops it with exit code 1.

The file names in test/photos are on purpose: macOS stores accented and Hangul letters in a split-apart form, and
putting them back together is one of the few things this project changes in Immich.
"""

import json
import os
import sys
import time
import unicodedata
import urllib.error
import urllib.request
import uuid

BASE = sys.argv[1].rstrip("/") + "/api"
PHOTOS = os.path.abspath(sys.argv[2])
EMAIL = os.environ.get("IMMICH_TEST_EMAIL", "test@example.invalid")
PASSWORD = os.environ.get("IMMICH_TEST_PASSWORD", "immich-on-mac-test-1234")
token = None


def call(method, path, body=None, raw=None, ctype=None):
    data, headers = None, {}
    if raw is not None:
        data, headers["Content-Type"] = raw, ctype
    elif body is not None:
        data, headers["Content-Type"] = json.dumps(body).encode(), "application/json"
    if token:
        headers["Authorization"] = "Bearer " + token
    request = urllib.request.Request(BASE + path, data=data, headers=headers, method=method)
    with urllib.request.urlopen(request, timeout=120) as answer:
        text = answer.read()
    return json.loads(text) if text else {}


def step(what):
    print(f"  {what} ... ", end="", flush=True)


def ok(detail=""):
    print(f"ok {detail}".rstrip())


def fail(why):
    print("FAILED")
    print(f"\n{why}\n", file=sys.stderr)
    sys.exit(1)


def upload(path):
    boundary = "----immich-on-mac-" + uuid.uuid4().hex
    name = os.path.basename(path)
    fields = {
        "deviceAssetId": f"{name}-{os.path.getsize(path)}",
        "deviceId": "immich-on-mac-test",
        "fileCreatedAt": "2027-01-01T00:00:00.000Z",
        "fileModifiedAt": "2027-01-01T00:00:00.000Z",
    }
    parts = []
    for key, value in fields.items():
        parts.append(f'--{boundary}\r\nContent-Disposition: form-data; name="{key}"\r\n\r\n{value}\r\n'.encode())
    parts.append(
        f'--{boundary}\r\nContent-Disposition: form-data; name="assetData"; filename="{name}"\r\n'
        f"Content-Type: image/png\r\n\r\n".encode()
    )
    with open(path, "rb") as photo:
        parts.append(photo.read())
    parts.append(f"\r\n--{boundary}--\r\n".encode())
    return call("POST", "/assets", raw=b"".join(parts), ctype="multipart/form-data; boundary=" + boundary)


print(f"API of {BASE}")

step("the server answers")
for _ in range(60):
    try:
        call("GET", "/server/ping")
        break
    except urllib.error.URLError:
        time.sleep(2)
else:
    fail("no answer from /server/ping")
ok()

step("the first account")
try:
    call("POST", "/auth/admin-sign-up", {"email": EMAIL, "password": PASSWORD, "name": "Test"})
    ok("made")
except urllib.error.HTTPError as error:
    if error.code not in (400, 403):
        fail(f"sign-up answered {error.code}: {error.read().decode()[:300]}")
    ok("was there already")

step("log in")
token = call("POST", "/auth/login", {"email": EMAIL, "password": PASSWORD}).get("accessToken")
if not token:
    fail("no token")
me = call("GET", "/users/me")
ok(me["email"])

step("the settings of this install reached Immich")
fields = {item["key"]: item for item in call("GET", "/admin/config/fields")}
want = {"ffmpeg.transcode": "disabled", "library.scan.cronExpression": "0 * * * *"}
for key, value in want.items():
    item = fields.get(key)
    if item is None:
        fail(f"Immich does not know the setting {key} any more")
    if item["value"] != value:
        fail(f"{key} is {item['value']!r}, expected {value!r}. Is it in config.env?")
    if item["isEditable"]:
        fail(f"{key} is not locked, so the web page could change it behind config.env")
ok("locked, with the names " + ", ".join(fields[k]["envName"] for k in want))

# macOS writes "é" either as one letter or as "e" plus an accent, and Immich only finds the second kind after
# lib/patch.mjs puts it back together. A name in the split-apart form cannot be committed to git on a Mac without
# leaving the working tree dirty, so it is made here and removed at the end.
SPLIT_APART = os.path.join(PHOTOS, "fam\u00edlia", "cafe\u0301.png")
COMPOSED = "caf\u00e9"
step("a file name in the split-apart form")
with open(os.path.join(PHOTOS, "sunset.png"), "rb") as source:
    with open(SPLIT_APART, "wb") as target:
        target.write(source.read())
ok(os.path.basename(SPLIT_APART).encode("unicode_escape").decode())

step("an external library of " + PHOTOS)
library = call("POST", "/libraries", {"ownerId": me["id"], "name": "test", "importPaths": [PHOTOS]})
call("POST", f"/libraries/{library['id']}/scan")


def mine():
    """Only the photos of this folder: another library may be there as well."""
    items = call("POST", "/search/metadata", {"size": 1000})["assets"]["items"]
    return {item["originalFileName"]: item for item in items if item["originalPath"].startswith(PHOTOS + os.sep)}


found = {}
for _ in range(90):
    time.sleep(2)
    found = mine()
    if len(found) >= 4:
        break
else:
    fail(f"the scan found {len(found)} photos of {PHOTOS}, expected 4: {sorted(found)}")
ok(", ".join(sorted(found)))

step("the photos in the subfolder, whose name is not plain ASCII")
deep = [item for item in found.values() if "/família/" in item["originalPath"]]
if len(deep) != 3:
    fail(f"found {len(deep)} photos in the subfolder, expected 3")
for item in deep:
    if item["originalFileName"] != unicodedata.normalize("NFC", os.path.basename(item["originalPath"])):
        fail(f"{item['originalFileName']!r} is not the put-together form of {os.path.basename(item['originalPath'])!r}")
ok()

step("the split-apart name was put back together")
if not any(item["originalFileName"] == COMPOSED + ".png" for item in found.values()):
    fail(
        "the file made as "
        + os.path.basename(SPLIT_APART).encode("unicode_escape").decode()
        + f" is in Immich as {sorted(found)}, not as {COMPOSED}.png: the fix in lib/patch.mjs is not working"
    )
ok()

step("search for it in the put-together form")
hits = call("POST", "/search/metadata", {"originalFileName": COMPOSED, "size": 1000})["assets"]["items"]
if not any(COMPOSED in item["originalFileName"] for item in hits):
    fail("a name that macOS split apart cannot be searched for")
ok(f"{len(hits)} hit(s)")

step("search by name")
hits = call("POST", "/search/metadata", {"originalFileName": "bahía", "size": 1000})["assets"]["items"]
if not any("bahía" in item["originalFileName"] for item in hits):
    fail("a file name with accents cannot be searched")
ok(f"{len(hits)} hit(s)")

step("upload a photo")
sent = upload(os.path.join(PHOTOS, "sunset.png"))
if sent.get("status") not in ("created", "duplicate"):
    fail(f"upload answered {sent}")
asset = call("GET", f"/assets/{sent['id']}")
ok(asset["originalFileName"])

step("the preview that the image library made")
# The image library of Immich is the part that is built on this Mac, so a real preview is the test that matters.
for _ in range(90):
    time.sleep(2)
    request = urllib.request.Request(
        f"{BASE}/assets/{sent['id']}/thumbnail?size=preview", headers={"Authorization": "Bearer " + token}
    )
    try:
        with urllib.request.urlopen(request, timeout=60) as answer:
            preview = answer.read()
        if len(preview) > 500:
            break
    except urllib.error.HTTPError as error:
        if error.code not in (400, 404):
            fail(f"the preview answered {error.code}: {error.read().decode()[:200]}")
else:
    fail("no preview after three minutes: did the image library fail? See logs/server.log")
ok(f"{len(preview)} bytes")

step("delete the uploaded photo")
call("DELETE", "/assets", {"ids": [sent["id"]], "force": True})
for _ in range(30):
    time.sleep(1)
    try:
        call("GET", f"/assets/{sent['id']}")
    except urllib.error.HTTPError as error:
        if error.code == 400:
            break
else:
    fail("the photo is still there after the delete")
ok()

step("the photos that are only read are untouched")
os.remove(SPLIT_APART)
on_disk = sorted(
    os.path.relpath(os.path.join(where, name), PHOTOS)
    for where, _, names in os.walk(PHOTOS)
    for name in names
    if not name.startswith(".")
)
if len(on_disk) != 3:
    fail(f"the folder has {len(on_disk)} files now: {on_disk}")
ok(", ".join(on_disk))

print("API: everything passed")
