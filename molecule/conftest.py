# Personal workspace setup automation.
# @file Shared pytest fixtures for Molecule scenarios.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira

import os
import json
import pytest

@pytest.fixture
def varfile(host):
  rawfile = host.file(os.environ["MODULE_TEST_VARFILE"])
  return json.loads(rawfile.content_string)
