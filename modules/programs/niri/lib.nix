{
  # one entry of settings._children, as niri applies its rules in order
  flake.lib.niriWindowRule = match: props: {
    window-rule = props // {
      match._props = match;
    };
  };
}
