import 'dart:io';

String getCacheDir() {
  final xdg = Platform.environment['XDG_CACHE_HOME'];
  if (xdg != null && xdg.isNotEmpty) {
    return '$xdg/tnaur';
  }
  final home = Platform.environment['HOME'];
  if (home == null || home.isEmpty) {
    stderr.writeln('tnaur: HOME environment variable not set.');
    exit(1);
  }
  return '$home/.cache/tnaur';
}

Future<int> runInteractive(
  String executable,
  List<String> args, {
  String? workingDirectory,
}) async {
  final process = await Process.start(
    executable,
    args,
    workingDirectory: workingDirectory,
    mode: ProcessStartMode.inheritStdio,
  );
  return process.exitCode;
}

Future<bool> isInOfficialRepos(String pkg) async {
  final res = await Process.run('pacman', ['-Si', pkg]);
  return res.exitCode == 0;
}

Future<int> installAurPkg(String pkg) async {
  final cacheDir = Directory(getCacheDir());
  if (!await cacheDir.exists()) {
    await cacheDir.create(recursive: true);
  }

  final pkgPath = '${cacheDir.path}/$pkg';
  final pkgDir = Directory(pkgPath);

  int gitExit;
  if (await pkgDir.exists()) {
    stdout.writeln('==> Updating $pkg from AUR...');
    gitExit = await runInteractive('git', ['-C', pkgPath, 'pull', '--ff-only']);
  } else {
    stdout.writeln('==> Cloning $pkg from AUR...');
    gitExit = await runInteractive('git', [
      'clone',
      'https://aur.archlinux.org/$pkg.git',
      pkgPath,
    ]);
  }

  if (gitExit != 0) {
    stderr.writeln("tnaur: git operation failed for '$pkg'. Does it exist in AUR?");
    return 1;
  }

  stdout.writeln('==> Building and installing $pkg...');
  final makepkgExit = await runInteractive(
    'makepkg',
    ['-si'],
    workingDirectory: pkgPath,
  );

  if (makepkgExit != 0) {
    stderr.writeln("tnaur: makepkg failed for '$pkg'.");
    return 1;
  }

  return 0;
}

Future<int> installPackages(List<String> targets) async {
  final repoPkgs = <String>[];
  final aurPkgs = <String>[];

  for (final pkg in targets) {
    if (await isInOfficialRepos(pkg)) {
      repoPkgs.add(pkg);
    } else {
      aurPkgs.add(pkg);
    }
  }

  var status = 0;

  if (repoPkgs.isNotEmpty) {
    stdout.writeln('==> Installing from official repos: ${repoPkgs.join(' ')}');
    final code = await runInteractive('sudo', ['pacman', '-S', ...repoPkgs]);
    if (code != 0) status = 1;
  }

  for (final pkg in aurPkgs) {
    final code = await installAurPkg(pkg);
    if (code != 0) status = 1;
  }

  return status;
}

Future<int> updateAurAll() async {
  final cacheDir = Directory(getCacheDir());
  if (!await cacheDir.exists()) {
    stdout.writeln('==> No cached AUR packages found in ${cacheDir.path}.');
    return 0;
  }

  stdout.writeln('==> Checking AUR packages in ${cacheDir.path}...');
  var status = 0;

  await for (final entity in cacheDir.list()) {
    if (entity is! Directory) continue;
    final gitDir = Directory('${entity.path}/.git');
    if (!await gitDir.exists()) continue;

    final name = entity.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
    stdout.writeln('==> Checking $name...');

    await Process.run('git', ['-C', entity.path, 'fetch', '-q']);
    final local = (await Process.run('git', ['-C', entity.path, 'rev-parse', '@'])).stdout.toString().trim();
    final remoteRes = await Process.run('git', ['-C', entity.path, 'rev-parse', '@{u}']);
    final remote = remoteRes.exitCode == 0 ? remoteRes.stdout.toString().trim() : local;

    if (local != remote) {
      stdout.writeln('==> Updates found for $name, pulling and rebuilding...');
      final pullExit = await runInteractive('git', ['-C', entity.path, 'pull', '--ff-only']);
      if (pullExit != 0) {
        status = 1;
        continue;
      }
      final buildExit = await runInteractive('makepkg', ['-si'], workingDirectory: entity.path);
      if (buildExit != 0) {
        status = 1;
      }
    }
  }

  return status;
}

void printUsage() {
  stdout.writeln('''
tnaur - minimal git-based AUR helper & pacman wrapper (Dart)
Usage:
  tnaur -S <pkg...>   Install package(s) from official repos or AUR
  tnaur -Ss <query>   Search official repos via pacman -Ss
  tnaur -Syu          Update official repos (pacman -Syu) and cached AUR packages
  tnaur -R <pkg...>   Remove package(s) via pacman -Rns
  tnaur <pacman args> Pass any other pacman flags straight to sudo pacman
  tnaur -h            Show this help message''');
}

Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    printUsage();
    exit(1);
  }

  switch (args[0]) {
    case '-h':
    case '--help':
      printUsage();
      exit(0);

    case '-Ss':
      if (args.length < 2) {
        stderr.writeln('tnaur: missing search query');
        exit(1);
      }
      exit(await runInteractive('pacman', ['-Ss', ...args.sublist(1)]));

    case '-Syu':
      final pacmanExit = await runInteractive('sudo', ['pacman', '-Syu', ...args.sublist(1)]);
      final aurExit = await updateAurAll();
      exit(pacmanExit != 0 || aurExit != 0 ? 1 : 0);

    case '-S':
      if (args.length < 2) {
        stderr.writeln('tnaur: missing package name(s)');
        printUsage();
        exit(1);
      }
      exit(await installPackages(args.sublist(1)));

    case '-R':
      if (args.length < 2) {
        stderr.writeln('tnaur: missing package name(s)');
        printUsage();
        exit(1);
      }
      exit(await runInteractive('sudo', ['pacman', '-Rns', ...args.sublist(1)]));

    default:
      // Wrap any other pacman command (e.g., -Q, -Qi, -Si, -Sc, -Rdd)
      exit(await runInteractive('sudo', ['pacman', ...args]));
  }
}
