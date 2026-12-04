{ self, ... }: {
  flake.nixosModules.chat-bundle = { ... }: {
    imports = [
      self.nixosModules.nixcord
      self.nixosModules.stoat
      self.nixosModules.tiny
    ];
  };
}
