{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.droidspacesTurnip;
  defaultPackage = pkgs.callPackage ../packages/mesa-for-android-container.nix { };
in
{
  options.services.droidspacesTurnip = {
    enable = lib.mkEnableOption "Mesa Turnip acceleration for Droidspaces Android containers";

    package = lib.mkOption {
      type = lib.types.package;
      default = defaultPackage;
      defaultText = lib.literalExpression "pkgs.callPackage ../packages/mesa-for-android-container.nix { }";
      description = "Mesa Android-container package to expose through hardware.graphics.package.";
    };

    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "akhil" ];
      description = ''
        Normal users that should be added to the Android GPU group and any
        extra access groups needed by this container.
      '';
    };

    gpuGroup = lib.mkOption {
      type = lib.types.str;
      default = "droidspaces-gpu";
      description = "Group that owns the Android KGSL and render device nodes.";
    };

    gpuGroupGid = lib.mkOption {
      type = lib.types.nullOr lib.types.int;
      default = 786;
      description = "Numeric GID for the Android GPU group, or null to leave it unmanaged.";
    };

    extraGroups = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "render"
        "video"
      ];
      description = "Additional existing groups to grant to services.droidspacesTurnip.users.";
    };

    setEnvironment = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Set the Mesa environment variables needed for KGSL Turnip.";
    };
  };

  config = lib.mkIf cfg.enable {
    hardware.graphics = {
      enable = true;
      package = cfg.package;
    };

    environment.variables = lib.mkIf cfg.setEnvironment {
      MESA_LOADER_DRIVER_OVERRIDE = lib.mkDefault "kgsl";
      TU_DEBUG = lib.mkDefault "noconform";
    };

    users.groups = lib.mkMerge (
      [
        {
          ${cfg.gpuGroup} =
            {
              members = cfg.users;
            }
            // lib.optionalAttrs (cfg.gpuGroupGid != null) {
              gid = cfg.gpuGroupGid;
            };
        }
      ]
      ++ map (group: {
        ${group}.members = cfg.users;
      }) cfg.extraGroups
    );
  };
}
