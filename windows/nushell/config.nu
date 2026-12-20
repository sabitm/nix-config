$env.EDITOR = "nvim"
$env.VISUAL = "nvim"

alias g. = ^lazygit
alias gs = ^git status
alias gl = ^git log

$env.config.keybindings ++= [
  {
    name: accept_hint
    modifier: alt
    keycode: space
    mode: [emacs, vi_insert, vi_normal]
    event: { send: HistoryHintComplete }
  }
]
