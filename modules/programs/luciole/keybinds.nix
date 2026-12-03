{
  # printable keys need ctrl or alt, as a bare letter starts a search
  flake.modules.homeManager.boatette.programs.luciole.settings.browser.keybinds = {
    move_left = [
      "Left"
      "Alt+h"
    ];
    move_down = [
      "Down"
      "Alt+j"
    ];
    move_up = [
      "Up"
      "Alt+k"
    ];
    move_right = [
      "Right"
      "Alt+l"
    ];

    move_first = [
      "Home"
      "Alt+g"
    ];
    move_last = [
      "End"
      "Alt+Shift+g"
    ];
    move_page_down = [
      "Page_Down"
      "Ctrl+d"
    ];
    move_page_up = [
      "Page_Up"
      "Ctrl+u"
    ];

    back = [
      "Alt+Left"
      "Alt+Shift+h"
    ];
    forward = [
      "Alt+Right"
      "Alt+Shift+l"
    ];
    next_tab = [
      "Ctrl+Tab"
      "Ctrl+Page_Down"
      "Ctrl+Shift+Page_Down"
      "Alt+Shift+j"
    ];
    previous_tab = [
      "Ctrl+Shift+Tab"
      "Ctrl+Page_Up"
      "Ctrl+Shift+Page_Up"
      "Alt+Shift+k"
    ];
  };
}
