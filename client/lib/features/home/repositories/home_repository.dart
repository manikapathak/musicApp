import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:http/http.dart' as http;
import 'package:spotify_clone/core/constants/server_constant.dart';
import 'package:spotify_clone/core/failure/failure.dart';
import 'package:spotify_clone/core/utils.dart';
import 'package:spotify_clone/features/home/models/song_model.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository();
});

class HomeRepository {
  Future<Either<AppFailure, String>> uploadSong({
    required PickedFileData selectedAudio,
    required PickedFileData selectedThumbnail,
    required String songName,
    required String artist,
    required String hexCode,
    required String token,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ServerConstant.serverURL}/song/upload'),
      );

      request
        ..files.add(await _multipartFile('song', selectedAudio))
        ..files.add(await _multipartFile('thumbnail', selectedThumbnail))
        ..fields.addAll({
          'artist': artist,
          'song_name': songName,
          'hex_code': hexCode,
        })
        ..headers.addAll({'x-auth-token': token});

      final res = await request.send();
      final body = await res.stream.bytesToString();

      if (res.statusCode != 201) {
        return Left(AppFailure(body));
      }

      return Right(body);
    } catch (e) {
      return Left(AppFailure(e.toString()));
    }
  }

  Future<Either<AppFailure, List<SongModel>>> getAllSongs({
    required String token,
  }) async {
    try {
      final res = await http.get(
        Uri.parse('${ServerConstant.serverURL}/song/list'),
        headers: {
          'Content-Type': 'application/json',
          'x-auth-token': token,
        },
      );
      final decodedBody = jsonDecode(res.body);

      if (res.statusCode != 200) {
        final error = decodedBody as Map<String, dynamic>;
        return Left(AppFailure(error['detail']?.toString()));
      }

      final songs = (decodedBody as List)
          .map((map) => SongModel.fromMap(map as Map<String, dynamic>))
          .toList();
      return Right(songs);
    } catch (e) {
      return Left(AppFailure(e.toString()));
    }
  }

  Future<Either<AppFailure, bool>> favSong({
    required String token,
    required String songId,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('${ServerConstant.serverURL}/song/favorite'),
        headers: {
          'Content-Type': 'application/json',
          'x-auth-token': token,
        },
        body: jsonEncode({'song_id': songId}),
      );
      final decodedBody = jsonDecode(res.body);

      if (res.statusCode != 200) {
        final error = decodedBody as Map<String, dynamic>;
        return Left(AppFailure(error['detail']?.toString()));
      }

      return Right((decodedBody as Map<String, dynamic>)['message'] == true);
    } catch (e) {
      return Left(AppFailure(e.toString()));
    }
  }

  Future<Either<AppFailure, List<SongModel>>> getFavSongs({
    required String token,
  }) async {
    try {
      final res = await http.get(
        Uri.parse('${ServerConstant.serverURL}/song/list/favorites'),
        headers: {
          'Content-Type': 'application/json',
          'x-auth-token': token,
        },
      );
      final decodedBody = jsonDecode(res.body);

      if (res.statusCode != 200) {
        final error = decodedBody as Map<String, dynamic>;
        return Left(AppFailure(error['detail']?.toString()));
      }

      final songs = (decodedBody as List)
          .map((map) => (map as Map<String, dynamic>)['song'])
          .map((map) => SongModel.fromMap(map as Map<String, dynamic>))
          .toList();
      return Right(songs);
    } catch (e) {
      return Left(AppFailure(e.toString()));
    }
  }

  Future<http.MultipartFile> _multipartFile(
    String field,
    PickedFileData file,
  ) async {
    if (file.path != null) {
      return http.MultipartFile.fromPath(field, file.path!, filename: file.name);
    }

    final bytes = file.bytes;
    if (bytes == null) {
      throw const FormatException('Selected file has no readable data.');
    }
    return http.MultipartFile.fromBytes(field, bytes, filename: file.name);
  }
}
