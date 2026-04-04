#!/usr/bin/env python3
"""
Integration test suite for the IOX Relay Mini Zephyr HTTP API.

Runs against a live device. Set the IOX_HOST environment variable to the
device IP (default: 192.168.68.77).

Usage:
    python3 tests/test_api.py                       # run all tests
    python3 tests/test_api.py TestAuth               # run one group
    python3 tests/test_api.py -v                     # verbose
    IOX_HOST=192.168.68.50 python3 tests/test_api.py
"""

import json
import os
import sys
import time
import unittest

import requests

BASE = os.environ.get("IOX_HOST", "192.168.68.77")
URL = f"http://{BASE}"
TIMEOUT = 10  # seconds per request


class IOXTestCase(unittest.TestCase):
    """Base class with helpers."""

    token: str | None = None

    @classmethod
    def login(cls, username="admin", password="admin"):
        r = requests.post(
            f"{URL}/api/auth/login",
            json={"username": username, "password": password},
            timeout=TIMEOUT,
        )
        r.raise_for_status()
        data = r.json()
        assert data["success"], f"Login failed: {data.get('message')}"
        cls.token = data["token"]
        return cls.token

    def auth_headers(self):
        assert self.token, "Not logged in"
        return {
            "Authorization": f"Bearer {self.token}",
            "Content-Type": "application/json",
        }

    def get(self, path, **kw):
        return requests.get(
            f"{URL}{path}", headers=self.auth_headers(), timeout=TIMEOUT, **kw
        )

    def post(self, path, body=None, **kw):
        return requests.post(
            f"{URL}{path}", json=body, headers=self.auth_headers(), timeout=TIMEOUT, **kw
        )

    def put(self, path, body=None, **kw):
        return requests.put(
            f"{URL}{path}", json=body, headers=self.auth_headers(), timeout=TIMEOUT, **kw
        )

    def delete(self, path, **kw):
        return requests.delete(
            f"{URL}{path}", headers=self.auth_headers(), timeout=TIMEOUT, **kw
        )

    def patch(self, path, body=None, **kw):
        return requests.patch(
            f"{URL}{path}", json=body, headers=self.auth_headers(), timeout=TIMEOUT, **kw
        )


# ── Auth ────────────────────────────────────────────────────────────────────


class TestAuth(IOXTestCase):
    def test_01_login_success(self):
        r = requests.post(
            f"{URL}/api/auth/login",
            json={"username": "admin", "password": "admin"},
            timeout=TIMEOUT,
        )
        self.assertEqual(r.status_code, 200)
        data = r.json()
        self.assertTrue(data["success"])
        self.assertIsNotNone(data["token"])
        self.assertEqual(data["username"], "admin")
        self.__class__.token = data["token"]

    def test_02_login_bad_password(self):
        r = requests.post(
            f"{URL}/api/auth/login",
            json={"username": "admin", "password": "wrong"},
            timeout=TIMEOUT,
        )
        self.assertEqual(r.status_code, 401)
        data = r.json()
        self.assertFalse(data["success"])

    def test_03_login_missing_fields(self):
        r = requests.post(
            f"{URL}/api/auth/login",
            json={"username": "admin"},
            timeout=TIMEOUT,
        )
        self.assertEqual(r.status_code, 400)

    def test_04_validate_session(self):
        self.login()
        r = self.get("/api/auth/validate")
        self.assertEqual(r.status_code, 200)

    def test_05_validate_bad_token(self):
        r = requests.get(
            f"{URL}/api/auth/validate",
            headers={"Authorization": "Bearer badtoken123"},
            timeout=TIMEOUT,
        )
        self.assertEqual(r.status_code, 401)

    def test_06_logout(self):
        token = self.login()
        r = requests.post(
            f"{URL}/api/auth/logout",
            headers={"Authorization": f"Bearer {token}"},
            timeout=TIMEOUT,
        )
        self.assertEqual(r.status_code, 200)
        # Token should now be invalid
        r2 = requests.get(
            f"{URL}/api/auth/validate",
            headers={"Authorization": f"Bearer {token}"},
            timeout=TIMEOUT,
        )
        self.assertEqual(r2.status_code, 401)


# ── Device ──────────────────────────────────────────────────────────────────


