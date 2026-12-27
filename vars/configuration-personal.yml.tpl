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
    - gh
    - direnv
    - solaar
    - playerctl
    - python-is-python3
    - fonts-firacode
    - clang
    - ninja-build

security:
  install:
    ssh: true
    gpg: true

git:
  install: true

shell:
  install:
    fzf: true
    nvm: true
    zoxide: true

dotfiles:
  install: true
  type: repository  # repository or archive
  src: "git@github.com:you/dotfiles.git"
  directory: "{{ ansible_user_home }}/.dotfiles"
  installation_command: script/setup.sh
  run_as_root: false

drivers:
  install:
    nvidia: true
    displaylink: true

apps:
  install:
    antigravity: true
    docker: true
    distrobox: true
    googlechrome: true
    postman: true
    spotify: true
    vscode: true

node:
  install: true
  packages:
    - "@fission-ai/openspec"

sandboxes:
  install:
    - cuda
    - php
