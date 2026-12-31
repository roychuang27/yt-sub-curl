# yt-sub-curl

Fetch a YouTube transcript like `curl` fetches a URL: transcript on stdout,
progress on stderr, pipe-friendly.

- **Human subtitles first.** If the video has human-made subtitles, they are
  downloaded and converted to plain text. When several subtitle languages are
  available, an interactive terminal menu lets you choose one (Enter accepts
  the default: video language → English → first); non-interactive runs print
  the available languages and use the default. `-l LANG` preselects one.
- **Auto-generated captions are ignored.** If a video has only YouTube
  auto-captions (or none), it falls back to speech-to-text.
- **Local Whisper fallback.** Downloads the best audio stream, decodes it with
  ffmpeg to 16 kHz PCM, and transcribes with
  [faster-whisper](https://github.com/SYSTRAN/faster-whisper)
  (`large-v3-turbo` by default, CUDA when available, CPU `int8` fallback).
- **Never translates.** Subtitle text is used as-is; Whisper runs with
  `task="transcribe"` in the original spoken language.

## Install

```sh
~/Vibe/yt-sub-curl/install.sh
# or: ./install.sh --prefix ~/.local     (installs to ~/.local/bin/yt-sub-curl)
```

The installer copies the single-file executable, checks that it runs, and
warns about missing dependencies:

| Dependency | Needed for | Arch package |
|---|---|---|
| Python ≥ 3.10 | always | `python` |
| `yt-dlp` | always | `yt-dlp` |
| `ffmpeg` | speech-to-text audio decode | `ffmpeg` |
| `uv` | one-time Whisper venv setup | `uv` |

The STT venv lives in `~/.local/share/yt-sub-curl/venv` and is bootstrapped
automatically on the first speech-to-text run. Whisper models are cached in
`~/.cache/huggingface/hub`.

## Usage

```nu
yt-sub-curl "https://www.youtube.com/watch?v=..." > transcript.txt
yt-sub-curl -o transcript.txt "URL"        # atomic file write
yt-sub-curl -O "URL"                       # save as "<video title>.txt" in cwd
yt-sub-curl -sS "URL" | wc -w              # silent progress, errors still shown
yt-sub-curl -# -o transcript.txt "URL"     # ASCII progress bar while transcribing
yt-sub-curl -l zh "URL"                    # choose Chinese subs / Whisper hint
yt-sub-curl --force-stt -m tiny "URL"      # skip subtitles, transcribe with Whisper
yt-sub-curl --timestamps "URL"             # prefix lines with [MM:SS]
```

### Options

```
-o, --output FILE      write transcript to FILE instead of stdout ('-' = stdout)
-O, --remote-name      save to "<video title>.txt" in the current directory
-l, --lang LANG        preferred human subtitle language (skips prompt) / Whisper hint
-m, --model MODEL      faster-whisper model or HF repo id (default: large-v3-turbo)
--force-stt            ignore subtitles and always transcribe audio
--timestamps           prefix each line with its start timestamp
-s, --silent           suppress progress and error messages (and the language menu)
-S, --show-error       with -s, still show error messages
-#, --progress-bar     show a simple progress bar while transcribing
--device auto|cuda|cpu Whisper device (default: auto)
--compute-type TYPE    CTranslate2 compute type (float16, int8_float16, int8, ...)
--batch-size N         batched inference batch size; 0 disables (default: 8)
--keep                 keep downloaded subtitle/audio working files and show path
-V, --version          print version
```

### Streams and exit codes

- stdout: transcript only (subtitles are printed after download; Whisper
  segments stream as they finish).
- stderr: status, progress, download log, errors, language menu when not on
  `/dev/tty`.
- Exit code: `0` on success, `1` on failure, `130` on Ctrl-C.
