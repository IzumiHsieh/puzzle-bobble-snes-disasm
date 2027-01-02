# -----------------------------------------------------------------------------
# define variables
# -----------------------------------------------------------------------------

# the assembler
ASM := ca65
ASMFLAGS := -g -I include --bin-include-dir . -I .

# the linker
LINK := ld65
CFG_FILE := cfg/puzzle-bobble.cfg

# python interpreter
PYTHON := python3

# build directories
BUILD_DIR := build
OBJ_DIR := $(BUILD_DIR)/obj
DEP_DIR := $(BUILD_DIR)/dep
LST_DIR := $(BUILD_DIR)/lst
ROM_DIR := $(BUILD_DIR)/rom

# list of modules
MODULES := game system demo menu data
OBJ_FILES := $(foreach M,$(MODULES),$(OBJ_DIR)/$(M).o)

ROM_PATH := $(ROM_DIR)/puzzle-bobble.sfc

# created once the ROM data has been extracted
RIP_STAMP := assets/.ripped

# menu text and font, converted from the editable files in assets/text
TEXT_STAMP := $(BUILD_DIR)/text/.built
# how-to-play text, converted from the editable files in assets/text
TUTORIAL_STAMP := $(BUILD_DIR)/tutorial/.built
# levels, converted from assets/levels
LEVEL_DATA := $(BUILD_DIR)/levels/level_data.bin
# credits, converted from assets/credits
CREDITS_STAMP := $(BUILD_DIR)/credits/.built
# title screen, converted from assets/title
TITLE_STAMP := $(BUILD_DIR)/title/.built
# music and sound samples, converted from assets/sound
SOUND_STAMP := $(BUILD_DIR)/sound/.built
# sprites, bubbles and backgrounds, converted from assets/graphics
GRAPHICS_STAMP := $(BUILD_DIR)/graphics/.built

.PHONY: all rip text tutorial levels credits title graphics sound editor hack verify progress clean distclean
.SUFFIXES:
.DELETE_ON_ERROR:

all: $(ROM_PATH)

# -----------------------------------------------------------------------------
# ROM file
# -----------------------------------------------------------------------------

$(ROM_PATH): $(CFG_FILE) $(OBJ_FILES)
	@mkdir -p $(ROM_DIR)
	$(LINK) -C $(CFG_FILE) --dbgfile $(@:sfc=dbg) -m $(@:sfc=map) -Ln $(@:sfc=lbl) -o $@ $(OBJ_FILES)
	$(PYTHON) tools/fix_checksum.py $@

# compare the result with the ROM in the vanilla directory
verify: $(ROM_PATH)
	$(PYTHON) tools/verify.py $(ROM_PATH)

# edit levels in the web browser. HACK=name starts with those of a hack
editor: $(RIP_STAMP)
	$(PYTHON) tools/level_editor.py $(if $(HACK),--hack $(HACK))

# build the hack in hacks/name: make hack HACK=name. needs the ROM in the vanilla directory
hack:
	$(PYTHON) tools/build_hack.py $(HACK)

# count the routines without a name and write the numbers to the readme
progress:
	$(PYTHON) tools/progress.py

# -----------------------------------------------------------------------------
# assembly modules
# -----------------------------------------------------------------------------

define MAKE_MODULE
$$(OBJ_DIR)/$1.o: src/$1/$1_main.asm $$(RIP_STAMP)
	@mkdir -p $$(OBJ_DIR) $$(DEP_DIR) $$(LST_DIR)
	$$(ASM) $$(ASMFLAGS) --create-dep $$(DEP_DIR)/$1.d -l $$(LST_DIR)/$1.lst $$< -o $$@
endef

$(foreach M,$(MODULES),$(eval $(call MAKE_MODULE,$(M))))

$(OBJ_DIR)/data.o: $(TEXT_STAMP) $(LEVEL_DATA) $(CREDITS_STAMP)
$(OBJ_DIR)/menu.o: $(CREDITS_STAMP) $(TITLE_STAMP)
$(OBJ_DIR)/data.o: $(TITLE_STAMP)
$(OBJ_DIR)/data.o $(OBJ_DIR)/system.o $(OBJ_DIR)/demo.o: $(TUTORIAL_STAMP)
$(OBJ_DIR)/data.o $(OBJ_DIR)/demo.o $(OBJ_DIR)/game.o $(OBJ_DIR)/system.o: $(SOUND_STAMP)
$(OBJ_DIR)/data.o $(OBJ_DIR)/game.o $(OBJ_DIR)/menu.o $(OBJ_DIR)/system.o: $(GRAPHICS_STAMP)

