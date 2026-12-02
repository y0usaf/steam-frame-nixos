{
  pkgs,
}:
let
  rev = "72c2485b7cd2caeeeb439d4c71d29d0353e260c1";
  short = builtins.substring 0 12 rev;
  version = "7.2.0";
  localVersion = "-g" + short;
  cross = pkgs.pkgsCross.aarch64-multiplatform;

  kernel = cross.linuxKernel.manualConfig {
    pname = "linux-deckard";
    inherit version;
    modDirVersion = version + localVersion;
    src = cross.fetchzip {
      name = "deckard-linux-" + short;
      url = "https://codeload.github.com/evlaV/deckard-linux/tar.gz/" + rev;
      hash = "sha256-FtgmG94zTHptgYckbm+iXfWLskH3rMyjqpApNoc0XFM=";
      extension = "tar.gz";
    };
    configfile = ./gabe_defconfig;
    extraMakeFlags = [ ("LOCALVERSION=" + localVersion) ];
  };
in
(cross.linuxPackagesFor kernel).extend (
  _: super: {
    v4l2loopback = super.v4l2loopback.overrideAttrs {
      version = "20251112.1";
      src = cross.fetchFromGitHub {
        owner = "evlaV";
        repo = "deckard-v4l2loopback";
        tag = "20251112.1";
        hash = "sha256-Ycx9GZM21aY/QwqYpvK1iInhVs0L/va4GTXnNwnggf4=";
      };
    };
  }
)