class TestDevice(IOXTestCase):
    @classmethod
    def setUpClass(cls):
        cls.login()

    def test_uptime_no_auth(self):
        """Uptime endpoint should work without auth."""
        r = requests.get(f"{URL}/api/device/uptime", timeout=TIMEOUT)
        self.assertEqual(r.status_code, 200)
        uptime = r.json()
        self.assertIsInstance(uptime, (int, float))
        self.assertGreaterEqual(uptime, 0)

    def test_product_info(self):
        r = self.get("/api/device/product-info")
        self.assertEqual(r.status_code, 200)
        data = r.json()
        self.assertEqual(data["productName"], "IOX Relay Mini")
        self.assertIn("productVersion", data)


# ── Relays ──────────────────────────────────────────────────────────────────


class TestRelays(IOXTestCase):
    @classmethod
    def setUpClass(cls):
        cls.login()

    def test_01_get_all_relays(self):
        r = self.get("/api/relays")
        self.assertEqual(r.status_code, 200)
        relays = r.json()
        self.assertIsInstance(relays, list)
        self.assertEqual(len(relays), 4, "Expected 4 seeded relays")

    def test_02_relay_fields(self):
        r = self.get("/api/relays")
        relay = r.json()[0]
        required_fields = [
            "id", "relayNumber", "name", "state", "gpioPin",
            "showCycleOption", "showOnOffOption", "showOnHomeScreen",
            "cycleDurationSec", "redIsEnergized", "onText", "offText",
            "defaultRelayState", "rules",
        ]
        for f in required_fields:
            self.assertIn(f, relay, f"Missing field: {f}")

    def test_03_get_by_number(self):
        r = self.get("/api/relays/by-number/1")
        self.assertEqual(r.status_code, 200)
        relay = r.json()
        self.assertEqual(relay["relayNumber"], 1)

    def test_04_get_by_number_not_found(self):
        r = self.get("/api/relays/by-number/99")
        self.assertEqual(r.status_code, 404)

    def test_05_update_relay(self):
        # Get current state
        r = self.get("/api/relays/by-number/1")
        relay = r.json()
        relay_id = relay["id"]
        original_name = relay["name"]

        # Update name
        r = self.put(f"/api/relays/{relay_id}", {
            "name": "Test Relay Name",
            "showCycleOption": relay["showCycleOption"],
            "showOnOffOption": relay["showOnOffOption"],
            "showOnHomeScreen": relay["showOnHomeScreen"],
            "cycleDurationSec": relay["cycleDurationSec"],
            "redIsEnergized": relay["redIsEnergized"],
            "onText": relay["onText"],
            "offText": relay["offText"],
            "defaultRelayState": relay["defaultRelayState"],
        })
        self.assertEqual(r.status_code, 200)
        updated = r.json()
        self.assertEqual(updated["name"], "Test Relay Name")

        # Restore original
        self.put(f"/api/relays/{relay_id}", {
            "name": original_name,
            "showCycleOption": relay["showCycleOption"],
            "showOnOffOption": relay["showOnOffOption"],
            "showOnHomeScreen": relay["showOnHomeScreen"],
            "cycleDurationSec": relay["cycleDurationSec"],
            "redIsEnergized": relay["redIsEnergized"],
            "onText": relay["onText"],
            "offText": relay["offText"],
            "defaultRelayState": relay["defaultRelayState"],
        })

    def test_06_relay_set_state(self):
        r = self.get("/api/relays/by-number/1")
        relay_id = r.json()["id"]

        # Energize
        r = self.post(f"/api/relays/{relay_id}/state", {
            "energized": True,
            "reason": "integration test",
        })
        self.assertEqual(r.status_code, 200)
        self.assertTrue(r.json()["success"])

        # Verify state changed
        time.sleep(0.2)
        r = self.get("/api/relays/by-number/1")
        self.assertEqual(r.json()["state"], 1)

        # De-energize
        r = self.post(f"/api/relays/{relay_id}/state", {
            "energized": False,
            "reason": "integration test cleanup",
        })
        self.assertEqual(r.status_code, 200)

    def test_07_relay_cycle(self):
        r = self.get("/api/relays/by-number/1")
        relay_id = r.json()["id"]

        r = self.post(f"/api/relays/{relay_id}/cycle", {
            "reason": "integration test cycle",
        })
        self.assertEqual(r.status_code, 200)
        self.assertTrue(r.json()["success"])

    def test_08_requires_auth(self):
        r = requests.get(f"{URL}/api/relays", timeout=TIMEOUT)
        self.assertEqual(r.status_code, 401)


# ── Relay Rules ─────────────────────────────────────────────────────────────


