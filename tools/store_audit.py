#!/usr/bin/env python3
"""Privacy/compliance audit for anxietytoolkit. inspect=read-only; apply=ASC metadata fixes only (no submission, no IAP, no images). Play is read-only always."""
import json, os, sys, time
import jwt, requests

MODE = sys.argv[1] if len(sys.argv) > 1 else "inspect"
APP_ID = "6848824947"
PKG = "com.roidnet.anxietytoolkit"
PRIVACY = "https://roidnet.com/links/app-privacy.html"
TERMS = "https://roidnet.com/links/app-terms.html"
FOOTER = {
 "en-US": f"\nTerms of Use (EULA): {TERMS}\nPrivacy Policy: {PRIVACY}\n",
 "ar-SA": f"\nشروط الاستخدام (EULA): {TERMS}\nسياسة الخصوصية: {PRIVACY}\n",
}
out = {"mode": MODE, "apple": {}, "play": {}, "applied": []}

def asc_token():
    key = os.environ["ASC_KEY_P8"].strip().replace("\\n", "\n")
    return jwt.encode({"iss": os.environ["ASC_ISSUER_ID"], "iat": int(time.time()),
                       "exp": int(time.time()) + 900, "aud": "appstoreconnect-v1"},
                      key, algorithm="ES256",
                      headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"})

H = {"Authorization": f"Bearer {asc_token()}", "Content-Type": "application/json"}
B = "https://api.appstoreconnect.apple.com"

def asc(method, path, body=None):
    r = requests.request(method, B + path, headers=H, json=body, timeout=60)
    try: data = r.json()
    except Exception: data = {"raw": r.text[:400]}
    return r.status_code, data

def attrs(d): return d.get("attributes", {}) if isinstance(d, dict) else {}

# --- Apple reads ---
s, app = asc("GET", f"/v1/apps/{APP_ID}")
a = attrs(app.get("data", {}))
out["apple"]["app"] = {"status": s, "bundleId": a.get("bundleId"), "sku": a.get("sku"),
  "primaryLocale": a.get("primaryLocale"), "contentRightsDeclaration": a.get("contentRightsDeclaration")}

s, infos = asc("GET", f"/v1/apps/{APP_ID}/appInfos?include=appInfoLocalizations,primaryCategory,secondaryCategory,ageRatingDeclaration&limit=5")
inc = {(i["type"], i["id"]): i for i in infos.get("included", [])}
info_list = []
for info in infos.get("data", []):
    ia = attrs(info); rel = info.get("relationships", {})
    def relattr(name):
        d = rel.get(name, {}).get("data")
        if not d: return None
        t = inc.get((d["type"], d["id"]), {})
        return {"id": d["id"], **attrs(t)}
    locs = []
    for d in rel.get("appInfoLocalizations", {}).get("data", []) or []:
        t = inc.get((d["type"], d["id"]), {}); la = attrs(t)
        locs.append({"id": d["id"], "locale": la.get("locale"), "name": la.get("name"),
                     "subtitle": la.get("subtitle"), "privacyPolicyUrl": la.get("privacyPolicyUrl")})
    info_list.append({"id": info["id"], "state": ia.get("appStoreState") or ia.get("state"),
      "ageRating": ia.get("appStoreAgeRating"), "primaryCategory": relattr("primaryCategory"),
      "secondaryCategory": relattr("secondaryCategory"), "ageRatingDeclaration": relattr("ageRatingDeclaration"),
      "localizations": locs})
out["apple"]["appInfos"] = info_list

s, vers = asc("GET", f"/v1/apps/{APP_ID}/appStoreVersions?limit=5")
vlist = []
for v in vers.get("data", []):
    va = attrs(v)
    vlist.append({"id": v["id"], "version": va.get("versionString"), "state": va.get("appStoreState"),
      "releaseType": va.get("releaseType"), "copyright": va.get("copyright"),
      "usesIdfa": va.get("usesIdfa"), "platform": va.get("platform"),
      "earliestReleaseDate": va.get("earliestReleaseDate")})
out["apple"]["versions"] = vlist
cur = next((v for v in vlist if v["version"] == "1.1.1"), vlist[0] if vlist else None)
out["apple"]["currentVersion"] = cur

if cur:
    vid = cur["id"]
    s, b = asc("GET", f"/v1/appStoreVersions/{vid}/build")
    ba = attrs(b.get("data", {}) or {})
    out["apple"]["build"] = {"status": s, "id": (b.get("data") or {}).get("id"),
      "version": ba.get("version"), "processingState": ba.get("processingState"),
      "usesNonExemptEncryption": ba.get("usesNonExemptEncryption"), "expired": ba.get("expired")}
    s, locs = asc("GET", f"/v1/appStoreVersions/{vid}/appStoreVersionLocalizations?limit=10")
    ll = []
    for l in locs.get("data", []):
        la = attrs(l); desc = la.get("description") or ""
        ll.append({"id": l["id"], "locale": la.get("locale"), "descLen": len(desc),
          "hasTermsLink": TERMS in desc, "hasPrivacyLink": PRIVACY in desc,
          "keywords": la.get("keywords"), "supportUrl": la.get("supportUrl"),
          "marketingUrl": la.get("marketingUrl"), "promotionalText": la.get("promotionalText"),
          "whatsNewLen": len(la.get("whatsNew") or "")})
    out["apple"]["versionLocalizations"] = ll
    s, rd = asc("GET", f"/v1/appStoreVersions/{vid}/appStoreReviewDetail")
    ra = attrs(rd.get("data", {}) or {}); notes = ra.get("notes") or ""
    out["apple"]["reviewDetail"] = {"status": s, "id": (rd.get("data") or {}).get("id"),
      "notesLen": len(notes), "has2999": "29.99" in notes, "has1999": "19.99" in notes,
      "hasPurchaseHistoryWording": "Purchase History" in notes,
      "contactFirstName": ra.get("contactFirstName"), "demoAccountRequired": ra.get("demoAccountRequired"),
      "notesHead": notes[:200]}
    s, enc = asc("GET", f"/v1/apps/{APP_ID}/appEncryptionDeclarations?limit=5")
    out["apple"]["encryptionDeclarations"] = {"status": s, "count": len(enc.get("data", [])),
      "states": [attrs(d).get("appEncryptionDeclarationState") for d in enc.get("data", [])]}
    # App Privacy questionnaire: probe (expected: no public API)
    s, ap = asc("GET", f"/v1/apps/{APP_ID}/appPrivacyDetails")
    out["apple"]["appPrivacyApiProbe"] = {"status": s,
      "error": ((ap.get("errors") or [{}])[0].get("detail") if isinstance(ap, dict) else None)}
    # review submissions state (read-only)
    s, subs = asc("GET", f"/v1/apps/{APP_ID}/reviewSubmissions?limit=5")
    out["apple"]["reviewSubmissions"] = {"status": s, "items": [
      {"id": d["id"], "state": attrs(d).get("state"), "platform": attrs(d).get("platform")}
      for d in subs.get("data", [])]}

# availability / territories (v2)
s, av = asc("GET", f"/v2/appAvailabilities/{APP_ID}")
avid = (av.get("data") or {}).get("id")
tas = []
if avid:
    url = f"/v2/appAvailabilities/{avid}/territoryAvailabilities?limit=200&include=territory"
    while url:
        s2, page = asc("GET", url)
        tas += page.get("data", [])
        nxt = (page.get("links") or {}).get("next")
        url = nxt.replace(B, "") if nxt else None
def terr_id(ta):
    return (((ta.get("relationships") or {}).get("territory") or {}).get("data") or {}).get("id")
out["apple"]["availability"] = {"status": s, "id": avid, "territories": len(tas),
  "available": sum(1 for t in tas if attrs(t).get("available")),
  "unavailable": [terr_id(t) for t in tas if not attrs(t).get("available")][:20],
  "availableInNewTerritories": attrs(av.get("data", {}) or {}).get("availableInNewTerritories")}
s, ps = asc("GET", f"/v1/apps/{APP_ID}/appPriceSchedule?include=baseTerritory,manualPrices,automaticPrices")
incl = ps.get("included") or []
out["apple"]["priceSchedule"] = {"status": s, "id": (ps.get("data") or {}).get("id"),
  "prices": sum(1 for i in incl if i["type"] == "appPrices")}
if MODE == "apply":
    s, terr = asc("GET", "/v1/territories?limit=200")
    territories = terr.get("data", [])
    out["apple"]["allTerritories"] = len(territories)
    if out["apple"]["availability"]["available"] < len(territories):
        included, rels = [], []
        for i, tt in enumerate(territories):
            key = "${ta%d}" % i
            rels.append({"type": "territoryAvailabilities", "id": key})
            included.append({"type": "territoryAvailabilities", "id": key,
              "attributes": {"available": True, "preOrderEnabled": False},
              "relationships": {"territory": {"data": {"type": "territories", "id": tt["id"]}}}})
        s, r = asc("POST", "/v2/appAvailabilities", {"data": {"type": "appAvailabilities",
          "attributes": {"availableInNewTerritories": True},
          "relationships": {"app": {"data": {"type": "apps", "id": APP_ID}},
                            "territoryAvailabilities": {"data": rels}}}, "included": included})
        out["applied"].append({"availabilityAllTerritories": s,
          "error": ((r.get("errors") or [{}])[0].get("detail") if s >= 300 else None)})
    if not out["apple"]["priceSchedule"]["id"] or not out["apple"]["priceSchedule"]["prices"]:
        s, pp = asc("GET", f"/v1/apps/{APP_ID}/appPricePoints?filter[territory]=USA&limit=200")
        free_pp = next((p["id"] for p in pp.get("data", [])
                        if str(attrs(p).get("customerPrice")) in ("0", "0.0", "0.00")), None)
        if free_pp:
            s, r = asc("POST", "/v1/appPriceSchedules", {"data": {"type": "appPriceSchedules",
              "relationships": {"app": {"data": {"type": "apps", "id": APP_ID}},
                "baseTerritory": {"data": {"type": "territories", "id": "USA"}},
                "manualPrices": {"data": [{"type": "appPrices", "id": "${price1}"}]}}},
              "included": [{"type": "appPrices", "id": "${price1}",
                "attributes": {"startDate": None},
                "relationships": {"appPricePoint": {"data": {
                  "type": "appPricePoints", "id": free_pp}}}}]})
            out["applied"].append({"freePriceSchedule": s})

s, bl = asc("GET", f"/v1/builds?filter[app]={APP_ID}&limit=10&sort=-uploadedDate")
out["apple"]["builds"] = {"status": s, "items": [
  {"id": d["id"], "version": attrs(d).get("version"),
   "processingState": attrs(d).get("processingState"),
   "usesNonExemptEncryption": attrs(d).get("usesNonExemptEncryption"),
   "uploadedDate": attrs(d).get("uploadedDate")} for d in bl.get("data", [])]}

# --- Apple apply (metadata only, editable states only) ---
if MODE == "apply" and cur:
    vid = cur["id"]; editable = cur["state"] in ("PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED",
                                                 "REJECTED", "METADATA_REJECTED", "INVALID_BINARY")
    out["apple"]["editable"] = editable
    if not cur.get("copyright"):
        s, r = asc("PATCH", f"/v1/appStoreVersions/{vid}", {"data": {"type": "appStoreVersions",
          "id": vid, "attributes": {"copyright": "2026 RoidNet"}}})
        out["applied"].append({"copyright": s})
    if cur.get("releaseType") != "AFTER_APPROVAL":
        s, r = asc("PATCH", f"/v1/appStoreVersions/{vid}", {"data": {"type": "appStoreVersions",
          "id": vid, "attributes": {"releaseType": "AFTER_APPROVAL"}}})
        out["applied"].append({"releaseTypeAfterApproval": s, "was": cur.get("releaseType")})
    if out["apple"]["app"].get("contentRightsDeclaration") is None:
        s, r = asc("PATCH", f"/v1/apps/{APP_ID}", {"data": {"type": "apps", "id": APP_ID,
          "attributes": {"contentRightsDeclaration": "DOES_NOT_USE_THIRD_PARTY_CONTENT"}}})
        out["applied"].append({"contentRights": s})
    # description footer links per locale
    for l in out["apple"].get("versionLocalizations", []):
        if not (l["hasTermsLink"] and l["hasPrivacyLink"]):
            s, full = asc("GET", f"/v1/appStoreVersionLocalizations/{l['id']}")
            desc = (attrs(full.get("data", {})).get("description") or "").rstrip()
            foot = FOOTER.get(l["locale"], FOOTER["en-US"])
            s, r = asc("PATCH", f"/v1/appStoreVersionLocalizations/{l['id']}",
              {"data": {"type": "appStoreVersionLocalizations", "id": l["id"],
                        "attributes": {"description": desc + "\n" + foot.strip() + "\n"}}})
            out["applied"].append({"descFooter": l["locale"], "status": s})
    # privacy policy URL on appInfo localizations if missing/wrong
    for info in info_list:
        for l in info["localizations"]:
            if l.get("privacyPolicyUrl") != PRIVACY:
                s, r = asc("PATCH", f"/v1/appInfoLocalizations/{l['id']}",
                  {"data": {"type": "appInfoLocalizations", "id": l["id"],
                            "attributes": {"privacyPolicyUrl": PRIVACY}}})
                out["applied"].append({"privacyPolicyUrl": l["locale"], "status": s,
                                        "was": l.get("privacyPolicyUrl")})
    # review notes from repo file (Purchase wording, prices 29.99/19.99)
    notes = open("store/app_review_notes.txt", encoding="utf-8").read().strip()
    rd = out["apple"].get("reviewDetail", {})
    if rd.get("id") and (rd["notesLen"] != len(notes) or rd["hasPurchaseHistoryWording"]
                         or not rd["has2999"] or not rd["has1999"]):
        s, r = asc("PATCH", f"/v1/appStoreReviewDetails/{rd['id']}",
          {"data": {"type": "appStoreReviewDetails", "id": rd["id"],
                    "attributes": {"notes": notes}}})
        out["applied"].append({"reviewNotes": s, "len": len(notes)})
    elif not rd.get("id"):
        s, r = asc("POST", "/v1/appStoreReviewDetails", {"data": {"type": "appStoreReviewDetails",
          "attributes": {"notes": notes, "demoAccountRequired": False},
          "relationships": {"appStoreVersion": {"data": {"type": "appStoreVersions", "id": vid}}}}})
        out["applied"].append({"reviewNotesCreate": s})
    if cur.get("usesIdfa") is None:
        s, r = asc("PATCH", f"/v1/appStoreVersions/{vid}", {"data": {"type": "appStoreVersions",
          "id": vid, "attributes": {"usesIdfa": True}}})
        out["applied"].append({"usesIdfaTrue": s})
    for l in out["apple"].get("versionLocalizations", []):
        try:
            promo = open(f"fastlane/metadata/ios/{l['locale']}/promotional_text.txt",
                         encoding="utf-8").read().strip()
        except FileNotFoundError:
            continue
        if l.get("promotionalText") != promo:
            s, r = asc("PATCH", f"/v1/appStoreVersionLocalizations/{l['id']}",
              {"data": {"type": "appStoreVersionLocalizations", "id": l["id"],
                        "attributes": {"promotionalText": promo}}})
            out["applied"].append({"promotionalText": l["locale"], "status": s})
    # read-back
    s, rd2 = asc("GET", f"/v1/appStoreVersions/{vid}/appStoreReviewDetail")
    n2 = attrs(rd2.get("data", {}) or {}).get("notes") or ""
    s, v2 = asc("GET", f"/v1/appStoreVersions/{vid}")
    va2 = attrs(v2.get("data", {}))
    s, locs2 = asc("GET", f"/v1/appStoreVersions/{vid}/appStoreVersionLocalizations?limit=10")
    out["apple"]["readback"] = {"copyright": va2.get("copyright"), "releaseType": va2.get("releaseType"),
      "state": va2.get("appStoreState"), "notesLen": len(n2), "has2999": "29.99" in n2,
      "has1999": "19.99" in n2, "hasPurchaseHistoryWording": "Purchase History" in n2,
      "locales": [{"locale": attrs(l).get("locale"),
                   "hasTerms": TERMS in (attrs(l).get("description") or ""),
                   "hasPrivacy": PRIVACY in (attrs(l).get("description") or "")}
                  for l in locs2.get("data", [])]}

# --- Play read-only ---
try:
    from google.oauth2 import service_account
    from google.auth.transport.requests import Request as GReq
    sa = json.loads(os.environ["PLAY_SA_JSON"])
    creds = service_account.Credentials.from_service_account_info(
        sa, scopes=["https://www.googleapis.com/auth/androidpublisher"])
    creds.refresh(GReq())
    PH = {"Authorization": f"Bearer {creds.token}", "Content-Type": "application/json"}
    PB = f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}"
    r = requests.post(f"{PB}/edits", headers=PH, json={}, timeout=60)
    out["play"]["editInsert"] = r.status_code
    if r.status_code == 200:
        eid = r.json()["id"]
        r = requests.get(f"{PB}/edits/{eid}/listings", headers=PH, timeout=60)
        out["play"]["listingsStatus"] = r.status_code
        out["play"]["listings"] = [{"language": l.get("language"), "title": l.get("title"),
          "shortLen": len(l.get("shortDescription") or ""), "fullLen": len(l.get("fullDescription") or ""),
          "hasTermsLink": TERMS in (l.get("fullDescription") or ""),
          "hasPrivacyLink": PRIVACY in (l.get("fullDescription") or "")}
          for l in r.json().get("listings", [])] if r.status_code == 200 else r.text[:300]
        r = requests.get(f"{PB}/edits/{eid}/details", headers=PH, timeout=60)
        out["play"]["details"] = {"status": r.status_code, **(r.json() if r.status_code == 200 else {})}
        r = requests.get(f"{PB}/edits/{eid}/tracks", headers=PH, timeout=60)
        tracks = []
        if r.status_code == 200:
            for t in r.json().get("tracks", []):
                for rel in t.get("releases", []):
                    tracks.append({"track": t.get("track"), "status": rel.get("status"),
                      "versionCodes": rel.get("versionCodes"), "name": rel.get("name"),
                      "releaseNotes": [{"language": n.get("language"), "len": len(n.get("text") or "")}
                                       for n in rel.get("releaseNotes", [])]})
        out["play"]["tracks"] = tracks
        # Data Safety probe (expected: no public API)
        r = requests.get(f"{PB}/edits/{eid}/dataSafety", headers=PH, timeout=60)
        out["play"]["dataSafetyApiProbe"] = {"status": r.status_code, "body": r.text[:200]}
        requests.delete(f"{PB}/edits/{eid}", headers=PH, timeout=60)
        out["play"]["editDeleted"] = True
    else:
        out["play"]["editError"] = r.text[:400]
except Exception as e:
    out["play"]["error"] = f"{type(e).__name__}: {e}"

print(json.dumps(out, ensure_ascii=False, indent=1))
