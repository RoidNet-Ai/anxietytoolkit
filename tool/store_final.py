#!/usr/bin/env python3
"""anxietytoolkit store final: images, texts, Data Safety, attach build,
guarded submit both stores, independent read-back. API/CI only.
Modes: audit (read-only) | prepare (upload/replace, no review send) |
submit (prepare + send both for review). Guarded to this app only."""
import csv, hashlib, io, json, os, sys, time
import requests

MODE = sys.argv[1] if len(sys.argv) > 1 else "audit"
AAB = sys.argv[2] if len(sys.argv) > 2 else ""
VERSION_CODE = os.environ.get("VERSION_CODE", "9")
IOS_BUILD = os.environ.get("IOS_BUILD", "9")
PKG = "com.roidnet.anxietytoolkit"
APP = "6848824947"
PRIVACY = "https://roidnet.com/links/app-privacy.html"
TERMS = "https://roidnet.com/links/app-terms.html"
APPLY = MODE in ("prepare", "submit")
SUBMIT = MODE == "submit"
assert MODE in ("audit", "prepare", "submit"), MODE
if SUBMIT:
    assert os.environ.get("CONFIRM") == "SEND_ANXIETYTOOLKIT", "submit guard"

def log(*a): print(*a, flush=True)
def read(path): return open(path, encoding="utf-8").read().strip()

PROMO = {
 "en-US": "Breathing, grounding, thought records, a worry window, a panic log and an exposure ladder. Every practice stays free. 32 free CBT lessons.",
 "ar-SA": "تنفس وتأريض وسجل أفكار وموعد قلق وسجل هلع وسلّم تعرّض. كل تمرين مجاني. 32 درسًا معرفيًا سلوكيًا مجانيًا لنوبة الهلع والقلق.",
}
NOTES = {
 "en-US": read("fastlane/metadata/android/en-US/changelogs/default.txt"),
 "ar": read("fastlane/metadata/android/ar/changelogs/default.txt"),
}

