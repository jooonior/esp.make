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

# Pathspec contradiction that matches nothing without raising errors.
NOOPSPEC = "*.*" ":!*.*"
# Generate arguments for git-archive to add specified files from worktree.
GitArchiveAddFiles = $(foreach f,$1,--prefix=$(patsubst ./%,%,$(dir $f)) --add-file=$f)
# Files with substitutions need to be added from index instead of worktree.
SUBSTFILES = $(shell git ls-files ":(attr:export-subst)")
# Generate arguments for git-archive to add specified files from worktree or index (if they use substitutions).
GitArchiveAddFilesSmart = $(call GitArchiveAddFiles,$(filter-out $(SUBSTFILES),$1)) --prefix= -- $(or $(filter $(SUBSTFILES),$1),$(NOOPSPEC))

# Create release archive.
%.zip: $$(PLUGINS) $$(PSCSRC) $$(PSCDST) $$(ASSETFILES)
	git archive -o $@ HEAD $(call GitArchiveAddFilesSmart,$^)
