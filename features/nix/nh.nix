{ leaf, envOf, ... }:
{
  nodes.nh =
    leaf
      {
        name = "nh";
        home = w: { home.sessionVariables = envOf w; };
      }
      {
        wrappers.nh.rom = false;
      };
}
