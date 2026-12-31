#!/usr/bin/env python3
"""Prepare anxietytoolkit for grouped resubmission after the Guideline
3.1.1 rejection, WITHOUT submitting anything and WITHOUT cancelling
the UNRESOLVED_ISSUES submission (Muhammad pastes the Resolution
Center reply first and confirms; only then may anyone resubmit).

Modes:
  audit   - read-only: Apple version/build/submission/availability,
            Apple IAPs + USA prices, Play products + tracks,
            RevenueCat project/products/offerings/entitlement.
  prepare - audit + set releaseType AFTER_APPROVAL, update App Review
            notes from store/app_review_notes.txt, attach the new
            VALID build if Apple allows it while the old submission
            is unresolved, ensure 175/175 availability, then read
            everything back. Never submits, never cancels.
"""
import json
import os
import sys
import time

import jwt
import requests

MODE = sys.argv[1] if len(sys.argv) > 1 else "audit"
APP_ID = "6848824947"
PKG = "com.roidnet.anxietytoolkit"
NEW_BUILD = os.environ.get("NEW_BUILD", "10")
EXPECT = {
    "apple": {"pro_lifetime": "29.99", "pro_lifetime_offer": "19.99"},
    "play": {"pro_lifetime": "29.99", "pro_lifetime_discount": "19.99"},
}
out = {"mode": MODE, "apple": {}, "play": {}, "revenuecat": {}, "applied": []}


