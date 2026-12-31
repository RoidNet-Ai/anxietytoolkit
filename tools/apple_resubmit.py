#!/usr/bin/env python3
"""Resubmit anxietytoolkit 1.0 build 13 + 2 IAPs after Muhammad sent
the Resolution Center reply (2026-12-31). Automatic release only."""
import json,os,time,jwt,requests
APP_ID="6848824947"
def token():
 key=os.environ["ASC_KEY_P8"].strip().replace("\\n","\n")
 return jwt.encode({"iss":os.environ["ASC_ISSUER_ID"],"iat":int(time.time()),"exp":int(time.time())+900,"aud":"appstoreconnect-v1"},key,algorithm="ES256",headers={"kid":os.environ["ASC_KEY_ID"],"typ":"JWT"})
H={"Authorization":f"Bearer {token()}","Content-Type":"application/json"}
B="https://api.appstoreconnect.apple.com"
def asc(m,p,body=None):
 r=requests.request(m,B+p,headers=H,json=body,timeout=60)
 try: d=r.json()
 except Exception: d={"raw":r.text[:400]}
 return r.status_code,d
def at(d): return d.get("attributes",{})
# version + build guard
s,d=asc("GET",f"/v1/apps/{APP_ID}/appStoreVersions?limit=5"); assert s==200,d
v=d["data"][0]; VID=v["id"]; va=at(v)
print("version",VID,va); assert va.get("versionString")=="1.0",va
assert va.get("releaseType")=="AFTER_APPROVAL",va
s,d=asc("GET",f"/v1/appStoreVersions/{VID}/build"); ba=at(d.get("data") or {})
print("attached",ba); assert ba.get("version")=="13" and ba.get("processingState")=="VALID",ba
# cancel unresolved / empty drafts
s,d=asc("GET",f"/v1/apps/{APP_ID}/reviewSubmissions?limit=20")
for x in d.get("data",[]):
 st=at(x).get("state")
 if st in ("UNRESOLVED_ISSUES","READY_FOR_REVIEW"):
  s2,it=asc("GET",f"/v1/reviewSubmissions/{x['id']}/items?limit=50"); n=len(it.get("data",[]))
  print("existing",x["id"],st,"items",n)
  if st=="UNRESOLVED_ISSUES" or n==0:
   s3,d3=asc("PATCH",f"/v1/reviewSubmissions/{x['id']}",{"data":{"type":"reviewSubmissions","id":x["id"],"attributes":{"canceled":True}}})
   print("cancel",s3,json.dumps(d3)[:300])
for i in range(60):
 s,d=asc("GET",f"/v1/apps/{APP_ID}/reviewSubmissions?limit=20")
 states=[at(x).get("state") for x in d.get("data",[])]; print("states",states)
 if not any(st in ("UNRESOLVED_ISSUES","CANCELING") for st in states): break
 time.sleep(10)
else: raise SystemExit("old submission never COMPLETE")
# items: version + IAP versions
items=[("appStoreVersions",VID,"appStoreVersion")]
s,d=asc("GET",f"/v1/apps/{APP_ID}/inAppPurchasesV2?limit=50"); assert s==200
for x in d["data"]:
 print("iap",x["id"],at(x))
 s2,d2=asc("GET",f"/v2/inAppPurchases/{x['id']}/versions?limit=20")
 vs=d2.get("data",[]); assert vs,d2
 pick=next((y for y in vs if at(y).get("state") in ("PREPARE_FOR_SUBMISSION","READY_FOR_REVIEW")),vs[0])
 items.append(("inAppPurchaseVersions",pick["id"],"inAppPurchaseVersion"))
print("items",items); assert len(items)==3,items
s,d=asc("POST","/v1/reviewSubmissions",{"data":{"type":"reviewSubmissions","attributes":{"platform":"IOS"},"relationships":{"app":{"data":{"type":"apps","id":APP_ID}}}}})
print("create",s,json.dumps(d)[:500]); assert s in (200,201),d
sub=d["data"]["id"]; print("SUBMISSION",sub)
for typ,iid,rel in items:
 body={"data":{"type":"reviewSubmissionItems","relationships":{"reviewSubmission":{"data":{"type":"reviewSubmissions","id":sub}},rel:{"data":{"type":typ,"id":iid}}}}}
 s,d=asc("POST","/v1/reviewSubmissionItems",body); print("add",rel,iid,s,json.dumps(d)[:400]); assert s in (200,201),d
s,d=asc("PATCH",f"/v1/reviewSubmissions/{sub}",{"data":{"type":"reviewSubmissions","id":sub,"attributes":{"submitted":True}}})
print("submitted",s,json.dumps(d)[:800]); assert s==200,d
time.sleep(8)
s,d=asc("GET",f"/v1/reviewSubmissions/{sub}"); print("READBACK submission",sub,at(d["data"]))
s,d=asc("GET",f"/v1/reviewSubmissions/{sub}/items?limit=50")
for x in d.get("data",[]): print("ITEM",x["id"],at(x))
s,d=asc("GET",f"/v1/appStoreVersions/{VID}"); print("READBACK version",at(d["data"]))
print("RESULT submitted=YES submission=%s version=1.0 build=13 releaseType=AFTER_APPROVAL items=3"%sub)
