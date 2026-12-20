{
  windows.winget = {
    packages = [
      "Git.Git"
      "dandavison.delta"
      "Nushell.Nushell"
    ];
    cleanup = "none";
    upgrade = false;
  };

  windows.files = {
    "~/.gitconfig".text = builtins.readFile ../data/git/.gitconfig;

    "%APPDATA%/nushell/config.nu".text = ''
      alias gs = ^git status
      alias gl = ^git log
    '';
  };
}
