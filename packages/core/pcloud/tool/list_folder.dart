// Tests on a real account whether a login reaches folders anywhere in it:
// lists the top folder and the folder whose number is given, and prints
// only counts. See README.md beside this file.
import 'dart:io';

import 'package:cumuvue_pcloud/cumuvue_pcloud.dart';

Future<void> main(List<String> arguments) async {
  final token = Platform.environment['PCLOUD_TOKEN'];
  final hostname = Platform.environment['PCLOUD_HOSTNAME'];
  final folderId = arguments.length == 1
      ? int.tryParse(arguments.single)
      : null;
  // The values are never printed: a token pasted into the wrong variable
  // must not reach the screen.
  final region = Region.values
      .where((region) => region.hostname == hostname)
      .firstOrNull;
  if (token == null || region == null || folderId == null) {
    stderr.writeln(
      'usage: PCLOUD_TOKEN=... PCLOUD_HOSTNAME=api.pcloud.com|eapi.pcloud.com '
      'dart run tool/list_folder.dart <folder number>',
    );
    exitCode = 2;
    return;
  }
  final client = PCloudClient(region, token);
  try {
    final top = await client.listFolder(0);
    stdout.writeln(
      'Top folder: ${top.folders.length} folders, ${top.files.length} files '
      'directly in it',
    );
    final inside = _count(await client.listFolder(folderId, recursive: true));
    stdout.writeln(
      'Folder $folderId: ${inside.folders} folders, ${inside.files} files '
      'below it',
    );
  } on PCloudException catch (e) {
    stdout.writeln('pCloud refused: error ${e.code}');
    exitCode = 1;
  } on Exception catch (e) {
    stdout.writeln('pCloud was not reached: ${e.runtimeType}');
    exitCode = 1;
  } finally {
    client.close();
  }
}

({int folders, int files}) _count(RemoteFolder folder) {
  var folders = folder.folders.length;
  var files = folder.files.length;
  for (final child in folder.folders) {
    final inside = _count(child);
    folders += inside.folders;
    files += inside.files;
  }
  return (folders: folders, files: files);
}
