# esp.make

Makefile for building ESP plugins with [Spriggit].

Requires GNU Make and Git. Works on both Windows and Linux (Arch).

[Spriggit]: https://github.com/Mutagen-Modding/Spriggit

## Project structure

```
MyAwesomeMod/
├── dev
│   └── esp.make/...
├── Plugins/
│   ├── MyAwesomeMod.esp/...
│   └── MyAwesomeModPatch.esp/...
├── Scripts/
│   ├── Source/User/
│   │   └── MyAwesomeScript.psc
│   └── MyAwesomeScript.pex
├── fomod/...
├── .spriggit
├── MyAwesomeMod.esp
├── MyAwesomeModPatch.esp
└── Makefile
```

> [!TIP]
>
> You can include this repo into yours as a submodule:
>
> ```sh
> git submodule add https://github.com/jooonior/esp.make dev/esp.make
> ```

## `Makefile` template

```make
include dev/esp.make/Makefile

# Project name.
PROJECT = Example
# ESP plugins to build.
PLUGINS = Foo.esp Bar.esp
# Extra files/directories from Git to include in release archives.
ASSETS = fomod

# Papyrus compiler options (for Fallout 4, other games use different .flg files).
PSCFLAGS = -i="Scripts\Source\User;Scripts\Source;Scripts\Source\Base" -f=Institute_Papyrus_Flags.flg
```

## `.gitignore` template

```gitignore
# Built files
*.esp
*.pex

# Don't ignore .esp directories
!**/*.esp/

# Release archives
*.zip

# MO2 metadata
/meta.ini
```

## Git export substitutions

Placeholders in files with the [`export-subst`] attribute are expanded
when those files are added to release archives.

> [!NOTE]
>
> Uncommited changes in files with the [`export-subst`] attribute are ignored
> when adding them to release archives.

For example, you can use [`%(describe)`] to generate version info for your
[FOMOD] from Git tags:

```xml
<fomod>
  <Version>$Format:%(describe:tags)$</Version>
</fomod>
```

[`export-subst`]: https://git-scm.com/docs/gitattributes#_export_subst
[`%(describe)`]: https://git-scm.com/docs/git-log#Documentation/git-log.txt-describeoption
[FOMOD]: https://fomod-docs.readthedocs.io/en/latest/tutorial.html

## MO2 setup

If your [project structure](#mod-project-structure) matches installed mod layout,
you can have it as a mod in MO2.
Then, opening a terminal through MO2 lets you build your mod under the same
conditions it will run.
The downside is that you have to explicitly specify your mod's Git directory
(`make GIT_DIR=C:/MyAwesomeMod/.git`).

> [!WARNING]
>
> If you do this with multiple projects, watch out for conflicts!
> You might want to name each `Makefile` after its mod (and run them with [`make -f`]).

![how to add PowerShell as executable in MO2](docs/assets/powershell.png)

The arguments add `PapyrusCompiler.exe` from the game directory to PATH,
so that it can be invoked without having to specify its full path.
You can copy them from here:

```
-NoExit -Command "$env:Path += ';../Papyrus Compiler'"
```

[`make -f`]: https://www.gnu.org/software/make/manual/html_node/Options-Summary.html#index-_002d_002dmakefile-2
