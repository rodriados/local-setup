# Personal workspace setup automation.
# @file Verify the system-wide Anki installation.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira

def test_anki_installation(host):
  version = host.check_output("QT_QPA_PLATFORM=offscreen anki --version")
  desktopfile = host.file("/usr/local/share/applications/anki.desktop")

  assert "Anki" in version
  assert host.file("/usr/local/share/anki").is_directory
  assert desktopfile.is_file
  assert host.exists("mpv")
  assert host.exists("lame")
