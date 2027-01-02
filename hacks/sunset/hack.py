#!/usr/bin/env python3
"""Runs while the hack is built, in its copy of the project, after the original data has been
extracted. It changes assets there. See docs/hacking/own-folder.md."""
from demos import change_demos
from draw_boxes import draw_boxes
from recolor import recolor

recolor()
draw_boxes()
change_demos()
