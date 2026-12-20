#!/usr/bin/env python3
"""Emit a Quattro bar entry for the routed local or outward-facing IP."""

import argparse
import ipaddress
import json
import subprocess
from urllib.request import urlopen

PUBLIC_IP_URL = "https://ifconfig.me/ip"


def local_ip():
    # A kernel route lookup only: no traffic is sent to these destinations.
    for family, destination in (("-4", "1.1.1.1"), ("-6", "2606:4700:4700::1111")):
        try:
            result = subprocess.run(
                ["ip", family, "-j", "route", "get", destination],
                capture_output=True, text=True, check=True, timeout=2,
            )
            routes = json.loads(result.stdout)
            if routes:
                address = routes[0].get("prefsrc") or routes[0].get("src")
                if address:
                    return ipaddress.ip_address(address)
        except (OSError, ValueError, subprocess.SubprocessError):
            continue
    return None


def public_ip():
    try:
        with urlopen(PUBLIC_IP_URL, timeout=3) as response:
            address = ipaddress.ip_address(response.read(64).decode("ascii").strip())
            if address.is_global and not address.is_multicast:
                return address
    except (OSError, ValueError):
        pass
    return None


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kind", choices=("local", "public"))
    kind = parser.parse_args().kind
    if kind == "local":
        address = local_ip()
        label, icon = "Local IP", "󰌗"
    else:
        address = public_ip()
        label, icon = "Public IP (ifconfig.me)", "󰖟"
    print(json.dumps({
        "text": f"{icon} {address if address is not None else '—'}",
        "tooltip": f"{label}: {address if address is not None else 'unavailable'}",
    }))


if __name__ == "__main__":
    main()