def asc_token():
    key = os.environ["ASC_KEY_P8"].strip().replace("\\n", "\n")
    return jwt.encode(
        {"iss": os.environ["ASC_ISSUER_ID"], "iat": int(time.time()),
         "exp": int(time.time()) + 900, "aud": "appstoreconnect-v1"},
        key, algorithm="ES256",
        headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"})


H = {"Authorization": f"Bearer {asc_token()}", "Content-Type": "application/json"}
B = "https://api.appstoreconnect.apple.com"


def asc(method, path, body=None):
    r = requests.request(method, B + path, headers=H, json=body, timeout=60)
    try:
        data = r.json()
    except Exception:
        data = {"raw": r.text[:400]}
    return r.status_code, data


def attrs(d):
    return d.get("attributes", {}) if isinstance(d, dict) else {}


def err(data):
    e = (data.get("errors") or [{}])[0] if isinstance(data, dict) else {}
    return {"code": e.get("code"), "detail": (e.get("detail") or "")[:300]}


def apple_state():
    s, vers = asc("GET", f"/v1/apps/{APP_ID}/appStoreVersions?limit=5")
    vlist = [{"id": v["id"], "version": attrs(v).get("versionString"),
              "state": attrs(v).get("appStoreState"),
              "releaseType": attrs(v).get("releaseType"),
              "copyright": attrs(v).get("copyright")}
             for v in vers.get("data", [])]
    out["apple"]["versions"] = vlist
    cur = vlist[0] if vlist else None
    out["apple"]["current"] = cur
    if cur:
        vid = cur["id"]
        s, b = asc("GET", f"/v1/appStoreVersions/{vid}/build")
        ba = attrs(b.get("data", {}) or {})
        out["apple"]["attachedBuild"] = {
            "status": s, "id": (b.get("data") or {}).get("id"),
            "version": ba.get("version"),
            "processingState": ba.get("processingState")}
        s, rd = asc("GET", f"/v1/appStoreVersions/{vid}/appStoreReviewDetail")
        ra = attrs(rd.get("data", {}) or {})
        notes = ra.get("notes") or ""
        out["apple"]["reviewDetail"] = {
            "status": s, "id": (rd.get("data") or {}).get("id"),
            "notesLen": len(notes),
            "mentionsRestoreButton": "Restore Purchases" in notes,
            "mentionsSettings": "Settings" in notes,
            "contactEmail": ra.get("contactEmail"),
            "demoAccountRequired": ra.get("demoAccountRequired")}
    s, subs = asc("GET", f"/v1/apps/{APP_ID}/reviewSubmissions?limit=5")
    items = []
    for d in subs.get("data", []):
        s2, its = asc("GET", f"/v1/reviewSubmissions/{d['id']}/items?limit=20")
        items.append({"id": d["id"], "state": attrs(d).get("state"),
                      "platform": attrs(d).get("platform"),
                      "submittedDate": attrs(d).get("submittedDate"),
                      "itemsStatus": s2,
                      "itemStates": [attrs(i).get("state")
                                     for i in its.get("data", [])]})
    out["apple"]["reviewSubmissions"] = items
    s, bl = asc("GET", f"/v1/builds?filter[app]={APP_ID}&limit=10&sort=-uploadedDate")
    out["apple"]["builds"] = [
        {"id": d["id"], "version": attrs(d).get("version"),
         "processingState": attrs(d).get("processingState"),
         "usesNonExemptEncryption": attrs(d).get("usesNonExemptEncryption"),
         "uploadedDate": attrs(d).get("uploadedDate")}
        for d in bl.get("data", [])]
    # Availability
    s, av = asc("GET", f"/v2/appAvailabilities/{APP_ID}")
    avid = (av.get("data") or {}).get("id")
    tas, url = [], (f"/v2/appAvailabilities/{avid}/territoryAvailabilities"
                    "?limit=200&include=territory") if avid else None
    while url:
        s2, page = asc("GET", url)
        tas += page.get("data", [])
        nxt = (page.get("links") or {}).get("next")
        url = nxt.replace(B, "") if nxt else None
    out["apple"]["availability"] = {
        "status": s, "id": avid, "territories": len(tas),
        "available": sum(1 for t in tas if attrs(t).get("available"))}
    # IAPs + USA prices
    s, iaps = asc("GET", f"/v1/apps/{APP_ID}/inAppPurchasesV2?limit=50")
    plist = []
    for d in iaps.get("data", []):
        a = attrs(d)
        entry = {"id": d["id"], "productId": a.get("productId"),
                 "name": a.get("name"), "state": a.get("state"),
                 "type": a.get("inAppPurchaseType")}
        s2, sched = asc(
            "GET",
            f"/v2/inAppPurchases/{d['id']}/iapPriceSchedule"
            "?include=manualPrices,automaticPrices,baseTerritory")
        if s2 >= 300:
            s2, sched = asc(
                "GET",
                f"/v1/inAppPurchases/{d['id']}/iapPriceSchedule"
                "?include=manualPrices,automaticPrices,baseTerritory")
        incl = sched.get("included") or []
        prices = [i for i in incl if i["type"] == "inAppPurchasePrices"]
        entry["priceScheduleStatus"] = s2
        entry["priceCount"] = len(prices)
        base_terr = None
        for i in incl:
            if i["type"] == "territories":
                base_terr = i["id"]
        entry["baseTerritory"] = base_terr
        pp_ids = []
        for i in prices:
            rel = i.get("relationships") or {}
            pp = ((rel.get("inAppPurchasePricePoint") or {}).get("data")
                  or {}).get("id")
            if pp:
                pp_ids.append(pp)
        if not pp_ids:
            sched_id = (sched.get("data") or {}).get("id")
            entry["scheduleId"] = sched_id
            if sched_id:
                for kind in ("manualPrices", "automaticPrices"):
                    s5, mp = asc(
                        "GET",
                        f"/v1/inAppPurchasePriceSchedules/{sched_id}/{kind}"
                        "?include=inAppPurchasePricePoint,territory&limit=200")
                    entry[kind + "Status"] = s5
                    for i in mp.get("data", []):
                        rel = i.get("relationships") or {}
                        terr = ((rel.get("territory") or {}).get("data")
                                or {}).get("id")
                        pp = ((rel.get("inAppPurchasePricePoint") or {})
                              .get("data") or {}).get("id")
                        if pp and terr in (None, "USA"):
                            pp_ids.append(pp)
                    for i in mp.get("included", []):
                        if i["type"] == "inAppPurchasePricePoints":
                            entry.setdefault("includedPricePoints", []).append(
                                {"id": i["id"],
                                 "customerPrice": attrs(i).get("customerPrice")})
                    if pp_ids:
                        break
        entry["pricePointIds"] = pp_ids[:5]
        # Match the schedule's price point against USA price points.
        usa = None
        s3, pts = asc(
            "GET",
            f"/v2/inAppPurchases/{d['id']}/pricePoints"
            "?filter[territory]=USA&limit=200")
        entry["usaPricePointsStatus"] = s3
        for pt in pts.get("data", []):
            if pt["id"] in pp_ids:
                usa = attrs(pt).get("customerPrice")
                break
        if usa is None and base_terr == "USA":
            for ip in entry.get("includedPricePoints", []):
                if ip["id"] in pp_ids:
                    usa = ip["customerPrice"]
                    break
        if usa is None and pp_ids:
            # Fallback: read the price point directly.
            for pp in pp_ids:
                s4, ppd = asc("GET", f"/v1/inAppPurchasePricePoints/{pp}")
                if s4 < 300:
                    entry.setdefault("pricePointSample",
                                     attrs(ppd.get("data", {})))
                    break
        entry["usaPrice"] = str(usa) if usa is not None else None
        short = (a.get("productId") or "").replace(PKG + ".", "")
        entry["shortId"] = short
        entry["expectedUsd"] = EXPECT["apple"].get(short)
        entry["priceMatches"] = (
            entry["expectedUsd"] is not None
            and entry["usaPrice"] is not None
            and float(entry["usaPrice"]) == float(entry["expectedUsd"]))
        plist.append(entry)
    out["apple"]["iaps"] = {"status": s, "items": plist}
    return cur


def play_state():
    try:
        from google.auth.transport.requests import Request as GReq
        from google.oauth2 import service_account
        sa = json.loads(os.environ["PLAY_SA_JSON"])
        creds = service_account.Credentials.from_service_account_info(
            sa, scopes=["https://www.googleapis.com/auth/androidpublisher"])
        creds.refresh(GReq())
        ph = {"Authorization": f"Bearer {creds.token}",
              "Content-Type": "application/json"}
        pb = ("https://androidpublisher.googleapis.com/androidpublisher/v3"
              f"/applications/{PKG}")
        r = requests.post(f"{pb}/edits", headers=ph, json={}, timeout=60)
        out["play"]["editInsert"] = r.status_code
        if r.status_code == 200:
            eid = r.json()["id"]
            r = requests.get(f"{pb}/edits/{eid}/tracks", headers=ph, timeout=60)
            tracks = []
            if r.status_code == 200:
                for t in r.json().get("tracks", []):
                    for rel in t.get("releases", []):
                        tracks.append({"track": t.get("track"),
                                       "status": rel.get("status"),
                                       "versionCodes": rel.get("versionCodes"),
                                       "name": rel.get("name")})
            out["play"]["tracks"] = tracks
            requests.delete(f"{pb}/edits/{eid}", headers=ph, timeout=60)
        # One-time products (current API), USD price from purchase options.
        r = requests.get(f"{pb}/oneTimeProducts", headers=ph, timeout=60)
        out["play"]["oneTimeProductsStatus"] = r.status_code
        items = []
        if r.status_code == 200:
            for p in r.json().get("oneTimeProducts", []):
                pid = p.get("productId")
                usd = None
                states = []
                for opt in p.get("purchaseOptions", []):
                    states.append(opt.get("state"))
                    for cfg in opt.get("regionalPricingAndAvailabilityConfigs", []):
                        if cfg.get("regionCode") == "US":
                            price = cfg.get("price") or {}
                            units = int(price.get("units", 0))
                            nanos = int(price.get("nanos", 0))
                            usd = f"{units + nanos / 1e9:.2f}"
                items.append({"productId": pid, "states": states,
                              "usaPrice": usd,
                              "expectedUsd": EXPECT["play"].get(pid),
                              "priceMatches": bool(
                                  usd and EXPECT["play"].get(pid)
                                  and float(usd) == float(EXPECT["play"][pid]))})
        else:
            out["play"]["oneTimeProductsError"] = r.text[:300]
            r2 = requests.get(f"{pb}/inappproducts", headers=ph, timeout=60)
            out["play"]["inappproductsStatus"] = r2.status_code
            if r2.status_code == 200:
                for p in r2.json().get("inappproduct", []):
                    us = ((p.get("prices") or {}).get("US") or {})
                    micros = us.get("priceMicros")
                    usd = f"{int(micros) / 1e6:.2f}" if micros else None
                    pid = p.get("sku")
                    items.append({"productId": pid, "status": p.get("status"),
                                  "usaPrice": usd,
                                  "expectedUsd": EXPECT["play"].get(pid),
                                  "priceMatches": bool(
                                      usd and EXPECT["play"].get(pid)
                                      and float(usd) == float(EXPECT["play"][pid]))})
        out["play"]["products"] = items
    except Exception as e:  # noqa: BLE001
        out["play"]["error"] = f"{type(e).__name__}: {e}"


def revenuecat_state():
    key = os.environ.get("REVENUECAT_DEV_KEY", "").strip()
    if not key:
        out["revenuecat"]["error"] = "REVENUECAT_DEV_KEY not present in CI"
        return
    rh = {"Authorization": f"Bearer {key}", "Content-Type": "application/json"}
    rb = "https://api.revenuecat.com/v2"
    r = requests.get(f"{rb}/projects?limit=100", headers=rh, timeout=60)
    out["revenuecat"]["projectsStatus"] = r.status_code
    if r.status_code != 200:
        out["revenuecat"]["error"] = r.text[:300]
        return
    projects = r.json().get("items", [])
    proj = next((p for p in projects
                 if "anxiety" in (p.get("name") or "").lower()), None)
    out["revenuecat"]["project"] = (
        {"id": proj.get("id"), "name": proj.get("name")} if proj else None)
    if not proj:
        out["revenuecat"]["projectNames"] = [p.get("name") for p in projects]
        return
    pid = proj["id"]
    for name in ("products", "entitlements", "offerings", "apps"):
        r = requests.get(f"{rb}/projects/{pid}/{name}?limit=100",
                         headers=rh, timeout=60)
        entry = {"status": r.status_code}
        if r.status_code == 200:
            entry["items"] = [
                {k: i.get(k) for k in
                 ("id", "store_identifier", "display_name", "lookup_key",
                  "type", "app_id") if i.get(k) is not None}
                for i in r.json().get("items", [])]
        else:
            entry["error"] = r.text[:200]
        out["revenuecat"][name] = entry
    # Packages inside each offering (linking proof).
    pkgs = {}
    for off in (out["revenuecat"].get("offerings", {}).get("items") or []):
        r = requests.get(
            f"{rb}/projects/{pid}/offerings/{off['id']}/packages?limit=100",
            headers=rh, timeout=60)
        if r.status_code == 200:
            entries = []
            for i in r.json().get("items", []):
                detail = None
                probes = {}
                for label, url in (
                    ("packageProducts",
                     f"{rb}/projects/{pid}/packages/{i['id']}/products"),
                    ("offeringExpand",
                     f"{rb}/projects/{pid}/offerings/{off['id']}"
                     "?expand=packages.product"),
                    ("packagesExpand",
                     f"{rb}/projects/{pid}/offerings/{off['id']}/packages"
                     "?expand=product"),
                ):
                    r2 = requests.get(url, headers=rh, timeout=60)
                    probes[label] = r2.status_code
                    if r2.status_code == 200 and detail is None:
                        detail = {label: r2.json()}
                entries.append({"lookup_key": i.get("lookup_key"),
                                "id": i.get("id"),
                                "probes": probes,
                                "detail": detail})
            pkgs[off.get("lookup_key")] = entries
    out["revenuecat"]["offeringPackages"] = pkgs
    # Entitlement -> products linking proof.
    ent = (out["revenuecat"].get("entitlements", {}).get("items") or [{}])[0]
    if ent.get("id"):
        r = requests.get(
            f"{rb}/projects/{pid}/entitlements/{ent['id']}/products",
            headers=rh, timeout=60)
        entry = {"status": r.status_code}
        if r.status_code == 200:
            entry["storeIdentifiers"] = [
                (i.get("product") or i).get("store_identifier")
                for i in r.json().get("items", [])]
        out["revenuecat"]["entitlementProducts"] = entry


cur = apple_state()
play_state()
revenuecat_state()

if MODE == "prepare" and cur:
    vid = cur["id"]
    # 1) Automatic release after approval, never MANUAL.
    if cur.get("releaseType") != "AFTER_APPROVAL":
        s, r = asc("PATCH", f"/v1/appStoreVersions/{vid}",
                   {"data": {"type": "appStoreVersions", "id": vid,
                             "attributes": {"releaseType": "AFTER_APPROVAL"}}})
        out["applied"].append({"releaseTypeAfterApproval": s,
                                "was": cur.get("releaseType"),
                                "error": err(r) if s >= 300 else None})
    else:
        out["applied"].append({"releaseTypeAfterApproval": "already"})
    # 2) Review notes from the repo (notes only; contact preserved).
    notes = open("store/app_review_notes.txt", encoding="utf-8").read().strip()
    rd = out["apple"].get("reviewDetail", {})
    if rd.get("id"):
        s, r = asc("PATCH", f"/v1/appStoreReviewDetails/{rd['id']}",
                   {"data": {"type": "appStoreReviewDetails", "id": rd["id"],
                             "attributes": {"notes": notes}}})
        out["applied"].append({"reviewNotes": s, "len": len(notes),
                                "error": err(r) if s >= 300 else None})
    # 3) Attach the new VALID build if Apple allows it now. While the
    #    old submission is UNRESOLVED_ISSUES this may 409; that is
    #    recorded, not forced by cancelling (reply comes first).
    new_build = next((b for b in out["apple"]["builds"]
                      if b["version"] == NEW_BUILD
                      and b["processingState"] == "VALID"), None)
    attached = out["apple"].get("attachedBuild", {})
    if new_build and attached.get("version") != NEW_BUILD:
        if new_build.get("usesNonExemptEncryption") is None:
            s, r = asc("PATCH", f"/v1/builds/{new_build['id']}",
                       {"data": {"type": "builds", "id": new_build["id"],
                                 "attributes": {
                                     "usesNonExemptEncryption": False}}})
            out["applied"].append({"buildEncryptionFalse": s,
                                    "error": err(r) if s >= 300 else None})
        s, r = asc("PATCH", f"/v1/appStoreVersions/{vid}/relationships/build",
                   {"data": {"type": "builds", "id": new_build["id"]}})
        out["applied"].append({"attachBuild": NEW_BUILD, "status": s,
                                "error": err(r) if s >= 300 else None})
    elif new_build:
        out["applied"].append({"attachBuild": NEW_BUILD, "status": "already"})
    else:
        out["applied"].append({"attachBuild": NEW_BUILD,
                                "status": "build not VALID yet"})
    # 4) Availability 175/175 (only writes when short).
    av = out["apple"]["availability"]
    if av.get("available", 0) < 175:
        s, terr = asc("GET", "/v1/territories?limit=200")
        territories = terr.get("data", [])
        included, rels = [], []
        for i, tt in enumerate(territories):
            k = "${ta%d}" % i
            rels.append({"type": "territoryAvailabilities", "id": k})
            included.append({
                "type": "territoryAvailabilities", "id": k,
                "attributes": {"available": True, "preOrderEnabled": False},
                "relationships": {"territory": {
                    "data": {"type": "territories", "id": tt["id"]}}}})
        s, r = asc("POST", "/v2/appAvailabilities",
                   {"data": {"type": "appAvailabilities",
                             "attributes": {"availableInNewTerritories": True},
                             "relationships": {
                                 "app": {"data": {"type": "apps", "id": APP_ID}},
                                 "territoryAvailabilities": {"data": rels}}},
                    "included": included})
        out["applied"].append({"availabilityAll": s,
                                "error": err(r) if s >= 300 else None})
    else:
        out["applied"].append({"availabilityAll": "already 175/175"})
    # Independent read-back.
    out["readback"] = {}
    keep = out["apple"]
    out["apple"] = {}
    apple_state()
    out["readback"]["apple"] = out["apple"]
    out["apple"] = keep

print(json.dumps(out, ensure_ascii=False, indent=1))
cur2 = (out.get("readback", {}).get("apple", {}).get("current")
        or out["apple"].get("current") or {})
att = (out.get("readback", {}).get("apple", {}).get("attachedBuild")
       or out["apple"].get("attachedBuild") or {})
print("PREPARE_RESULT mode=%s version=%s state=%s releaseType=%s "
      "attachedBuild=%s availability=%s/%s submitted=NO cancelled=NO" % (
          MODE, cur2.get("version"), cur2.get("state"),
          cur2.get("releaseType"), att.get("version"),
          out["apple"]["availability"].get("available"),
          out["apple"]["availability"].get("territories")))
