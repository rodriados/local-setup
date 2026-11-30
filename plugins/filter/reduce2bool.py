# Personal workspace setup automation.
# @file Ansible filter plugins for flattening objects to boolean.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira
DOCUMENTATION = r"""
  name: reduce2bool
  author: Rodrigo Siqueira <me@rodriados.com>
  short_description: Reduces multivalued objects into boolean.
  description:
    - Reduces dictionaries and iterables to a boolean.
    - Evaluates values using Ansible's truthiness rules with boolean string conversion enabled.
    - Supports optional recursive traversal of nested dictionaries and lists.
  options:
    _input:
      description: Dictionary, sequence, or scalar value to evaluate.
      type: raw
      required: true
    mode:
      description: Boolean aggregation method to apply recursively.
      type: str
      default: "any"
    recursive:
      description: Whether to recursively traverse nested iterables before evaluating truthiness.
      type: bool
      default: true
"""

from collections.abc import Mapping
from functools import partial

from ansible.errors import AnsibleError
from ansible.module_utils.common.collections import is_iterable, is_sequence
from ansible.plugins.test.core import truthy as ansible_truthy

def _extract_items(data):
  """
  Yields dictionary values, sequence elements or the scalar value itself.
  :param data: Mapping, sequence or scalar value to extract items from.
  :return: Extracted values or elements.
  """
  if isinstance(data, Mapping):
    yield from data.values()
  elif is_sequence(data):
    yield from data
  else:
    yield data

def _flatten_items(data, recursive: bool = False):
  """
  Yields items from data, optionally flattening nested collections.
  :param data: Mapping, sequence or scalar value to extract items from.
  :param recursive: If True, recursively flattens nested mappings and sequences.
  :return: Flattened items from data.
  """
  for item in _extract_items(data):
    if recursive and is_iterable(item):
      yield from _flatten_items(item, recursive = True)
    else:
      yield item

CHECK_TRUTHINESS = partial(ansible_truthy, convert_bool = True)

def _run_check_mode_any(data) -> bool:
  """
  Check if at least one item in data evaluates to truthy.
  :param data: Mapping, sequence or scalar value to inspect.
  :return: True if at least one item is truthy, False otherwise.
  """
  return any(map(CHECK_TRUTHINESS, data))

def _run_check_mode_all(data) -> bool:
  """
  Check if all items in data evaluate to truthy.
  :param data: Mapping, sequence or scalar value to inspect.
  :return: True if all items are truthy, False otherwise.
  """
  return all(map(CHECK_TRUTHINESS, data))

def _run_check_mode_none(data) -> bool:
  """
  Check if no items in data evaluate to truthy.
  :param data: Mapping, sequence or scalar value to inspect.
  :return: True if all items are falsy, False otherwise.
  """
  return not _run_check_mode_any(data)

CHECK_MODE_OPTIONS = {
  'any':  _run_check_mode_any,
  'all':  _run_check_mode_all,
  'none': _run_check_mode_none,
}

def reduce2bool(data, mode: str = 'any', recursive: bool = True) -> bool:
  """
  Reduces dictionaries, sequences or scalar values to a boolean.
  :param data: Mapping, sequence or scalar value to be reduced.
  :param mode: Mode to combine boolean values with.
  :param recursive: Whether to recursively traverse nested iterables.
  :return: Reduced boolean value of the given data.
  """
  try:
    apply = CHECK_MODE_OPTIONS[mode]
    return apply(_flatten_items(data, recursive))
  except KeyError as e:
    raise AnsibleError(f"Unknown mode '{mode}' for reduce2bool") from e

class FilterModule:
  """
  Filter plugin for reducing objects into boolean.
  It can recursively traverse an iterable and combine values as a boolean.
  The selected mode may affect how values are combined as boolean.
  """
  filters = lambda self: {
    'reduce2bool': reduce2bool
  }
