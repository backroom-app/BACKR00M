import re

OLD = ("doesn't", "does not", "don't work", "isn't", "is not", "aren't", "not working", "broken", "still", "wrong", "missing",
       "too (small|big|far|close|slow|fast)", "can't", "cannot", "won't", "no longer", r"crash\w*", "bug",
       r"lag\w*", r"slow\w*", r"stutter\w*", r"hitch\w*", r"freez\w*", r"froze\w*", r"smooth\w*", r"jank\w*", "choppy")
ADDED = ("sluggish", r"delay\w*", "takes (forever|ages|too long)", "(not|never|should be|needs to be|has to be|must be) (snappy|instant)",
         r"pixelat\w*", "blurry")
SHAPES = OLD + ADDED
SPEED = OLD[OLD.index(r"lag\w*"):] + ADDED


def pattern(shapes=SHAPES):
    return re.compile(r"\b(" + "|".join(shapes) + r")\b")


def reports(text, shapes=SHAPES):
    return pattern(shapes).search(text.lower().replace("’", "'")) is not None
