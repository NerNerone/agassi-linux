{ pkgs ? import <nixpkgs> {} }:
pkgs.mkShell {
  nativeBuildInputs = with pkgs; [ gcc-arm-embedded gnumake dtc python3 ];
  # lk2nd/scripts/dtbTool loads libfdt.so through ctypes
  LD_LIBRARY_PATH = "${pkgs.lib.getLib pkgs.dtc}/lib";
}