class TestRelayRules(IOXTestCase):
    @classmethod
    def setUpClass(cls):
        cls.login()

    def test_01_get_rules_empty(self):
        r = self.get("/api/relay-rules")
        self.assertEqual(r.status_code, 200)
        self.assertIsInstance(r.json(), list)

    def test_02_create_and_delete_rule(self):
        # Get relay 1 id
        r = self.get("/api/relays/by-number/1")
        relay_id = r.json()["id"]

        # Create a scheduled rule
        rule = {
            "relayId": relay_id,
            "action": 0,
            "trigger": 0,
            "hour": 8,
            "minute": 30,
            "weekDay": 0,
            "disabled": False,
            "days": [1, 2, 3, 4, 5],
            "pingInequality": 0,
            "pingAddress1": "",
            "pingAddress2": "",
            "pingFrequency": 30,
            "pingFailuresBeforeAction": 10,
            "pingWaitAfterActionSeconds": 60,
            "retryCount": 0,
        }
        r = self.post("/api/relay-rules", rule)
        self.assertEqual(r.status_code, 200)
        created = r.json()
        self.assertIn("id", created)
        rule_id = created["id"]

        # Verify it appears in list
        r = self.get("/api/relay-rules")
        rule_ids = [ru["id"] for ru in r.json()]
        self.assertIn(rule_id, rule_ids)

        # Delete
        r = self.delete(f"/api/relay-rules/{rule_id}")
        self.assertEqual(r.status_code, 200)

        # Verify gone
        r = self.get("/api/relay-rules")
        rule_ids = [ru["id"] for ru in r.json()]
        self.assertNotIn(rule_id, rule_ids)

    def test_03_update_rule(self):
        # Create
        r = self.get("/api/relays/by-number/1")
        relay_id = r.json()["id"]
        rule = {
            "relayId": relay_id,
            "action": 0, "trigger": 0, "hour": 12, "minute": 0,
            "weekDay": 0, "disabled": False, "days": [],
            "pingInequality": 0, "pingAddress1": "", "pingAddress2": "",
            "pingFrequency": 30, "pingFailuresBeforeAction": 10,
            "pingWaitAfterActionSeconds": 60, "retryCount": 0,
        }
        r = self.post("/api/relay-rules", rule)
        rule_id = r.json()["id"]

        # Update
        rule["hour"] = 14
        rule["minute"] = 45
        r = self.put(f"/api/relay-rules/{rule_id}", rule)
        self.assertEqual(r.status_code, 200)
        updated = r.json()
        self.assertEqual(updated["hour"], 14)
        self.assertEqual(updated["minute"], 45)

        # Cleanup
        self.delete(f"/api/relay-rules/{rule_id}")


# ── Relay Events ────────────────────────────────────────────────────────────


class TestRelayEvents(IOXTestCase):
    @classmethod
    def setUpClass(cls):
        cls.login()

    def test_get_events(self):
        r = self.get("/api/relay-events")
        self.assertEqual(r.status_code, 200)
        events = r.json()
        self.assertIsInstance(events, list)
        # Should have events from the relay state test if it ran
        if events:
            evt = events[0]
            self.assertIn("relayId", evt)
            self.assertIn("timestamp", evt)
            self.assertIn("state", evt)


# ── Settings ────────────────────────────────────────────────────────────────


class TestSettings(IOXTestCase):
    @classmethod
    def setUpClass(cls):
        cls.login()

    def test_01_get_settings(self):
        r = self.get("/api/settings")
        self.assertEqual(r.status_code, 200)
        s = r.json()
        required = ["name", "description", "smtpHost", "smtpPort"]
        for f in required:
            self.assertIn(f, s, f"Missing settings field: {f}")

    def test_02_update_general(self):
        # Get current
        r = self.get("/api/settings")
        original = r.json()

        # Update
        r = self.put("/api/settings/general", {
            "name": "Test Device",
            "description": "Integration test",
            "maintainerContactInfo": "test@test.com",
            "location": "Lab",
        })
        self.assertEqual(r.status_code, 200)
        self.assertTrue(r.json()["success"])

        # Verify
        r = self.get("/api/settings")
        self.assertEqual(r.json()["name"], "Test Device")

        # Restore
        self.put("/api/settings/general", {
            "name": original.get("name", "IOX Relay Mini"),
            "description": original.get("description", ""),
            "maintainerContactInfo": original.get("maintainerContactInfo", ""),
            "location": original.get("location", ""),
        })

    def test_03_requires_auth(self):
        r = requests.get(f"{URL}/api/settings", timeout=TIMEOUT)
        self.assertEqual(r.status_code, 401)


# ── Time ────────────────────────────────────────────────────────────────────