# ---------------- Play ----------------
def play():
    from google.oauth2 import service_account
    from google.auth.transport.requests import AuthorizedSession, Request as GReq
    sa = json.loads(os.environ["PLAY_SA_JSON"])
    creds = service_account.Credentials.from_service_account_info(
        sa, scopes=["https://www.googleapis.com/auth/androidpublisher"])
    s = AuthorizedSession(creds)
    B = f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}"
    UP = f"https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications/{PKG}"

    def readback(tag):
        r = s.post(f"{B}/edits", json={}); eid = r.json()["id"]
        out = {}
        rr = s.get(f"{B}/edits/{eid}/listings")
        out["listings"] = [(l.get("language"), l.get("title"),
                            len(l.get("shortDescription") or ""),
                            len(l.get("fullDescription") or ""))
                           for l in rr.json().get("listings", [])]
        out["images"] = {}
        for loc in ("en-US", "ar"):
            for t in ("icon", "featureGraphic", "phoneScreenshots", "tenInchScreenshots"):
                rr = s.get(f"{B}/edits/{eid}/listings/{loc}/{t}")
                out["images"][loc + "/" + t] = len(rr.json().get("images", [])) if rr.ok else rr.status_code
        rr = s.get(f"{B}/edits/{eid}/tracks")
        out["tracks"] = [(tr.get("track"), rel.get("status"), rel.get("versionCodes"),
                          [(n.get("language"), len(n.get("text") or ""))
                           for n in rel.get("releaseNotes", [])])
                         for tr in rr.json().get("tracks", [])
                         for rel in tr.get("releases", [])]
        rr = s.get(f"{B}/edits/{eid}/bundles")
        out["bundles"] = [b.get("versionCode") for b in rr.json().get("bundles", [])]
        rr = s.get(f"{B}/edits/{eid}/details")
        out["details"] = rr.json() if rr.ok else rr.status_code
        log(tag, json.dumps(out, ensure_ascii=False, default=str))
        s.delete(f"{B}/edits/{eid}")
        return out

    readback("PLAY_BEFORE")
    if not APPLY:
        return
    # Data Safety via official API (write-only; 204 is evidence)
    csv_url = "https://raw.githubusercontent.com/RoidNet-Ai/roidnet-dashboard/main/apps/data-safety/anxietytoolkit.csv"
    r = requests.get(csv_url, timeout=60)
    log("PLAY_DATASAFETY csv fetch", r.status_code, len(r.content))
    if r.ok:
        rows = list(csv.DictReader(io.StringIO(r.text)))
        selected = {row["Response ID (machine readable)"] for row in rows
                    if row["Response value"].strip().lower() == "true"
                    and row["Question ID (machine readable)"].startswith("PSL_DATA_TYPES")}
        blank = [row["Question ID (machine readable)"] for row in rows
                 if "PSL_DATA_USAGE_EPHEMERAL" in row["Question ID (machine readable)"]
                 and any(t in row["Question ID (machine readable)"] for t in selected)
                 and not row["Response value"].strip()]
        log("PLAY_DATASAFETY selected", sorted(selected), "blank_ephemeral", len(blank))
        assert not blank, "blank ephemeral answers"
        creds.refresh(GReq())
        rr = requests.post(f"{B}/dataSafety",
                           headers={"Authorization": f"Bearer {creds.token}",
                                    "Content-Type": "application/json"},
                           json={"safetyLabels": r.text}, timeout=120)
        log("PLAY_DATASAFETY POST", rr.status_code, rr.text[:300])

    r = s.post(f"{B}/edits", json={}); eid = r.json()["id"]
    log("PLAY edit", eid)
    # listings + details
    for loc, folder in (("en-US", "en-US"), ("ar", "ar")):
        base = f"fastlane/metadata/android/{folder}"
        body = {"language": loc, "title": read(f"{base}/title.txt"),
                "shortDescription": read(f"{base}/short_description.txt"),
                "fullDescription": read(f"{base}/full_description.txt")}
        rr = s.put(f"{B}/edits/{eid}/listings/{loc}", json=body)
        log("PLAY listing PUT", loc, rr.status_code, rr.text[:200] if not rr.ok else "")
    rr = s.put(f"{B}/edits/{eid}/details", json={
        "defaultLanguage": "en-US", "contactEmail": "info@roidnet.com",
        "contactPhone": "+905510185488", "contactWebsite": "https://roidnet.com"})
    log("PLAY details PUT", rr.status_code, rr.text[:200] if not rr.ok else "")
    # images: delete then upload
    for loc, folder, apple_loc in (("en-US", "en-US", "en-US"), ("ar", "ar", "ar-SA")):
        base = f"fastlane/metadata/android/{folder}/images"
        sets = {
            "icon": [f"{base}/icon.png"],
            "featureGraphic": [f"{base}/featureGraphic.png"],
            "phoneScreenshots": [f"{base}/phoneScreenshots/{i:02d}.png" for i in range(1, 9)],
            "tenInchScreenshots": [f"fastlane/screenshots/{apple_loc}/ipad13/{i:02d}.png" for i in range(1, 9)],
        }
        for itype, files in sets.items():
            rr = s.delete(f"{B}/edits/{eid}/listings/{loc}/{itype}")
            log("PLAY images DELETE", loc, itype, rr.status_code)
            for path in files:
                data = open(path, "rb").read()
                rr = s.post(f"{UP}/edits/{eid}/listings/{loc}/{itype}?uploadType=media",
                            data=data, headers={"Content-Type": "image/png"}, timeout=300)
                log("PLAY image upload", loc, itype, os.path.basename(path),
                    rr.status_code, rr.text[:200] if not rr.ok else "")
                assert rr.ok, f"play image {loc} {itype} {path}"
    # bundle
    rr = s.get(f"{B}/edits/{eid}/bundles")
    codes = [str(b.get("versionCode")) for b in rr.json().get("bundles", [])]
    log("PLAY bundles before", codes)
    if VERSION_CODE not in codes:
        assert AAB and os.path.exists(AAB), "AAB path required"
        data = open(AAB, "rb").read()
        rr = s.post(f"{UP}/edits/{eid}/bundles?uploadType=media", data=data,
                    headers={"Content-Type": "application/octet-stream"}, timeout=900)
        log("PLAY bundle upload", rr.status_code, rr.text[:300] if not rr.ok else rr.json())
        assert rr.ok, "bundle upload failed"
    # Draft app: only draft releases may be created; the first plain
    # commit sends the draft release + changes for review automatically.
    status = "draft"
    track = {"track": "production", "releases": [{
        "name": "1.1.4", "status": status, "versionCodes": [VERSION_CODE],
        "releaseNotes": [{"language": k, "text": v} for k, v in NOTES.items()]}]}
    rr = s.put(f"{B}/edits/{eid}/tracks/production", json=track)
    log("PLAY track PUT production", status, rr.status_code, rr.text[:300] if not rr.ok else "")
    rr = s.post(f"{B}/edits/{eid}:validate")
    log("PLAY validate", rr.status_code, rr.text[:500] if not rr.ok else "ok")
    if SUBMIT:
        # This app is in automatic-send mode: Play rejects the
        # changesNotSentForReview parameter entirely (400, proven in
        # prepare run 50656525061). A plain commit sends the changes
        # for review automatically, which is the explicit send.
        rr = s.post(f"{B}/edits/{eid}:commit")
        log("PLAY COMMIT plain (automatic send for review)", rr.status_code,
            rr.text[:800] if not rr.ok else "ok")
        if not rr.ok:
            s.delete(f"{B}/edits/{eid}")
            log("PLAY_SUBMIT_BLOCKED edit deleted, nothing sent")
    else:
        # Automatic-send app: committing in prepare would send the
        # changes for review, so prepare is a validated dry run only.
        s.delete(f"{B}/edits/{eid}")
        log("PLAY_PREPARE_DRYRUN edit validated then deleted, nothing sent")
    readback("PLAY_AFTER")

