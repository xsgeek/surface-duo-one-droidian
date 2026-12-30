#!/usr/bin/python3
"""Tests for sfduo-esim with a pretend modem: python3 esim/test/test.py (as root, on any Linux; touches nothing real)"""
import importlib.machinery
import importlib.util
import json
import os
import signal
import socket
import subprocess
import sys
import tempfile
import time
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
TOOL = os.path.join(HERE, "..", "sfduo-esim")
loader = importlib.machinery.SourceFileLoader("sfduo_esim", TOOL)
sys.dont_write_bytecode = True
esim = importlib.util.module_from_spec(importlib.util.spec_from_loader("sfduo_esim", loader))
loader.exec_module(esim)


def plan(last, name, state="disabled", kind="operational", carrier="Carrier"):
    return {"iccid": "890100000000000" + last, "serviceProviderName": carrier, "profileName": name, "profileState": state,
            "profileClass": kind}


class Phone(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.state = os.path.join(self.dir.name, "state.json")
        for name in ("qmicli", "lpac", "busctl", "systemctl", "nmcli", "ip"):
            with open(os.path.join(HERE, "fake"), encoding="utf-8") as source, \
                    open(os.path.join(self.dir.name, name), "w", encoding="utf-8") as target:
                target.write(source.read())
            os.chmod(target.name, 0o755)
        self.sys = self.dir.name + "/sys"
        for name, value in (("module/rcutree/parameters/jiffies_till_first_fqs", "300"),
                            ("module/rcutree/parameters/jiffies_till_next_fqs", "300"), ("kernel/rcu_normal", "1")):
            os.makedirs(os.path.dirname(f"{self.sys}/{name}"), exist_ok=True)
            with open(f"{self.sys}/{name}", "w", encoding="ascii") as file:
                file.write(value)
        self.put(attach="card.apn", data_apn="internet", names=[], connections={}, needs_apn={}, online=True, stubborn=1, radio_restarts_needed=0, screen_off=False, asleep=False, slot=1, card="8901410000000001111", read=None, has_esim=True, stuck=False, unreadable=False, notes=False,
                 refuse=False, slow=0, call=False, network=True, route="wlan0", crashed=False, log=[],
                 plans=[plan("0001", "Simulator", kind="test"), plan("0002", "Home", carrier="Alpha"),
                        plan("0003", "Travel", carrier="Beta")],
                 services={"ofono": True, "ModemManager": True, "sfduo-ofono-watchdog": True, "sfduo-modem": True}, **{"break": False})
        self.server = socket.create_server(("127.0.0.1", 0))
        self.code = f"LPA:1$localhost:{self.server.getsockname()[1]}$ABC-123"

    def tearDown(self):
        self.server.close()
        self.dir.cleanup()

    def put(self, **values):
        now = self.get() if os.path.exists(self.state) else {}
        with open(self.state, "w", encoding="utf-8") as file:
            json.dump({**now, **values}, file)

    def get(self):
        with open(self.state, encoding="utf-8") as file:
            return json.load(file)

    def start(self, *arguments):
        environment = {**os.environ, "PATH": self.dir.name + ":" + os.environ["PATH"], "FAKE_STATE": self.state,
                       "SFDUO_ESIM_PACE": "0.02", "SFDUO_ESIM_SYS": self.sys, "SFDUO_ESIM_CACHE": self.dir.name + "/lib/plans.json",
                       "SFDUO_ESIM_LOCK": self.dir.name + "/lock"}
        return subprocess.Popen([sys.executable, TOOL, *arguments], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                stderr=subprocess.STDOUT, text=True, env=environment)

    def esim(self, *arguments, typed="", fails=False):
        child = self.start(*arguments)
        out = child.communicate(typed, timeout=60)[0]
        self.assertNotIn("Traceback", out)
        self.assertEqual(child.returncode != 0, fails, out)
        # Whatever happened: the services run, and the helper did not lose its card while it ran
        state = self.get()
        self.assertTrue(all(state["services"].values()) and state["online"], out)
        self.assertFalse(state["crashed"], out)
        return out

    # switching

    def test_there_and_back(self):
        out = self.esim("use", "esim", "Travel", typed="y\n")
        self.assertIn("Ready for calls", out)
        self.assertEqual((self.get()["slot"], self.get()["read"][-4:]), (2, "0003"))
        self.assertIn("In use: the eSIM", self.esim("status"))
        self.assertIn("Ready for calls", self.esim("use", "card"))
        self.assertEqual(self.get()["slot"], 1)
        self.assertNotIn("restart ofono", self.get()["log"])
        # The plan stays turned on, so the next time no name is needed
        self.esim("-y", "use", "esim")
        self.assertEqual(self.get()["read"][-4:], "0003")

    def test_plan_by_number_digits_and_unclear(self):
        self.esim("-y", "use", "esim", "1")
        self.assertEqual(self.get()["read"][-4:], "0002")
        self.esim("-y", "use", "esim", "0003")
        self.assertEqual(self.get()["read"][-4:], "0003")
        self.esim("use", "card")
        self.put(plans=[plan("0002", "Home"), plan("0003", "Travel")])
        self.assertIn("Say which plan", self.esim("-y", "use", "esim", fails=True))
        self.assertEqual(self.get()["slot"], 1)

    def test_no_means_no(self):
        self.esim("use", "esim", typed="n\n", fails=True)
        self.esim("use", "esim", fails=True)
        self.assertEqual(self.get()["log"], [])

    def test_test_plans_only_on_request(self):
        self.put(plans=[plan("0001", "Simulator", kind="test")])
        self.assertIn("no plan on the eSIM yet", self.esim("-y", "use", "esim", fails=True))
        self.assertEqual(self.get()["slot"], 1)
        self.esim("-y", "--test", "use", "esim")
        self.assertEqual(self.get()["slot"], 2)

    def test_unreadable_plan_goes_back(self):
        self.put(unreadable=True)
        self.assertIn("Going back to the SIM card", self.esim("-y", "use", "esim", "Home", fails=True))
        self.assertEqual(self.get()["slot"], 1)

    def test_no_network_stays_and_says_so(self):
        self.put(network=False)
        self.assertIn("No network yet", self.esim("-y", "use", "esim", "Home"))
        self.assertEqual(self.get()["slot"], 2)

    def test_modem_that_does_not_switch(self):
        self.put(stuck=True)
        self.assertIn("did not switch", self.esim("-y", "use", "esim", "Home", fails=True))
        self.assertEqual(self.get()["slot"], 1)

    def test_not_during_a_call(self):
        self.put(call=True)
        for command in (("use", "esim"), ("list",), ("add", self.code)):
            self.assertIn("There is a call", self.esim("-y", *command, fails=True))
        self.assertEqual(self.get()["log"], [])

    def test_card_in_use_already_or_missing_or_no_esim(self):
        self.assertIn("in use already", self.esim("use", "card"))
        self.assertEqual(self.get()["log"], [])
        self.put(slot=2, card=None)
        self.assertIn("no SIM card in the tray", self.esim("use", "card", fails=True))
        self.put(has_esim=False)
        self.assertIn("no eSIM", self.esim("status", fails=True))

    def test_card_repairs_dead_services(self):
        self.put(services={**self.get()["services"], "ModemManager": False})
        self.assertIn("Ready for calls", self.esim("use", "card"))

    def test_a_plan_with_its_own_apn(self):
        self.put(needs_apn={"0003": "beta.apn", "1111": "card.apn"})
        self.assertIn("--apn NAME", self.esim("-y", "use", "esim", "Travel"))
        out = self.esim("-y", "use", "esim", "Travel", "--apn", "beta.apn")
        self.assertIn("Ready for calls", out)
        self.assertNotIn("--apn NAME", out)
        self.assertEqual((self.get()["attach"], self.get()["data_apn"]), ("beta.apn", "beta.apn"))
        self.assertEqual(self.get()["names"], ["eSIM 0003"])
        # Back: the card gets its own again. Another plan does not get this one's, and this plan needs no --apn any more.
        self.assertIn("Ready for calls", self.esim("use", "card"))
        self.assertEqual((self.get()["attach"], self.get()["data_apn"]), ("card.apn", "internet"))
        self.assertIn("Ready for calls", self.esim("-y", "use", "esim", "Travel"))
        self.assertIn("Ready for calls", self.esim("-y", "use", "esim", "Home"))
        self.assertEqual(self.get()["attach"], "card.apn")
        self.assertIn("Ready for calls", self.esim("-y", "use", "esim", "Travel"))
        self.esim("list")
        self.assertEqual(self.get()["attach"], "beta.apn")
        self.assertNotIn("with the radio on", " ".join(self.get()["log"]))
        self.assertIn("not an APN", self.esim("-y", "use", "esim", "Home", "--apn", "a,b=c", fails=True))

    def test_ofono_misses_the_change(self):
        self.put(asleep=True)
        self.assertIn("Ready for calls", self.esim("-y", "use", "esim", "Home"))
        self.assertIn("restart ofono", self.get()["log"])

    def test_calls_need_a_second_restart_of_the_radio(self):
        self.put(stubborn=2)
        self.assertIn("Ready for calls", self.esim("-y", "use", "esim", "Home"))
        self.put(stubborn=9)
        self.assertIn("calls are not ready yet", self.esim("use", "card"))
        self.assertEqual(self.get()["slot"], 1)

    def test_screen_off(self):
        # The power saver slows the kernel down, before and in the middle of the switch
        self.put(screen_off=True)
        self.esim("-y", "use", "esim", "Home")
        self.assertIn("Mobile data: connected", self.esim("status"))
        self.esim("use", "card")
        self.assertIn("Mobile data: connected", self.esim("status"))
        self.assertNotIn("start ModemManager timed out", self.get()["log"])

    # adding

    def test_add(self):
        out = self.esim("add", typed=f"{self.code}\ny\ny\n")
        self.assertIn("Found: Trial Mobile - Trial 1 GB (...5678)", out)
        self.assertIn("use esim 5678", out)
        state = self.get()
        self.assertEqual((state["slot"], state["notes"], len(state["plans"])), (1, False, 4))
        self.assertNotIn("enable", " ".join(state["log"]))
        self.assertIn("Trial", self.esim("status"))
        with open(self.dir.name + "/lib/plans.json", encoding="utf-8") as file:
            self.assertNotIn("8901", file.read())

    def test_add_sends_what_the_code_says(self):
        self.esim("-y", "add", "--imei", self.code)
        sent = next(entry for entry in self.get()["log"] if entry.startswith("download"))
        self.assertRegex(sent, r"-p -s localhost:\d+ -m ABC-123 -i 350000000000001$")

    def test_add_declined_refused_broken(self):
        self.assertIn("can still be used", self.esim("add", self.code, typed="y\nn\n", fails=True))
        self.put(refuse=True)
        out = self.esim("-y", "add", self.code, fails=True)
        self.assertIn("Matching ID refused", out)
        self.assertNotIn("used up", out)
        self.put(refuse=False, **{"break": True})
        self.assertIn("may be used up", self.esim("-y", "add", self.code, fails=True))
        self.assertEqual((self.get()["slot"], len(self.get()["plans"])), (1, 3))

    def test_add_needs_wifi(self):
        self.put(route="rmnet_data0")
        self.assertIn("Join a Wi-Fi", self.esim("-y", "add", self.code, fails=True))
        self.server.close()
        self.assertIn("cannot be reached", self.esim("-y", "add", self.code, fails=True))
        self.assertEqual(self.get()["log"], [])

    def test_stopped_in_the_middle(self):
        for number in (signal.SIGTERM, signal.SIGINT):
            child = self.start("add", self.code)
            child.stdin.write("y\n")
            child.stdin.flush()
            while "Found" not in child.stdout.readline():
                pass
            time.sleep(0.3)
            child.send_signal(number)
            child.communicate(timeout=60)
            state = self.get()
            self.assertEqual((state["slot"], all(state["services"].values()), len(state["plans"])), (1, True, 3))

    def test_ctrl_c_does_not_cut_off_the_writing(self):
        self.put(slow=1)
        child = self.start("-y", "add", self.code)
        while "Downloading" not in child.stdout.readline():
            pass
        time.sleep(0.2)
        child.send_signal(signal.SIGINT)
        out = child.communicate(timeout=60)[0]
        self.assertIn("Added: Trial Mobile", out)
        self.assertEqual((self.get()["slot"], len(self.get()["plans"])), (1, 4))

    def test_closed_terminal(self):
        child = self.start("-y", "use", "esim", "Home")
        child.stdout.close()
        child.send_signal(signal.SIGHUP) if child.stdin.close() else None
        self.assertEqual(child.wait(timeout=60), 0)
        self.assertEqual(self.get()["slot"], 2)

    def test_only_one_at_a_time(self):
        self.put(slow=1)
        first = self.start("-y", "add", self.code)
        while "Downloading" not in first.stdout.readline():
            pass
        second = self.start("use", "card")
        self.assertIn("already busy", second.communicate(timeout=60)[0])
        first.communicate(timeout=60)

    def test_codes(self):
        for text, wanted in (("LPA:1$rsp.example.com$AB-1", ("rsp.example.com", "AB-1", False)),
                             ("lpa:1$rsp.example.com$AB-1$$1", ("rsp.example.com", "AB-1", True)),
                             (" 1$rsp.example.com$ ", ("rsp.example.com", "", False)),
                             ("LPA:1$rsp.example.com$AB$1.3.6.1$", ("rsp.example.com", "AB", False)),
                             ("https://x.example/q?carddata=LPA:1%24rsp.example.com%24AB", ("rsp.example.com", "AB", False))):
            self.assertEqual(esim.parse_code(text), wanted)
        for text in ("", "LPA:1", "LPA:1-ABC", "1$-s$x", "LPA:1$rsp.example.com$A B", "LPA:2$rsp.example.com$AB"):
            with self.assertRaises(esim.Problem, msg=text):
                esim.parse_code(text)


if __name__ == "__main__":
    unittest.main()