class TestTime(IOXTestCase):
    @classmethod
    def setUpClass(cls):
        cls.login()

    def test_get_time(self):
        r = self.get("/api/time")
        self.assertEqual(r.status_code, 200)
        data = r.json()
        self.assertIn("dateTime", data)
        self.assertIn("timeZone", data)

    def test_set_timezone(self):
        r = self.put("/api/time/timezone", {"timezone": "UTC"})
        self.assertEqual(r.status_code, 200)


# ── WiFi ────────────────────────────────────────────────────────────────────


class TestWiFi(IOXTestCase):
    @classmethod
    def setUpClass(cls):
        cls.login()

    def test_wifi_status(self):
        r = self.get("/api/wifi/status")
        # May return 200 or error depending on WiFi hardware availability
        self.assertIn(r.status_code, [200, 500])

    def test_wifi_clients(self):
        r = self.get("/api/wifi/clients")
        self.assertIn(r.status_code, [200, 500])


# ── Port Forwarding ─────────────────────────────────────────────────────────


class TestPortForwarding(IOXTestCase):
    @classmethod
    def setUpClass(cls):
        cls.login()

    def test_01_get_rules(self):
        r = self.get("/api/port-forwarding")
        self.assertEqual(r.status_code, 200)
        self.assertIsInstance(r.json(), list)

    def test_02_create_and_delete(self):
        rule = {
            "name": "Test Forward",
            "externalPort": 9999,
            "externalPortEnd": 9999,
            "internalIp": "192.168.4.10",
            "internalPort": 80,
            "internalPortEnd": 80,
            "protocol": "tcp",
            "enabled": False,
        }
        r = self.post("/api/port-forwarding", rule)
        self.assertEqual(r.status_code, 200)
        created = r.json()
        rule_id = created["id"]

        # Delete
        r = self.delete(f"/api/port-forwarding/{rule_id}")
        self.assertEqual(r.status_code, 200)


# ── IOX Net ─────────────────────────────────────────────────────────────────


class TestIOXNet(IOXTestCase):
    @classmethod
    def setUpClass(cls):
        cls.login()

    def test_status(self):
        r = self.get("/api/iox-net/status")
        self.assertEqual(r.status_code, 200)


# ── Voltage / Temperature (read-only) ──────────────────────────────────────


class TestSensors(IOXTestCase):
    @classmethod
    def setUpClass(cls):
        cls.login()

    def test_voltage_history(self):
        r = self.get("/api/voltage-history")
        self.assertEqual(r.status_code, 200)

    def test_temperature_current(self):
        r = self.get("/api/temperature/current")
        self.assertEqual(r.status_code, 200)

    def test_temperature_history(self):
        r = self.get("/api/temperature/history")
        self.assertEqual(r.status_code, 200)

    def test_rtc_time(self):
        r = self.get("/api/rtc/time")
        self.assertEqual(r.status_code, 200)


# ── CORS ────────────────────────────────────────────────────────────────────


class TestCORS(IOXTestCase):
    def test_options_preflight(self):
        r = requests.options(
            f"{URL}/api/auth/login",
            headers={
                "Origin": "http://localhost:8080",
                "Access-Control-Request-Method": "POST",
                "Access-Control-Request-Headers": "Content-Type",
            },
            timeout=TIMEOUT,
        )
        self.assertEqual(r.status_code, 204)
        self.assertEqual(r.headers.get("Access-Control-Allow-Origin"), "*")
        self.assertIn("POST", r.headers.get("Access-Control-Allow-Methods", ""))

    def test_cors_headers_on_get(self):
        r = requests.get(f"{URL}/api/device/uptime", timeout=TIMEOUT)
        self.assertEqual(r.status_code, 200)
        self.assertEqual(r.headers.get("Access-Control-Allow-Origin"), "*")

    def test_404_has_cors(self):
        r = requests.get(f"{URL}/api/nonexistent", timeout=TIMEOUT)
        self.assertEqual(r.status_code, 404)
        self.assertEqual(r.headers.get("Access-Control-Allow-Origin"), "*")


# ── Run ─────────────────────────────────────────────────────────────────────


if __name__ == "__main__":
    # Quick connectivity check
    try:
        requests.get(f"{URL}/api/device/uptime", timeout=5)
    except requests.ConnectionError:
        print(f"ERROR: Cannot connect to device at {URL}")
        print(f"Set IOX_HOST env var to the device IP (current: {BASE})")
        sys.exit(1)

    unittest.main(verbosity=2)
