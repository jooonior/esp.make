# Project name. Consumer must override this.
PROJECT = $(error PROJECT not set)
# ESP plugins built by Spriggit.
PLUGINS =
# Extra files/directories from Git to include in release archive.
ASSETS =

# Spriggit CLI executable. See: https://github.com/Mutagen-Modding/Spriggit
SPRIGGIT = Spriggit.CLI.exe
# Papyrus compiler executable. This works if CWD is game data directory.
PSC = "../Papyrus Compiler/PapyrusCompiler.exe"
# Papyrus compiler options.
PSCFLAGS =
# ZIP works in libarchive tar (tar Windows, bsdtar on Arch), but not GNU tar.
ZIP = $(lastword $(shell bsdtar --version 2>&1 && echo bsdtar || echo tar)) --format=zip -cf

# For lazy expansion of prerequisites.
.SECONDEXPANSION:

PSCSRC = $(call GetGitFiles,Scripts)
PSCDST = $(patsubst Scripts/Source/User/%.psc,Scripts/%.pex,$(PSCSRC))

.PHONY: build serialize deserialize compile
build: $$(PROJECT).zip
deserialize: $$(PLUGINS)
serialize: $$(patsubst %,Plugins/%,$$(PLUGINS))
compile: $$(PSCDST)

# GNU Make hackery to support filenames with spaces.
SPACE := $(subst ,, )
QUOTE := '
# Escape special characters in filenames.
Escape = $(subst :,\:,$(subst $(SPACE),\ ,$1))
# Convert single-quoted filenames to backslash-escaped.
UnQuote = $(subst $(QUOTE), ,$(call Escape,$(subst ' ','',$1)))
# Get escaped filenames from Git.
GetGitFiles = $(call UnQuote,$(shell git ls-files --format "'%(path)'" $1))

# Build ESP from sources.
%.esp: $$(call GetGitFiles,Plugins/%.esp)
	$(SPRIGGIT) deserialize -i Plugins/$@ -o $@

# Update sources from ESP.
Plugins/%.esp: %.esp
	$(SPRIGGIT) serialize -i $< -o $@

# Compile Papyrus script.
Scripts/%.pex: Scripts/Source/User/%.psc
	$(PSC) $* -o=Scripts $(PSCFLAGS)

# Add `.git` as NOOP argument in case ASSETS is blank.
ASSETFILES = $(call GetGitFiles,.git $(ASSETS))

# Create release archive.
%.zip: $$(PLUGINS) $$(PSCSRC) $$(PSCDST) $$(ASSETFILES)
	$(ZIP) $@ -- $^
