"""One Wayland virtual keyboard for the lifetime of a dictation."""
import select
import subprocess


class Keyboard:
    def __init__(self, path):
        self.path = path
        self.process = None

    def send(self, chunk):
        if chunk == "\n":
            self._send(b"")
        elif chunk and chunk.isprintable():
            self._send(chunk.encode())
        else:
            raise ValueError("Invalid text chunk")

    def enter(self):
        self._send(b"\r")

    def _send(self, data):
        if self.process is None:
            self.process = subprocess.Popen(
                [self.path, "-"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, bufsize=0)
        proc = self.process
        proc.stdin.write(data + b"\n")
        if not select.select([proc.stdout], [], [], 2)[0] or proc.stdout.readline() != b"ok\n":
            raise RuntimeError("Нет подтверждения от виртуальной клавиатуры")

    def close(self):
        if self.process is not None:
            proc = self.process
            self.process = None
            proc.stdin.close()
            try:
                proc.wait(timeout=1)
            except subprocess.TimeoutExpired:
                proc.kill()
                proc.wait()
            proc.stdout.close()
