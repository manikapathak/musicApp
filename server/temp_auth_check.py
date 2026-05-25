import http.client
import json

conn = http.client.HTTPConnection('127.0.0.1', 8001, timeout=10)
conn.request(
    'POST',
    '/auth/signup',
    body=json.dumps({'name': 'Test User', 'email': 'test@example.com', 'password': 'password123'}),
    headers={'Content-Type': 'application/json'},
)
res = conn.getresponse()
data = res.read().decode('utf-8', errors='replace')
print('signup', res.status, data)

conn = http.client.HTTPConnection('127.0.0.1', 8001, timeout=10)
conn.request(
    'POST',
    '/auth/login',
    body=json.dumps({'email': 'test@example.com', 'password': 'password123'}),
    headers={'Content-Type': 'application/json'},
)
res = conn.getresponse()
data = res.read().decode('utf-8', errors='replace')
print('login', res.status, data)
