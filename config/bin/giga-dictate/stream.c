// One keyboard per dictation. Each line contains a printable chunk;
// an empty line requests Shift+Enter. Acknowledge only after release.
static void stream_text(struct wtype *w)
{
	setlocale(LC_CTYPE, "");
	w->literal_only = true;
	get_key_code_by_wchar(w, L'\n'); // reserved physical Enter
	upload_keymap(w);
	usleep(50000);
	char line[64];
	while (fgets(line, sizeof(line), stdin)) {
		char *end = strchr(line, '\n');
		if (!end) fail("Missing chunk delimiter");
		*end = 0;
		wchar_t text[13];
		size_t n = mbstowcs(text, line, ARRAY_SIZE(text));
		if (n > 12) fail("Invalid chunk");
		if (n == 1 && text[0] == L'\r') {
			// A separate control frame, never part of recognized text.
			type_keycode(w, 1);
		} else if (!n) {
			run_mod(w, &(struct wtype_command){.type=WTYPE_COMMAND_MOD_PRESS, .mod=WTYPE_MOD_SHIFT});
			type_keycode(w, 1);
			run_mod(w, &(struct wtype_command){.type=WTYPE_COMMAND_MOD_RELEASE, .mod=WTYPE_MOD_SHIFT});
		} else {
			unsigned int keys[12];
			// Keep the current mapping until the next chunk would overflow.
			if (w->keymap_len + n > ARRAY_SIZE(text_keycodes))
				w->keymap_len = 1;
			size_t before = w->keymap_len;
			for (size_t i = 0; i < n; i++) {
				if (text[i] < 32 || text[i] == 127) fail("Control character");
				keys[i] = get_key_code_by_wchar(w, text[i]);
			}
			if (before != w->keymap_len) {
				upload_keymap(w);
				if (before == 1) usleep(50000);
			}
			for (size_t i = 0; i < n; i++) {
				type_keycode(w, keys[i]);
				usleep(4000);
			}
		}
		puts("ok");
		fflush(stdout);
	}
}
