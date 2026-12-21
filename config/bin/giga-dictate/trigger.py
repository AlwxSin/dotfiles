"""Start PipeWire before importing the recognition stack."""
import fcntl
import os
import socket
import subprocess
import sys
import time


def request_stop(path):
    # A short tap can release while the first process is still starting.
    with socket.socket(socket.AF_UNIX) as client:
        for _ in range(20):
            try:
                client.connect(path)
                return
            except (FileNotFoundError, ConnectionRefusedError):
                time.sleep(.025)


def trigger(mode):
    directory = os.path.join(os.environ["XDG_RUNTIME_DIR"], "giga-dictate")
    os.makedirs(directory, mode=0o700, exist_ok=True)
    path = os.path.join(directory, "toggle.sock" if mode == "toggle" else "hold.sock")
    if mode == "release":
        request_stop(path)
        return
    with open(os.path.join(directory, "lock"), "a") as lock, socket.socket(socket.AF_UNIX) as control:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            if mode == "toggle":
                request_stop(path)
            return
        if os.path.exists(path):
            os.unlink(path)
        control.bind(path)
        control.listen()
        mic = subprocess.Popen(
            ["/usr/bin/pw-record", "--raw", "--latency", "20ms", "--rate", "16000",
             "--channels", "1", "--format", "s16", "-"], stdout=subprocess.PIPE, bufsize=0)
        try:
            import asyncio
            from dictate import record
            asyncio.run(record(directory, mode, mic, control))
        finally:
            mic.kill()
            mic.wait()
            mic.stdout.close()


if __name__ == "__main__":
    trigger({(): "toggle", ("--hold",): "hold", ("--release",): "release"}[tuple(sys.argv[1:])])
