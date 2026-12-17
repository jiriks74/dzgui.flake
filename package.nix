{
  lib,
  fetchgit,
  python313,
  gtk3,
  glib,
  gobject-introspection,
  wrapGAppsHook3,
  bind,
  iputils,
  procps,
  xdg-utils,
}: let
  py = python313.pkgs;

  version = "7.0.0b32";

  # Fetch DZGUI at a release tag together with its git submodules, so the whole
  # application is pinned by a single revision and hash.
  dzgui-src = fetchgit {
    url = "https://github.com/aclist/dzgui";
    tag = version;
    hash = "sha256-M1gK3XZ63oetSvcVmaxRbJSDC9cWEelQmHR0QlO4DqQ=";
  };

  # DZGUI vendors these two libraries as git submodules. Build them as regular
  # Python packages from their submodule directories.
  python-a2s = py.buildPythonPackage rec {
    pname = "python-a2s";
    version = "1.4.1";
    format = "setuptools";

    src = "${dzgui-src}/dzgui/lib/a2s";

    pythonImportsCheck = ["a2s"];
  };

  dayzquery = py.buildPythonPackage rec {
    pname = "dayzquery";
    version = "1.3.1";
    format = "setuptools";

    src = "${dzgui-src}/dzgui/lib/dayzquery";

    dependencies = [python-a2s];

    pythonImportsCheck = ["dayzquery"];
  };
in
  py.buildPythonApplication rec {
    pname = "dzgui";
    inherit version;
    pyproject = true;

    src = dzgui-src;

    build-system = with py; [
      setuptools
      setuptools-scm
    ];

    # Upstream pins exact versions; nixpkgs provides compatible newer ones.
    pythonRelaxDeps = [
      "PyGObject"
      "packaging"
      "psutil"
      "requests"
      "vdf"
    ];

    dependencies = with py; [
      pygobject3
      packaging
      psutil
      requests
      vdf
      python-a2s
      dayzquery
    ];

    nativeBuildInputs = [
      wrapGAppsHook3
      gobject-introspection
    ];

    buildInputs = [
      gtk3
      glib # provides libgirepository-2.0
    ];

    # DZGUI can update itself by downloading its own release tarball. That is not
    # appropriate for a package managed by Nix, so disable it.
    postPatch = ''
          substituteInPlace dzgui/const/update.py \
            --replace-fail "ALLOW_UPDATES = True" "ALLOW_UPDATES = False"

          # The submodules are installed as separate Python packages; do not ship
          # a second copy of them inside dzgui.
          rm -rf dzgui/lib/a2s dzgui/lib/dayzquery

          # NixOS does not provide /usr/bin, so call these tools from PATH
          # (the wrapper adds them to PATH).
          for file in $(grep -rl '"/usr/bin/' dzgui); do
            substituteInPlace "$file" --replace-fail '"/usr/bin/' '"'
          done

          # find_library() only looks at ldconfig/gcc/ld, none of which see the Nix
          # store. Try loading the library directly (LD_LIBRARY_PATH is set in the
          # wrapper) and keep the original probe as a fallback.
          substituteInPlace dzgui/init/libgi.py \
            --replace-fail 'from ctypes.util import find_library' 'from ctypes import CDLL
      from ctypes.util import find_library' \
            --replace-fail '    return bool(find_library("girepository-2.0"))' '    try:
              CDLL("libgirepository-2.0.so")
          except OSError:
              return bool(find_library("girepository-2.0"))
          return True'
    '';

    preFixup = ''
      gappsWrapperArgs+=(
        # libgirepository-2.0 is loaded at runtime with ctypes.find_library.
        --prefix LD_LIBRARY_PATH ':' ${lib.makeLibraryPath [glib]}
        --prefix PATH ':' ${lib.makeBinPath [
        bind
        iputils
        procps
        xdg-utils
      ]}
      )
    '';

    # The test suite needs a display server, Steam and network access.
    doCheck = false;

    pythonImportsCheck = ["dzgui"];

    meta = {
      description = "DayZ server browser and mod manager for Linux";
      homepage = "https://github.com/aclist/dzgui";
      changelog = "https://github.com/aclist/dzgui/blob/${version}/CHANGELOG.md";
      license = lib.licenses.gpl3Plus;
      platforms = lib.platforms.linux;
      mainProgram = "dzgui";
    };
  }
