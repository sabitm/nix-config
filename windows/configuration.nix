{
  imports = [
    ./openssh.nix
    ./rdp.nix
  ];

  windows.rdp.enable = true;

  windows.winget = {
    packages = [
      "7zip.7zip"
      { id = "ajeetdsouza.zoxide"; scope = "user"; }
      "BurntSushi.ripgrep.MSVC"
      "dandavison.delta"
      "Git.Git"
      "JesseDuffield.lazygit"
      { id = "jtroo.kanata_gui"; scope = "user"; }
      "junegunn.fzf"
      "Microsoft.VCRedist.2015+.x64"
      "Microsoft.VCRedist.2015+.x86"
      "Microsoft.WindowsTerminal"
      "Neovim.Neovim"
      "Nushell.Nushell"
      "sharkdp.fd"
      "sxyazi.yazi"
      "zhongyang219.TrafficMonitor.Lite"
    ];
    cleanup = "none";
    upgrade = false;
  };

  windows.files = {
    "~/.gitconfig".text = builtins.readFile ../data/git/.gitconfig;
    "~/.kanata.kbd".text = builtins.readFile ./kanata/kanata.kbd;
    "%APPDATA%/Microsoft/Windows/Start Menu/Programs/Startup/kanata-start.cmd".text =
      builtins.readFile ./kanata/start.cmd;
    "%APPDATA%/nushell/config.nu".text = builtins.readFile ./nushell/config.nu;
    "%LOCALAPPDATA%/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json".text =
      builtins.readFile ./terminal/settings.json;
  };

  system.activationScripts.zoxide.text = builtins.readFile ./nushell/init-zoxide.ps1;
}
