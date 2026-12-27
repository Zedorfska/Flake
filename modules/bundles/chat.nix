{ self, ... }: {
  flake.nixosModules.chat-bundle = { ... }: {
    imports = [
      self.nixosModules.gajim
      self.nixosModules.mum
      self.nixosModules.mumble
      self.nixosModules.nixcord
      self.nixosModules.stoat
      self.nixosModules.tiny
    ];
  };
}
