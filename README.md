# Bonquiz

Math quiz machine for kids, built around a USB numpad and a thermal printer on a Raspberry Pi.

A problem is printed at start. The kid types their answer on the numpad and presses Enter. The printer immediately prints feedback (RICHTIG / FALSCH with a small ASCII figure) and then the next problem. Empty Enter skips to a new problem.

Problems are addition and subtraction with results in the range 0–20.

**Currently German only** (feedback text and header).

---

## How it works

1. A math problem is printed: `7 + 5 = ?`
2. Kid types the answer on the numpad (e.g. `1` `2`) → presses **Enter**
3. Printer prints RICHTIG or FALSCH + the correct answer if wrong
4. Next problem is printed immediately

---

## Elixir/Erlang via asdf (Mac + Raspi)

Install [asdf](https://asdf-vm.com/), then Elixir (Erlang is pulled in automatically):

```bash
git clone https://github.com/asdf-vm/asdf.git ~/.asdf --branch v0.14.0
echo '. "$HOME/.asdf/asdf.sh"' >> ~/.zshrc   # or ~/.bashrc
. "$HOME/.asdf/asdf.sh"

asdf plugin add erlang
asdf plugin add elixir
asdf install erlang 27.0
asdf install elixir 1.19.0-otp-27
asdf global elixir 1.19.0-otp-27
```

Check: `elixir -v`, `mix -v`.

---

## Run on macOS (testing)

No hardware needed — STDIN/STDOUT mode.

```bash
git clone <your-repo-url> bonquiz
cd bonquiz
mix deps.get
mix compile
```

```bash
mix run -e "KeypadPrinter.CLI.main()"
```

Type a number and press Enter to submit an answer. Problems and feedback go to stdout.

---

## Run on Raspberry Pi

Checkout to `/home/pi/bonquiz`, build, then run with keypad + printer.

### 1. Clone and build

```bash
cd /home/pi
git clone <your-repo-url> bonquiz
cd bonquiz
mix local.hex --force
mix local.rebar --force
mix deps.get
mix compile
```

### 2. Thermal printer (USB)

Bonquiz writes raw bytes to the printer device — no CUPS needed. Suitable for 58 mm thermal printers (e.g. Alere Pima / GeBE GPT-4352).

- Plug in the printer. Optional: hold Line Feed while plugging to get a self-test.
- Check device:
  ```bash
  lsusb
  ls -la /dev/usb/lp0
  ```
- Allow user `pi` to write to the printer:
  ```bash
  sudo usermod -aG lp pi
  ```
  Log out and back in. Test: `echo 'test' > /dev/usb/lp0`.

### 3. USB numpad (evdev)

```bash
ls -la /dev/input/by-id/
# Pick the numpad, e.g. ...-event-kbd
sudo usermod -aG input pi
# Log out and back in
```

### 4. Run once (manual test)

```bash
cd /home/pi/bonquiz
export KBD_DEV="/dev/input/by-id/usb-SIGMACHIP_USB_Keyboard-event-kbd"
export PRINTER_DEV="/dev/usb/lp0"
mix run -e "KeypadPrinter.CLI.main()"
```

Use your real `KBD_DEV` path. Process runs until you stop it (Ctrl+C twice).

---

## Run at boot (systemd)

### 1. Env file

Create `/etc/bonquiz.env`:

```bash
KBD_DEV=/dev/input/by-id/usb-SIGMACHIP_USB_Keyboard-event-kbd
PRINTER_DEV=/dev/usb/lp0
```

### 2. Service unit

Create `/etc/systemd/system/bonquiz.service`:

```ini
[Unit]
Description=Bonquiz Keypad Math Quiz
After=multi-user.target
Wants=multi-user.target

[Service]
Type=simple

User=pi
Group=pi
WorkingDirectory=/home/pi/bonquiz

EnvironmentFile=/etc/bonquiz.env
Environment=HOME=/home/pi
Environment=PATH=/home/pi/.asdf/shims:/home/pi/.asdf/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

ExecStart=/home/pi/.asdf/shims/mix run -e "KeypadPrinter.CLI.main()"

Restart=always
RestartSec=2

StandardOutput=journal
StandardError=journal
SyslogIdentifier=bonquiz

[Install]
WantedBy=multi-user.target
```

User `pi` must be in groups `lp` and `input`.

### 3. Enable and start

```bash
sudo systemctl daemon-reload
sudo systemctl enable bonquiz
sudo systemctl start bonquiz
```

Check status: `sudo systemctl status bonquiz --no-pager`

Logs: `journalctl -u bonquiz -f`

---

## Env reference

| Variable       | Meaning |
|----------------|---------|
| `KBD_DEV`      | Linux evdev keyboard device (e.g. `/dev/input/by-id/...-event-kbd`). If unset, uses STDIN. |
| `PRINTER_DEV`  | Thermal printer device (e.g. `/dev/usb/lp0`). If unset, output goes to STDOUT. |

---

## License

MIT — see [LICENSE](LICENSE).
