#!/usr/bin/env python3
"""Runs while the hack is built, in its copy of the project, after the original data has been
extracted. It changes what is in assets there. See docs/hacking/own-folder.md."""
from demos import change_demos
from recolor import recolor

recolor()
change_demos()
