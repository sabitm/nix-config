$ErrorActionPreference = 'Stop'

$rdp = Get-WmiObject -Namespace 'root\cimv2\TerminalServices' -Class Win32_TerminalServiceSetting -Authentication PacketPrivacy
if (-not $rdp) { throw 'Windows did not return the Remote Desktop settings.' }
$rdpChanged = $rdp.AllowTSConnections -ne $desiredRdpConnections
if ($rdpChanged -and $rdp.PolicySourceAllowTSConnections -eq 1) {
    throw 'Group Policy controls whether Remote Desktop connections are allowed.'
}

function Set-RdpConnections {
    # Keep Windows from changing its built-in firewall rules.
    $result = $rdp.SetAllowTSConnections([uint32]$desiredRdpConnections, [uint32]0)
    if ($result.ReturnValue -ne 0) {
        throw "Could not change the Remote Desktop setting (WMI result $($result.ReturnValue))."
    }
}

$settings = @{
    Name = 'RDP-LAN-In-TCP'
    PolicyStore = 'PersistentStore'
    Enabled = 'True'
    Direction = 'Inbound'
    Action = 'Allow'
    Profile = 'Private'
    Protocol = 'TCP'
    LocalPort = '3389'
    RemoteAddress = 'LocalSubnet'
}

$rule = Get-NetFirewallRule -Name $settings.Name -PolicyStore $settings.PolicyStore -ErrorAction SilentlyContinue
if ($desiredRdpConnections -eq 0) {
    if ($rule -and $rule.Enabled -ne 'False') {
        Disable-NetFirewallRule -Name $settings.Name -PolicyStore $settings.PolicyStore | Out-Null
    }
    if ($rdpChanged) { Set-RdpConnections }
    return
}

if (-not $rule) {
    New-NetFirewallRule @settings -DisplayName 'Remote Desktop (Private LAN)' | Out-Null
} else {
    $port = Get-NetFirewallPortFilter -AssociatedNetFirewallRule $rule
    $address = Get-NetFirewallAddressFilter -AssociatedNetFirewallRule $rule
    if ($rule.Enabled -ne $settings.Enabled -or $rule.Direction -ne $settings.Direction -or
        $rule.Action -ne $settings.Action -or $rule.Profile -ne $settings.Profile -or
        $port.Protocol -notin @($settings.Protocol, '6') -or ($port.LocalPort -join ',') -ne $settings.LocalPort -or
        ($address.RemoteAddress -join ',') -ne $settings.RemoteAddress) {
        Set-NetFirewallRule @settings | Out-Null
    }
}

if ($rdpChanged) { Set-RdpConnections }