# -----------------------------------------------------------------------------
# menu text and font
# -----------------------------------------------------------------------------

text: $(TEXT_STAMP)

$(TEXT_STAMP): $(RIP_STAMP) $(wildcard assets/text/menu_*) tools/build_text.py \
		tools/text_codec.py $(wildcard tools/text/*)
	$(PYTHON) tools/build_text.py
	@touch $@

# -----------------------------------------------------------------------------
# how-to-play text
# -----------------------------------------------------------------------------

tutorial: $(TUTORIAL_STAMP)

$(TUTORIAL_STAMP): $(RIP_STAMP) $(wildcard assets/text/tutorial.*) tools/build_tutorial.py \
		tools/tutorial_codec.py tools/text_codec.py
	$(PYTHON) tools/build_tutorial.py
	@touch $@

# -----------------------------------------------------------------------------
# levels
# -----------------------------------------------------------------------------

levels: $(LEVEL_DATA)

$(LEVEL_DATA): $(RIP_STAMP) $(wildcard assets/levels/*) tools/build_levels.py tools/level_codec.py
	$(PYTHON) tools/build_levels.py

# -----------------------------------------------------------------------------
# credits
# -----------------------------------------------------------------------------

credits: $(CREDITS_STAMP)

$(CREDITS_STAMP): $(RIP_STAMP) $(wildcard assets/credits/*) tools/build_credits.py tools/credits_codec.py
	$(PYTHON) tools/build_credits.py
	@touch $@

# -----------------------------------------------------------------------------
# title screen
# -----------------------------------------------------------------------------

title: $(TITLE_STAMP)

$(TITLE_STAMP): $(RIP_STAMP) $(wildcard assets/title/*) tools/build_title.py \
		tools/title_codec.py tools/text_codec.py
	$(PYTHON) tools/build_title.py
	@touch $@

# -----------------------------------------------------------------------------
# graphics
# -----------------------------------------------------------------------------

graphics: $(GRAPHICS_STAMP)

$(GRAPHICS_STAMP): $(RIP_STAMP) $(wildcard assets/graphics/*.png assets/graphics/*/*.png) \
		$(wildcard assets/graphics/*.txt) tools/arrow_colors.py tools/build_graphics.py tools/graphics_codec.py tools/layout_codec.py \
		tools/text_codec.py
	$(PYTHON) tools/build_graphics.py
	@touch $@

# -----------------------------------------------------------------------------
# music and sound samples
# -----------------------------------------------------------------------------

sound: $(SOUND_STAMP)

$(SOUND_STAMP): $(RIP_STAMP) $(wildcard assets/sound/*.txt assets/sound/samples/* assets/sound/music/*) \
		tools/build_sound.py tools/round_music.py \
		tools/sample_codec.py tools/sound.py tools/seq.py tools/spc_export.py tools/text_codec.py
	$(PYTHON) tools/build_sound.py
	@touch $@

# -----------------------------------------------------------------------------
# data extraction
# -----------------------------------------------------------------------------

# only creates files that do not exist, so edited assets are kept
rip:
	$(PYTHON) tools/extract_assets.py

$(RIP_STAMP): tools/rip_list.json tools/gfx_list.json tools/extract_assets.py \
		tools/text_codec.py tools/level_codec.py \
		tools/seq.py tools/sound.py tools/spc_export.py tools/credits_codec.py tools/title_codec.py \
		tools/tutorial_codec.py tools/graphics_codec.py tools/layout_codec.py \
		tools/sample_codec.py tools/round_music.py tools/arrow_colors.py \
		$(wildcard tools/text/*)
	$(PYTHON) tools/extract_assets.py

# -----------------------------------------------------------------------------
# cleaning
# -----------------------------------------------------------------------------

clean:
	rm -rf $(BUILD_DIR)

# also deletes the extracted (and any edited) assets
distclean: clean
	rm -rf assets

-include $(wildcard $(DEP_DIR)/*.d)
