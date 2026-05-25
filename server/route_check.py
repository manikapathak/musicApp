import json
import os
import http.client
import uuid
import pathlib
import mimetypes

base_url = '127.0.0.1'
port = 8000


def req(method, path, body=None, headers=None):
    conn = http.client.HTTPConnection(base_url, port, timeout=10)
    if headers is None:
        headers = {}
    conn.request(method, path, body=body, headers=headers)
    res = conn.getresponse()
    data = res.read()
    text = data.decode('utf-8', errors='replace')
    try:
        parsed = json.loads(text)
    except Exception:
        parsed = text
    return res.status, parsed


if __name__ == '__main__':
    print('GET /', req('GET', '/'))

    signup = {'name': 'Test User', 'email': f'test+{uuid.uuid4().hex[:8]}@example.com', 'password': 'password123'}
    status, body = req('POST', '/auth/signup', body=json.dumps(signup).encode(), headers={'Content-Type': 'application/json'})
    print('/auth/signup', status, body)
    if status != 201:
        raise SystemExit('signup failed')

    status, body = req(
        'POST',
        '/auth/login',
        body=json.dumps({'email': signup['email'], 'password': signup['password']}).encode(),
        headers={'Content-Type': 'application/json'},
    )
    print('/auth/login', status, body)
    if status != 200 or 'token' not in body:
        raise SystemExit('login failed')

    token = body['token']
    headers = {'X-Auth-Token': token}
    print('/auth/ GET', req('GET', '/auth/', headers=headers))
    print('/song/list empty', req('GET', '/song/list', headers=headers))

    song_path = pathlib.Path('test_song.mp3')
    thumb_path = pathlib.Path('test_thumb.png')
    song_path.write_bytes(b'TESTSONG')
    thumb_path.write_bytes(b'TESTTHUMB')

    boundary = '----WebKitFormBoundary' + uuid.uuid4().hex
    parts = []
    for name, value in [('artist', 'Artist Test'), ('song_name', 'My Song'), ('hex_code', '#ff00ff')]:
        parts.append(f'--{boundary}')
        parts.append(f'Content-Disposition: form-data; name="{name}"')
        parts.append('')
        parts.append(value)

    for field, path in [('song', song_path), ('thumbnail', thumb_path)]:
        parts.append(f'--{boundary}')
        parts.append(f'Content-Disposition: form-data; name="{field}"; filename="{path.name}"')
        parts.append(f'Content-Type: {mimetypes.guess_type(path.name)[0] or "application/octet-stream"}')
        parts.append('')
        parts.append(path.read_bytes().decode('latin1'))

    parts.append(f'--{boundary}--')
    parts.append('')
    body_raw = '\r\n'.join(parts).encode('latin1')

    status, body = req('POST', '/song/upload', body=body_raw, headers={**headers, 'Content-Type': f'multipart/form-data; boundary={boundary}'})
    print('/song/upload', status, body)
    if status != 201:
        raise SystemExit('upload failed')

    song_id = body.get('id') if isinstance(body, dict) else None
    print('/song/list after upload', req('GET', '/song/list', headers=headers))
    print('/song/favorite', req('POST', '/song/favorite', body=json.dumps({'song_id': song_id}).encode(), headers={**headers, 'Content-Type': 'application/json'}))
    print('/song/list/favorites', req('GET', '/song/list/favorites', headers=headers))
    print('DONE')
