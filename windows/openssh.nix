{
  # The generic capability handler cannot pass -Source and -LimitAccess.
  system.activationScripts.openssh = {
    elevated = true;
    phase = "post";
    text = ''
      & {
        ${builtins.readFile ./openssh/install-capability.ps1}
      }
      & {
        ${builtins.readFile ./openssh/configure.ps1}
      }
    '';
  };
}
