import urllib.request
import json
import hashlib
import sys
import os

# Pinned SHA-256 Hashes for CI/Build Verification
PINNED_HASHES = {
    "astronomy_license": "b4d9dd0fd80fce3879c4cd9e3754364f74fc5ec046f33276475ba3876785c8b7",
    "astronomy_h": "392d6a06633158715a157a1987085aa21fd636fe635d7ad519b365244e4ab34f",
    "astronomy_c": "838a4cca4ea5eec72480dd5cd7f9b7a2aa5af2bed8e82944eab8e256743cd633",
    "ia_1955_meta_xml": "abaae2510ac31aaded2c7e945f7131a8bc62dcea625bcac46325d2d660a9f653",
}

def verify_all():
    print("=== RUNNING CRYPTOGRAPHIC PROVENANCE & INTEGRITY CHECK ===")
    errors = []

    # 1. Verify Astronomy Engine v2.1.8
    files = {
        "astronomy_license": "https://raw.githubusercontent.com/cosinekitty/astronomy/v2.1.8/LICENSE",
        "astronomy_h": "https://raw.githubusercontent.com/cosinekitty/astronomy/v2.1.8/source/c/astronomy.h",
        "astronomy_c": "https://raw.githubusercontent.com/cosinekitty/astronomy/v2.1.8/source/c/astronomy.c",
    }

    evidence = {"astronomy_engine_v2_1_8": {}}

    for key, url in files.items():
        try:
            req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
            with urllib.request.urlopen(req, timeout=12) as resp:
                content = resp.read()
                actual_sha = hashlib.sha256(content).hexdigest()
                expected_sha = PINNED_HASHES[key]
                if actual_sha != expected_sha:
                    err = f"[FAIL] Hash mismatch for {key}! Expected {expected_sha}, got {actual_sha}"
                    print(err)
                    errors.append(err)
                else:
                    print(f"[PASS] {key} hash verified: {actual_sha}")
                evidence["astronomy_engine_v2_1_8"][key] = {
                    "url": url,
                    "sha256": actual_sha,
                    "size_bytes": len(content),
                    "verified": actual_sha == expected_sha
                }
        except Exception as e:
            err = f"[ERROR] Failed to fetch {key} from {url}: {e}"
            print(err)
            errors.append(err)

    # 2. Verify 1955 CSIR Report metadata from Internet Archive
    ia_xml_url = "https://archive.org/download/dli.csl.963/dli.csl.963_meta.xml"
    try:
        req = urllib.request.Request(ia_xml_url, headers={'User-Agent': 'Mozilla/5.0'})
        with urllib.request.urlopen(req, timeout=12) as resp:
            content = resp.read()
            actual_sha = hashlib.sha256(content).hexdigest()
            expected_sha = PINNED_HASHES["ia_1955_meta_xml"]
            if actual_sha != expected_sha:
                err = f"[FAIL] Hash mismatch for 1955 CSIR meta.xml! Expected {expected_sha}, got {actual_sha}"
                print(err)
                errors.append(err)
            else:
                print(f"[PASS] 1955 CSIR meta.xml verified: {actual_sha}")
            evidence["calendar_reform_committee_1955"] = {
                "identifier": "dli.csl.963",
                "meta_xml_url": ia_xml_url,
                "meta_xml_sha256": actual_sha,
                "verified": actual_sha == expected_sha
            }
    except Exception as e:
        err = f"[ERROR] Failed to fetch 1955 CSIR meta.xml: {e}"
        print(err)
        errors.append(err)

    # 3. Optional Developer NASA JPL Horizons Query (Validation Only, Not Embedded)
    horizons_url = "https://ssd.jpl.nasa.gov/api/horizons.api?format=json&COMMAND='10'&CENTER='@399'&START_TIME='2026-03-20%2014:45'&STOP_TIME='2026-03-20%2014:46'&STEP_SIZE='1m'&QUANTITIES='31'"
    try:
        req = urllib.request.Request(horizons_url, headers={'User-Agent': 'Mozilla/5.0'})
        with urllib.request.urlopen(req, timeout=10) as resp:
            content = resp.read()
            data = json.loads(content.decode('utf-8'))
            sig = data.get("signature", {})
            print(f"[PASS] NASA JPL Horizons Live API responsive: {sig.get('source')} {sig.get('version')}")
            evidence["nasa_jpl_horizons_dev_validation"] = {
                "source": sig.get("source"),
                "version": sig.get("version"),
                "status": "LIVE_VERIFIED"
            }
    except Exception as e:
        print(f"[NOTICE] NASA JPL Horizons live query skipped (offline mode): {e}")

    # Write evidence file
    os.makedirs("evidence", exist_ok=True)
    with open("evidence/provenance_evidence.json", "w", encoding="utf-8") as f:
        json.dump(evidence, f, indent=2)

    if errors:
        print("\n[CRITICAL ERROR] Provenance verification failed with errors:")
        for e in errors:
            print(" -", e)
        sys.exit(1)

    print("\n[SUCCESS] ALL PROVENANCE AND CRYPTOGRAPHIC HASHES VERIFIED SUCCESSFULLY!")
    sys.exit(0)

if __name__ == "__main__":
    verify_all()
