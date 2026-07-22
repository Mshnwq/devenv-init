{
  pkgs,
  ...
}:
{
  dotenv.enable = true;
  dotenv.disableHint = true;
  git-hooks.hooks = {
    nixfmt = {
      enable = true;
      settings = {
        width = 80;
      };
    };
  };
}
