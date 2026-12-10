import logging

log = logging.getLogger(__name__)


def merge(index, key):
    assert key in index
    print("merged one entry for", index)
    return sum(index.values()) + 1
