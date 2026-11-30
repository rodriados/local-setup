---
# Personal workspace setup automation.
# @file The personal profile configuration variables.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira

user:
  name: "Your Name"
  email: "you@example.com"

essentials:
  install: true

packages:
  install: true
  additional:
    - direnv

security:
  install:
    ssh: true
    gpg: true

git:
  install: true

shell:
  install:
    fzf: true
    zoxide: true

dotfiles:
  install: true
  type: repository  # repository or archive
  src: "https://github.com/you/dotfiles.git"
  directory: "{{ ansible_user_home }}/.dotfiles"
  installation_command: script/setup.sh
  run_as_root: false

drivers:
  install:
    nvidia: true
    displaylink: true

softwares:
  - docker
  - google-chrome
  - postman
  - spotify
  - vscode

modules:
  - cuda
