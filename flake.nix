{
  description = "util-linux as a single self-contained binary";

  nixConfig = {
    extra-substituters = [ "https://unpins.cachix.org" ];
    extra-trusted-public-keys = [ "unpins.cachix.org-1:DDaShjbZ8VvcqxeTcAU3kV9vxZQBlyb7V/uLBHfTynI=" ];
  };

  inputs.unpins-lib.url = "github:unpins/nix-lib";

  # Linux-only multicall: util-linux ships ~118 separate static binaries
  # (mount/umount/blkid/fdisk/cfdisk/agetty/setarch/dmesg/lsblk/…), none
  # sharing a multicall entry point. Most of them are Linux-kernel specific
  # (Linux syscalls, block-device ioctls, /proc and /sys); nixpkgs builds only
  # a subset on darwin.
  outputs = { self, unpins-lib }:
    unpins-lib.lib.mkStandaloneFlake {
      inherit self;
      name = "util-linux";
      # Every license of the code linked into the one binary (README.licensing,
      # each file's SPDX tag): GPL-2.0-or-later by default; GPL-2.0-only in
      # nsenter and lscpu-dmi; GPL-1.0-or-later in fdisk; LGPL-2.1-or-later in libmount/libblkid/
      # libuuid/libfdisk/libsmartcols; EUPL-1.2 in coresched; MIT in flock,
      # hardlink and crc64; BSD-2-Clause in xxhash; BSD-3-Clause in randutils;
      # BSD-4-Clause-UC in renice; ISC in rfkill; plus a few public-domain files.
      license = "GPL-2.0-or-later AND GPL-2.0-only AND GPL-1.0-or-later AND LGPL-2.1-or-later AND EUPL-1.2 AND MIT AND BSD-2-Clause AND BSD-3-Clause AND BSD-4-Clause-UC AND ISC";
      linuxOnly = true;

      # Smoke floor: bare `util-linux` (no applet) prints usage, so probe a
      # representative applet through the `--unpin-program=` selector. Match a
      # dmesg-specific `--help` line rather than `--version`: util-linux tools
      # print the libc `program_invocation_short_name` (the process argv[0],
      # i.e. `util-linux`), which the `--unpin-program=` dispatcher can't
      # rewrite — so `dmesg --version` reads `util-linux from util-linux`, not
      # `dmesg from …`. `dmesg --help` prints dmesg's own text and exits 0,
      # proving the applet dispatched (same shape as shadow's chage --help).
      smoke = [ "--unpin-program=dmesg" "--help" ];
      smokePattern = "Display or control the kernel ring buffer";

      # Build via the unpin-llvm engine + emit a bitcode multicall module. On
      # Linux the engine compiles plain pkgsStatic.util-linux (every tool is its
      # own upstream binary) to bitcode and the standalone self-folds them into
      # one `util-linux` binary. The old X+Z objcopy/source-rename fold in
      # ./multicall.nix can't run on the engine's -flto bitcode objects, so it's
      # dropped in favour of the bitcode multicall hook, which captures each
      # program's link and emits module.bc. Pure C — no requires.cxx.
      #
      # The program `name` is the LINKED executable basename. argv[0]-dispatch
      # aliases (setarch → linux32/linux64/uname26/i386/x86_64; last → lastb;
      # hexdump → hd) are listed under their real program, not as separate
      # programs.
      engine = "unpin-llvm";
      multicall = {
        programs = [
          { name = "addpart"; }
          { name = "agetty"; }
          { name = "bits"; }
          { name = "blkdiscard"; }
          { name = "blkid"; }
          { name = "blkpr"; }
          { name = "blkzone"; }
          { name = "blockdev"; }
          { name = "cal"; }
          { name = "cfdisk"; }
          { name = "chcpu"; }
          { name = "chmem"; }
          { name = "choom"; }
          { name = "chrt"; }
          { name = "colcrt"; }
          { name = "colrm"; }
          { name = "column"; }
          { name = "copyfilerange"; }
          { name = "coresched"; }
          { name = "ctrlaltdel"; }
          { name = "delpart"; }
          { name = "dmesg"; }
          { name = "eject"; }
          { name = "enosys"; }
          { name = "exch"; }
          { name = "fadvise"; }
          { name = "fallocate"; }
          { name = "fdisk"; }
          { name = "fincore"; }
          { name = "findfs"; }
          { name = "findmnt"; }
          { name = "flock"; }
          { name = "fsck"; }
          { name = "fsck.cramfs"; }
          { name = "fsck.minix"; }
          { name = "fsfreeze"; }
          { name = "fstrim"; }
          { name = "getino"; }
          { name = "getopt"; }
          { name = "hardlink"; }
          { name = "hexdump"; aliases = [ "hd" ]; }
          { name = "hwclock"; }
          { name = "ionice"; }
          { name = "ipcmk"; }
          { name = "ipcrm"; }
          { name = "ipcs"; }
          { name = "irqtop"; }
          { name = "isosize"; }
          { name = "kill"; }
          { name = "last"; aliases = [ "lastb" ]; }
          { name = "ldattach"; }
          { name = "logger"; }
          { name = "look"; }
          { name = "losetup"; }
          { name = "lsblk"; }
          { name = "lsclocks"; }
          { name = "lscpu"; }
          { name = "lsfd"; }
          { name = "lsipc"; }
          { name = "lsirq"; }
          { name = "lslocks"; }
          { name = "lslogins"; }
          { name = "lsmem"; }
          { name = "lsns"; }
          { name = "mcookie"; }
          { name = "mesg"; }
          { name = "mkfs"; }
          { name = "mkfs.bfs"; }
          { name = "mkfs.cramfs"; }
          { name = "mkfs.minix"; }
          { name = "mkswap"; }
          { name = "more"; }
          { name = "mount"; }
          { name = "mountpoint"; }
          { name = "namei"; }
          { name = "nologin"; }
          { name = "nsenter"; }
          { name = "partx"; }
          { name = "pipesz"; }
          { name = "pivot_root"; }
          { name = "prlimit"; }
          { name = "readprofile"; }
          { name = "rename"; }
          { name = "renice"; }
          { name = "resizepart"; }
          { name = "rev"; }
          { name = "rfkill"; }
          { name = "rtcwake"; }
          { name = "script"; }
          { name = "scriptlive"; }
          { name = "scriptreplay"; }
          # setarch resolves an argv[0] against a transitions[] table whose x86
          # rows sit behind `#if defined(__x86_64__) || defined(__i386__)`, so on
          # aarch64/armv7l/ppc64le/riscv64 `i386` and `x86_64` reach setarch and
          # exit 1 with "Unrecognized architecture" — and upstream, for the same
          # reason, installs i386.8/x86_64.8 only on x86 (ppc64le gets ppc*.8,
          # dropped below). Announcing them everywhere shipped four targets a
          # name `unpin install` links and nothing can run. The three unguarded
          # rows above them are portable.
          {
            name = "setarch";
            aliases = [
              "linux32"
              "linux64"
              "uname26"
              { name = "i386"; supportedTarget = p: p.isx86; }
              { name = "x86_64"; supportedTarget = p: p.isx86_64; }
              # Upstream's ppc rows; `ppc64` has none on little-endian.
              { name = "ppc"; supportedTarget = p: p.isPower; }
              { name = "ppc32"; supportedTarget = p: p.isPower; }
            ];
          }
          { name = "setpgid"; }
          { name = "setpriv"; }
          { name = "setsid"; }
          { name = "setterm"; }
          { name = "sfdisk"; }
          { name = "sulogin"; }
          { name = "swaplabel"; }
          { name = "swapoff"; }
          { name = "swapon"; }
          { name = "switch_root"; }
          { name = "taskset"; }
          { name = "uclampset"; }
          { name = "ul"; }
          { name = "umount"; }
          { name = "unshare"; }
          { name = "utmpdump"; }
          { name = "uuidd"; }
          { name = "uuidgen"; }
          { name = "uuidparse"; }
          { name = "waitpid"; }
          { name = "wall"; }
          { name = "wdctl"; }
          { name = "whereis"; }
          { name = "wipefs"; }
          { name = "write"; }
          { name = "zramctl"; }
        ];
      };

      # linuxOnly + no windowsBuild → the engine path is the only build reached.
      # Engine: plain pkgsStatic.util-linux compiled to bitcode and self-folded
      # into one binary by the standalone. The tarball already ships the
      # generated man pages; asciidoctor (build-host only) adds setarch's link
      # pages (linux32/linux64/uname26/i386/x86_64) and is also what turns on
      # the po4a-translated pages, which fail in the sandbox — hence
      # --disable-poman. withMan harvests $out/share/man into the embedded ZIP.
      build = pkgs:
        pkgs.pkgsStatic.util-linux.overrideAttrs (old: {
          # nixpkgs' postPatch also rewrites eject.c's "/bin/umount" and
          # pathnames.h's "/bin/login" (agetty) to store paths no user's machine
          # has, so `eject -u` and agetty would exec nothing; keep only its
          # patchShebangs. Its bash-completion edit serves files not shipped.
          postPatch = ''
            patchShebangs tests/run.sh tools/all_syscalls tools/all_errnos
          '';
          # Section 3 is the libuuid/libblkid C API, and this package ships the
          # programs, not the dev libraries -- 14 pages for something the binary
          # cannot run. The old fold installed no man3 at all; the engine build
          # takes the whole `man` output, so they came back.
          # ppc64.8: upstream installs it on ppc, but setarch has no `ppc64`
          # row on little-endian, so the name is not announced.
          postInstall = (old.postInstall or "") + ''
            rm -rf "''${man:-$out}/share/man/man3"
            rm -f "''${man:-$out}"/share/man/man8/ppc64.8
          '';
          nativeBuildInputs = (old.nativeBuildInputs or [ ])
            ++ [ pkgs.buildPackages.asciidoctor ];
          # nixpkgs points mount's helper search (mount.nfs, mount.cifs, …) at
          # NixOS's /run/wrappers/bin and /run/current-system/sw/bin; restore
          # upstream's default. The last flag wins.
          configureFlags = (old.configureFlags or [ ]) ++ [
            "--disable-poman"
            "--enable-fs-paths-default=/sbin:/sbin/fs.d:/sbin/fs"
            # hwclock's date(1)-style parser is GPL-3.0-or-later, which can't
            # share one binary with nsenter's and lscpu-dmi's GPL-2.0-only code.
            # `hwclock --date` falls back to util-linux's own parser
            # (YYYY-MM-DD [HH:MM[:SS]], now/today, +5min, @epoch).
            "--disable-hwclock-gplv3"
          ];
          # The bitcode multicall hook appends a per-program postBuild block; at
          # 118 programs the generated postBuild (~180KB) exceeds the kernel's
          # MAX_ARG_STRLEN (128KB per env string) and the build dies with
          # "executing bash: Argument list too long" before any phase runs.
          # structuredAttrs ships attrs via .attrs.json instead of the
          # environment, sidestepping the per-string env limit.
          __structuredAttrs = true;
        });
    };
}