# ---------------- Apple ----------------
def asc():
    import jwt
    API = "https://api.appstoreconnect.apple.com"
    def tok():
        now = int(time.time())
        return jwt.encode({"iss": "b2ce6a35-e81a-49bf-8d70-71266b8ae739",
                           "iat": now, "exp": now + 900, "aud": "appstoreconnect-v1"},
                          os.environ["ASC_KEY_P8"].strip().replace("\\n", "\n"),
                          algorithm="ES256",
                          headers={"kid": "XNCL6YSP92", "typ": "JWT"})
    def call(m, path, body=None, **params):
        for attempt in range(5):
            h = {"Authorization": "Bearer " + tok()}
            if body is not None: h["Content-Type"] = "application/json"
            r = requests.request(m, API + path, headers=h, params=params,
                                 data=None if body is None else json.dumps(body), timeout=180)
            if r.status_code < 500 or attempt == 4:
                break
            log("ASC retry", m, path, r.status_code, attempt)
            time.sleep(15 * (attempt + 1))
        try: d = r.json() if r.content else {}
        except Exception: d = {"raw": r.text[:400]}
        log("ASC", m, path, r.status_code)
        if r.status_code >= 400:
            log("ASC_ERR", json.dumps(d.get("errors") or d)[:4000])
        return r.status_code, d
    def getall(path, **params):
        out, url, first = [], path, True
        while url:
            if first:
                _, d = call("GET", url, **params); first = False
            else:
                rr = requests.get(url, headers={"Authorization": "Bearer " + tok()}, timeout=180)
                d = rr.json() if rr.status_code == 200 else {}
            out += d.get("data", []) if isinstance(d.get("data"), list) else []
            url = (d.get("links") or {}).get("next")
        return out
    def upload_parts(ops, data):
        for op in ops or []:
            headers = {h["name"]: h["value"] for h in op.get("requestHeaders", [])}
            chunk = data[op["offset"]:op["offset"] + op["length"]]
            r = requests.request(op["method"], op["url"], data=chunk, headers=headers, timeout=300)
            log("ASC upload part", r.status_code, len(chunk))
            assert r.status_code < 300, r.text[:300]

    _, d = call("GET", f"/v1/apps/{APP}")
    bundle = d["data"]["attributes"].get("bundleId")
    log("ASC app bundle", bundle)
    assert bundle == PKG
    versions = getall(f"/v1/apps/{APP}/appStoreVersions",
                      **{"filter[platform]": "IOS", "limit": 50})
    ver = versions[0]; VER = ver["id"]; va = ver["attributes"]
    log("ASC version", VER, va.get("versionString"), va.get("appStoreState"),
        va.get("releaseType"), va.get("copyright"))
    vlocs = {l["attributes"].get("locale"): l for l in
             getall(f"/v1/appStoreVersions/{VER}/appStoreVersionLocalizations", limit=50)}

    def readback(tag):
        _, d = call("GET", f"/v1/appStoreVersions/{VER}")
        a = d["data"]["attributes"]
        _, bd = call("GET", f"/v1/appStoreVersions/{VER}/build")
        b = (bd.get("data") or {}).get("attributes") or {}
        log(tag, "version", a.get("versionString"), a.get("appStoreState"),
            "releaseType", a.get("releaseType"), "build", b.get("version"),
            b.get("processingState"))
        for loc, l in sorted(vlocs.items()):
            for st_ in getall(f"/v1/appStoreVersionLocalizations/{l['id']}/appScreenshotSets", limit=50):
                shots = getall(f"/v1/appScreenshotSets/{st_['id']}/appScreenshots", limit=50)
                complete = sum(1 for sh in shots
                               if (sh["attributes"].get("assetDeliveryState") or {}).get("state") == "COMPLETE")
                log(tag, "set", loc, st_["attributes"].get("screenshotDisplayType"),
                    len(shots), "complete", complete)
            pls = getall(f"/v1/appStoreVersionLocalizations/{l['id']}/placements", limit=50)
            log(tag, "placements", loc,
                [(p["attributes"].get("placementType"), p["id"]) for p in pls])
        subs = getall(f"/v1/apps/{APP}/reviewSubmissions", limit=10)
        for sub in subs:
            items = getall(f"/v1/reviewSubmissions/{sub['id']}/items", limit=50)
            log(tag, "submission", sub["id"], sub["attributes"].get("state"),
                "items", len(items))
        iaps = getall(f"/v1/apps/{APP}/inAppPurchasesV2", limit=50)
        log(tag, "iaps", [(x["attributes"].get("productId"), x["attributes"].get("state"))
                          for x in iaps])

    readback("ASC_BEFORE")
    if not APPLY:
        return
    assert va.get("appStoreState") in ("PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED",
                                       "REJECTED", "METADATA_REJECTED", "INVALID_BINARY"), va
    # version fields + promo + review notes
    call("PATCH", f"/v1/appStoreVersions/{VER}", {"data": {
        "type": "appStoreVersions", "id": VER,
        "attributes": {"releaseType": "MANUAL", "copyright": "2026 RoidNet",
                       "usesIdfa": True}}})
    for loc, l in vlocs.items():
        if loc in PROMO:
            call("PATCH", f"/v1/appStoreVersionLocalizations/{l['id']}", {"data": {
                "type": "appStoreVersionLocalizations", "id": l["id"],
                "attributes": {"promotionalText": PROMO[loc]}}})
    notes = read("store/app_review_notes.txt")
    _, rd = call("GET", f"/v1/appStoreVersions/{VER}/appStoreReviewDetail")
    rd_id = (rd.get("data") or {}).get("id")
    if rd_id:
        call("PATCH", f"/v1/appStoreReviewDetails/{rd_id}", {"data": {
            "type": "appStoreReviewDetails", "id": rd_id,
            "attributes": {"notes": notes, "demoAccountRequired": False}}})
    # attach build IOS_BUILD (newest VALID with that version)
    builds = getall("/v1/builds", **{"filter[app]": APP, "limit": 20})
    pick = next((b for b in builds
                 if str(b["attributes"].get("version")) == IOS_BUILD
                 and b["attributes"].get("processingState") == "VALID"), None)
    log("ASC build pick", IOS_BUILD, pick and pick["id"])
    assert pick, f"no VALID build {IOS_BUILD}"
    call("PATCH", f"/v1/appStoreVersions/{VER}/relationships/build", {"data": {
        "type": "builds", "id": pick["id"]}})
    # screenshots: replace every set
    SETS = {"APP_IPHONE_67": "designed", "APP_IPHONE_61": "designed-1179x2556",
            "APP_IPAD_PRO_3GEN_129": "ipad13"}
    for loc, l in sorted(vlocs.items()):
        existing = {st_["attributes"].get("screenshotDisplayType"): st_["id"]
                    for st_ in getall(f"/v1/appStoreVersionLocalizations/{l['id']}/appScreenshotSets", limit=50)}
        for dt, folder in SETS.items():
            if dt in existing:
                set_id = existing[dt]
                for sh in getall(f"/v1/appScreenshotSets/{set_id}/appScreenshots", limit=50):
                    call("DELETE", f"/v1/appScreenshots/{sh['id']}")
            else:
                st, d = call("POST", "/v1/appScreenshotSets", {"data": {
                    "type": "appScreenshotSets",
                    "attributes": {"screenshotDisplayType": dt},
                    "relationships": {"appStoreVersionLocalization": {
                        "data": {"type": "appStoreVersionLocalizations", "id": l["id"]}}}}})
                assert st < 400
                set_id = d["data"]["id"]
            for i in range(1, 11):
                path = f"fastlane/screenshots/{loc}/{folder}/{i:02d}.png"
                raw = open(path, "rb").read()
                st, d = call("POST", "/v1/appScreenshots", {"data": {
                    "type": "appScreenshots",
                    "attributes": {"fileName": os.path.basename(path), "fileSize": len(raw)},
                    "relationships": {"appScreenshotSet": {
                        "data": {"type": "appScreenshotSets", "id": set_id}}}}})
                assert st < 400, path
                shot = d["data"]
                upload_parts(shot["attributes"].get("uploadOperations"), raw)
                call("PATCH", f"/v1/appScreenshots/{shot['id']}", {"data": {
                    "type": "appScreenshots", "id": shot["id"],
                    "attributes": {"uploaded": True,
                                   "sourceFileChecksum": hashlib.md5(raw).hexdigest()}}})
                log("ASC shot", loc, dt, i, shot["id"])
    # header/search: upload fresh library images, replace placements
    _, d = call("GET", f"/v1/apps/{APP}/assetLibrary")
    library_id = (d.get("data") or {}).get("id")
    log("ASC assetLibrary", library_id)
    slots = {"PRODUCT_PAGE_HEADER_ASSET": "header-3840x1646.png",
             "APP_STORE_SEARCH_RESULTS_ASSET": "search-3840x2560.png"}
    stamp = os.environ.get("ART_STAMP", "20261220b")
    for loc, l in sorted(vlocs.items()):
        for ptype, fname in slots.items():
            path = f"fastlane/screenshots/{loc}/designed/{fname}"
            raw = open(path, "rb").read()
            name = f"anxietytoolkit-{loc}-{stamp}-{fname}"
            st, d = call("POST", "/v1/appAssetLibraryImages", {"data": {
                "type": "appAssetLibraryImages",
                "attributes": {"fileName": name, "fileSize": len(raw),
                               "category": "CREATIVE_ASSETS"},
                "relationships": {"assetLibrary": {
                    "data": {"type": "appAssetLibraries", "id": library_id}}}}})
            assert st < 400, name
            image_id = d["data"]["id"]
            upload_parts(d["data"]["attributes"].get("uploadOperations"), raw)
            call("PATCH", f"/v1/appAssetLibraryImages/{image_id}", {"data": {
                "type": "appAssetLibraryImages", "id": image_id,
                "attributes": {"uploaded": True}}})
            for _ in range(24):
                _, dd = call("GET", f"/v1/appAssetLibraryImages/{image_id}")
                state = (dd.get("data") or {}).get("attributes", {}).get("state")
                log("ASC library state", name, state)
                if state in ("PREPARE_FOR_SUBMISSION", "APPROVED", "READY_FOR_REVIEW",
                             "WAITING_FOR_REVIEW", "IN_REVIEW"):
                    break
                assert state not in ("UPLOAD_FAILED", "REJECTED", "INVALID"), state
                time.sleep(10)
            placed = {p["attributes"].get("placementType"): p for p in
                      getall(f"/v1/appStoreVersionLocalizations/{l['id']}/placements", limit=50)}
            if ptype in placed:
                st, _ = call("DELETE", f"/v1/appAssetLibraryPlacements/{placed[ptype]['id']}")
                log("ASC placement delete old", loc, ptype, st)
            st, d = call("POST", "/v1/appAssetLibraryPlacements", {"data": {
                "type": "appAssetLibraryPlacements",
                "attributes": {"placementType": ptype},
                "relationships": {
                    "appStoreVersionLocalization": {
                        "data": {"type": "appStoreVersionLocalizations", "id": l["id"]}},
                    "image": {"data": {"type": "appAssetLibraryImages", "id": image_id}}}}})
            log("ASC placement create", loc, ptype, st, (d.get("data") or {}).get("id"))
            assert st < 400, (loc, ptype)
    if SUBMIT:
        iaps = getall(f"/v1/apps/{APP}/inAppPurchasesV2", limit=50)
        wanted = [x for x in iaps if x["attributes"].get("productId") in
                  (f"{PKG}.pro_lifetime", f"{PKG}.pro_lifetime_offer")]
        log("ASC submit iaps", [(x["attributes"].get("productId"),
                                 x["attributes"].get("state")) for x in wanted])
        assert len(wanted) == 2
        existing = [x for x in getall(f"/v1/apps/{APP}/reviewSubmissions", limit=10)
                    if x["attributes"].get("state") == "READY_FOR_REVIEW"]
        if existing:
            sub_id = existing[0]["id"]
            log("ASC submission reused", sub_id)
        else:
            st, d = call("POST", "/v1/reviewSubmissions", {"data": {
                "type": "reviewSubmissions", "attributes": {"platform": "IOS"},
                "relationships": {"app": {"data": {"type": "apps", "id": APP}}}}})
            assert st < 400, "reviewSubmission create"
            sub_id = d["data"]["id"]
            log("ASC submission created", sub_id)
        st, d = call("POST", "/v1/reviewSubmissionItems", {"data": {
            "type": "reviewSubmissionItems",
            "relationships": {
                "reviewSubmission": {"data": {"type": "reviewSubmissions", "id": sub_id}},
                "appStoreVersion": {"data": {"type": "appStoreVersions", "id": VER}}}}})
        log("ASC item version", st)
        for x in wanted:
            st, d = call("POST", "/v1/reviewSubmissionItems", {"data": {
                "type": "reviewSubmissionItems",
                "relationships": {
                    "reviewSubmission": {"data": {"type": "reviewSubmissions", "id": sub_id}},
                    "inAppPurchase": {"data": {"type": "inAppPurchases", "id": x["id"]}}}}})
            log("ASC item iap", x["attributes"].get("productId"), st)
        st, d = call("PATCH", f"/v1/reviewSubmissions/{sub_id}", {"data": {
            "type": "reviewSubmissions", "id": sub_id,
            "attributes": {"submitted": True}}})
        log("ASC SUBMIT PATCH submitted=true", st,
            json.dumps(d.get("errors") or {})[:900] if st >= 400 else "ok")
        if st >= 400:
            log("ASC_SUBMIT_BLOCKED submission", sub_id)
    # wait screenshots complete
    for attempt in range(18):
        ok = True
        for loc, l in vlocs.items():
            for st_ in getall(f"/v1/appStoreVersionLocalizations/{l['id']}/appScreenshotSets", limit=50):
                shots = getall(f"/v1/appScreenshotSets/{st_['id']}/appScreenshots", limit=50)
                if len(shots) != 10 or any(
                        (sh["attributes"].get("assetDeliveryState") or {}).get("state") != "COMPLETE"
                        for sh in shots):
                    ok = False
        log("ASC sets complete check", ok, attempt)
        if ok: break
        time.sleep(20)
    readback("ASC_AFTER")

log("STORE_FINAL_MODE", MODE, "version_code", VERSION_CODE, "ios_build", IOS_BUILD)
play()
asc()
log("STORE_FINAL_DONE", MODE)
