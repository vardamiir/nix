{config, ...}: {
  services.syncthing = {
    enable = true;
    settings = {
      options = {
        globalAnnounceEnabled = false;
        localAnnounceEnabled = false;
        relaysEnabled = false;
        natEnabled = false;
        urAccepted = -1;
      };
      devices.Intersect = {
        id = "SROI2IF-VK2WW2X-JS6FLA6-KVSMXCW-MKMOWAC-24XEY7M-NK6VX77-QB4NHQ3";
        addresses = ["tcp://100.125.218.47:22000"];
      };
      folders.vault = {
        label = "Vault";
        path = "${config.home.homeDirectory}/vault";
        devices = ["Intersect"];
        versioning = {
          type = "trashcan";
          params.cleanoutDays = "30";
        };
        ignorePatterns = [
          ".obsidian/workspace.json"
          ".obsidian/workspace-mobile.json"
        ];
      };
      folders.grimoire = {
        label = "Grimoire";
        path = "${config.home.homeDirectory}/.grimoire";
        devices = ["Intersect"];
        versioning = {
          type = "trashcan";
          params.cleanoutDays = "30";
        };
      };
    };
  };
}
