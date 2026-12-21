#!/usr/bin/env python3
"""Toggle local streaming dictation, or replay a WAV without keyboard access."""
import argparse
import asyncio as aio
import json
import os
import re
from pathlib import Path
import signal
import subprocess
import tempfile
import wave

from commands import enter_phrase, load, render, split_enter
from keyboard import Keyboard

DATA = Path(os.environ.get("XDG_DATA_HOME", Path.home() / ".local/share")) / "giga-dictate"
NOTIFY_ID = "837124"


def notify(message, timeout=2500):
    subprocess.run(["notify-send", "-r", NOTIFY_ID, "-t", str(timeout),
                    "GigaAM", message], timeout=2, check=False)


def focus():
    window = json.loads(subprocess.check_output(["hyprctl", "activewindow", "-j"], timeout=1))
    return window.get("address")


class FocusLost(Exception):
    pass


class Output:
    def __init__(self, target):
        self.target = target
        self.table = load()
        self.enter_phrase = enter_phrase()
        self.submit = False
        self.sent = ""
        self.keyboard = Keyboard(DATA / "wtype-stream")

    def check(self):
        if self.target and focus() != self.target:
            raise FocusLost

    def update(self, text, final):
        text, submit = split_enter(text, self.enter_phrase)
        self.submit = final and submit
        result = render(text + (" " if submit and not final else ""), self.table, final)
        if not self.target:
            print(json.dumps({"final": final, "text": result, "enter": self.submit}, ensure_ascii=False), flush=True)
            return
        if not result.startswith(self.sent):
            raise RuntimeError("Распознавание изменило уже введённый текст")
        tail = result[len(self.sent):]
        if any(c != "\n" and not c.isprintable() for c in tail):
            raise RuntimeError("Непечатаемый символ")
        for chunk in re.findall(r"\n|[^\n]{1,12}", tail):
            self.check()
            self.keyboard.send(chunk)
            self.sent += chunk


async def connect(worker, path):
    async with aio.timeout(15):
        while worker.returncode is None:
            try:
                reader, writer = await aio.open_unix_connection(path)
                break
            except (FileNotFoundError, ConnectionRefusedError):
                await aio.sleep(.04)
        else:
            raise RuntimeError("Не удалось загрузить модель")
        writer.write(b'{"t":"ctl.session","op":"start"}\n')
        await writer.drain()
        # The worker reads control messages between blocking audio reads.
        while True:
            worker.stdin.write(bytes(640))
            await worker.stdin.drain()
            try:
                line = await aio.wait_for(reader.readline(), .04)
            except TimeoutError:
                continue
            if not line:
                raise RuntimeError("Движок завершился до начала записи")
            if json.loads(line).get("state") == "listening":
                return reader, writer


async def feed(source, pipe):
    try:
        while block := await source.read(5120):
            pipe.write(block)
            await pipe.drain()
        pipe.write(bytes(5120))
        await pipe.drain()
    finally:
        pipe.close()


async def recognize(source, output, directory):
    path = directory / "asr.sock"
    # BiVox starts pw-record itself. Only its private PATH sees our stdin adapter.
    env = dict(os.environ, BIVOX_SOCK=str(path), PATH=str(DATA / "input"))
    worker = await aio.create_subprocess_exec(
        DATA / "bivox-asr-worker", "--models", DATA / "models", "--endpoint-ms", "180000",
        stdin=aio.subprocess.PIPE, env=env, start_new_session=True)
    writer = sender = None
    try:
        reader, writer = await connect(worker, path)
        sender = aio.create_task(feed(source, worker.stdin))
        while line := await reader.readline():
            event = json.loads(line)
            if event["t"] in ("asr.partial", "asr.final"):
                final = event["t"] == "asr.final"
                output.update(event["text"], final)
                if final:
                    await sender
                    return "Готово" if event["text"] else "Речь не распознана"
        raise RuntimeError("Нет финального результата")
    finally:
        if writer:
            writer.close()
        if sender:
            sender.cancel()
            await aio.gather(sender, return_exceptions=True)
        worker.stdin.close()
        if worker.returncode is None:
            try:
                os.killpg(worker.pid, signal.SIGTERM)
            except ProcessLookupError:
                pass
        await worker.wait()


async def live(directory, mode, mic, control):
    source = aio.StreamReader(limit=4*1024*1024)
    transport, _ = await aio.get_running_loop().connect_read_pipe(
        lambda: aio.StreamReaderProtocol(source), mic.stdout)
    target = focus()
    if not target:
        raise FocusLost
    output = Output(target)
    explicit = False
    stopped = False

    def stop(requested=False):
        nonlocal explicit, stopped
        if not stopped and mic.poll() is None:
            stopped = True
            explicit = requested
            mic.terminate()

    def request_stop(_, writer):
        stop(True)
        writer.close()

    loop = aio.get_running_loop()
    loop.add_signal_handler(signal.SIGTERM, stop)
    loop.call_later(120, stop)
    async with await aio.start_unix_server(request_stop, sock=control):
        task = aio.create_task(recognize(source, output, directory))
        try:
            hint = "отпусти Caps Lock" if mode == "hold" else "нажми ещё раз"
            notify(f"Слушаю · {hint} для завершения", 0)
            while not task.done():
                output.check()
                await aio.sleep(.1)
            message = task.result()
            if not stopped:
                raise RuntimeError("Поток микрофона прерван")
            if explicit and output.submit:
                output.check()
                output.keyboard.enter()
            notify(message)
        finally:
            stop()
            transport.close()
            task.cancel()
            await aio.gather(task, return_exceptions=True)
            output.keyboard.close()


async def record(directory, mode, mic, control):
    try:
        async with aio.timeout(145):
            await live(Path(directory), mode, mic, control)
    except FocusLost:
        notify("Окно сменилось или нет фокуса. Ввод остановлен.")
    except Exception as error:
        notify(f"Ошибка диктовки · {error}")
        raise


def main():
    parser = argparse.ArgumentParser()
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--hold", action="store_const", const="hold", dest="mode")
    group.add_argument("--release", action="store_const", const="release", dest="mode")
    group.add_argument("--wav", type=Path, help="16 kHz mono PCM, JSON output only")
    args = parser.parse_args()
    if args.wav:
        with wave.open(str(args.wav)) as f, tempfile.TemporaryDirectory() as tmp:
            if f.getparams()[:3] != (1, 2, 16000):
                parser.error("Expected 16 kHz mono s16")
            async def replay():
                source = aio.StreamReader()
                source.feed_data(f.readframes(f.getnframes()))
                source.feed_eof()
                await recognize(source, Output(None), Path(tmp))
            aio.run(replay())
        return
    from trigger import trigger
    trigger(args.mode or "toggle")


if __name__ == "__main__":
    main()
