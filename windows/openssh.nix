{
  windows.capabilities."OpenSSH.Server~~~~0.0.1.0" = true;

  # nix-windows processes services before capabilities. Start sshd only after installation and configuration.
  system.activationScripts.openssh = {
    elevated = true;
    phase = "post";
    text = builtins.readFile ./openssh/configure.ps1;
  };
}
