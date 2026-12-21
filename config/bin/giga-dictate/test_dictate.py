import unittest
from unittest.mock import patch

from commands import load, render
from dictate import FocusLost, Output


class DictationTests(unittest.TestCase):
    def test_append_only(self):
        table = load()
        for spoken, expected in [
            ("Привет, восклицательный знак.", "Привет!"),
            ("Новая строка. Хэштег хэштег хэштег Заголовок", "\n### Заголовок"),
            ("Хештег, хештег, хештег, Заголовок", "### Заголовок"),
            ("Привет грустный смайлик.", "Привет 😢"),
            ("Буквально новая строка", "новая строка"),
            ("Пример точка с запятой пример", "Пример; пример"),
            ("Слово кавычки тест кавычки готово", 'Слово "тест" готово'),
            ("Кавычки", '"'),
            ("Бэктик Docker бэктик", "`Docker`"),
            ("Открываем кавычки тест закрываем кавычки", "«тест»"),
            ("Слово точка", "Слово."),
            ("Слово точка с хвостом", "Слово. с хвостом"),
            ("Тут новая машина", "Тут новая машина"),
            ("Гит и GitHub Actions. Затем Docker", "Гит и GitHub Actions. Затем Docker"),
            ("Открываем скобку привет закрываем скобку", "(привет)"),
            ("Как дела вопросительный знак новый абзац Хорошо", "Как дела?\n\nХорошо"),
        ]:
            with self.subTest(spoken):
                previous = ""
                for end in range(len(spoken)+1):
                    current = render(spoken[:end], table)
                    self.assertTrue(current.startswith(previous), (previous, current))
                    previous = current
                self.assertTrue(expected.startswith(previous))
                self.assertEqual(render(spoken, table, True), expected)

    @patch("dictate.Keyboard.send")
    @patch("dictate.focus", return_value="other")
    def test_focus_loss(self, focus, run):
        with self.assertRaises(FocusLost):
            Output("old").update("Привет", True)
        run.assert_not_called()

    @patch("dictate.Keyboard.send")
    @patch("dictate.focus", return_value="editor")
    def test_shift_enter_and_no_duplicate(self, focus, run):
        output = Output("editor")
        output.update("Тест новая", False)
        output.update("Тест новая строка текст", False)
        output.update("Тест новая строка текст новый абзац Конец", True)
        self.assertEqual([c.args[0] for c in run.call_args_list],
                         ["Тест", "\n", "текст", "\n", "\n", "Конец"])
        with self.assertRaises(RuntimeError):
            output.update("Другой текст", True)

    @patch("dictate.Keyboard")
    @patch("dictate.focus", return_value="editor")
    def test_enter_only_at_end(self, focus, keyboard):
        for phrase, expected, submit in [
            ("Выполнить.", "", True),
            ("Привет выполнить!", "Привет", True),
            ("Тест восклицательный знак выполнить", "Тест!", True),
            ("Как выполнить команду?", "Как выполнить команду?", False),
            ("Буквально выполнить.", "выполнить.", False),
            ("Перевыполнить", "Перевыполнить", False),
        ]:
            with self.subTest(phrase):
                output = Output("editor")
                for i in range(len(phrase)+1):
                    output.update(phrase[:i], False)
                    self.assertFalse(output.submit)
                output.update(phrase, True)
                self.assertEqual((output.sent, output.submit), (expected, submit))
                output.keyboard.enter.assert_not_called()

    @patch("trigger.subprocess.Popen")
    def test_release_never_starts_recording(self, spawn):
        import os
        import socket
        import tempfile
        from pathlib import Path
        from trigger import trigger

        with tempfile.TemporaryDirectory() as root, patch.dict(os.environ, XDG_RUNTIME_DIR=root):
            directory = Path(root) / "giga-dictate"
            directory.mkdir()
            with socket.socket(socket.AF_UNIX) as server:
                server.bind(str(directory / "hold.sock"))
                server.listen()
                server.settimeout(.5)
                trigger("release")
                connection, _ = server.accept()
                connection.close()
            spawn.assert_not_called()
