{ pkgs ? import <nixpkgs> {} }:
let cross = pkgs.pkgsCross.aarch64-multiplatform; in
pkgs.mkShell {
  nativeBuildInputs = with pkgs; [ gnumake gcc bc bison flex openssl perl python3 cpio gzip android-tools pkg-config elfutils cross.stdenv.cc ];
  BUSYBOX = "${cross.pkgsStatic.busybox}/bin/busybox";
}
