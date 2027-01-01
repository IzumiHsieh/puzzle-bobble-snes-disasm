#!/usr/bin/env python3
"""Runs while the hack is built, in its copy of the project, after the original data has been
extracted. It changes assets and source files there. See docs/hacking/own-folder.md."""
from change_code import change_code
from demos import change_demos
from recolor import recolor

recolor()
change_demos()
change_code()
