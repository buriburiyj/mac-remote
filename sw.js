/* 코어 폰 알림 서비스 워커 (mac-remote)
 * - push 를 받으면 반드시 바로 알림을 띄운다. (iOS Safari 는 조용한 push 를 허용하지 않는다)
 * - 알림을 누르면 이미 열려 있는 채팅 창을 찾아 앞으로 올리고, 없으면 새로 연다.
 */
const CHAT_URL = '/mac-remote/chat.html';
const ICON = '/mac-remote/icon-192.png';

self.addEventListener('install', () => {
  self.skipWaiting();
});

self.addEventListener('activate', (event) => {
  event.waitUntil(self.clients.claim());
});

self.addEventListener('push', (event) => {
  let data = {};
  try {
    data = event.data ? event.data.json() : {};
  } catch (err) {
    try {
      data = { body: event.data ? event.data.text() : '' };
    } catch (_) {
      data = {};
    }
  }

  const title = data.title || '코어';
  const body = data.body || '새 소식이 있어요.';
  const options = {
    body,
    icon: ICON,
    badge: ICON,
    lang: 'ko',
    data: { url: data.url || CHAT_URL },
  };
  if (data.tag) options.tag = String(data.tag);

  event.waitUntil(self.registration.showNotification(title, options));
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  const url = (event.notification.data && event.notification.data.url) || CHAT_URL;

  event.waitUntil(
    (async () => {
      const list = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
      for (const client of list) {
        if (client.url.indexOf(CHAT_URL) !== -1) {
          try {
            await client.focus();
          } catch (err) {}
          try {
            client.postMessage({ type: 'push-open', url });
          } catch (err) {}
          return;
        }
      }
      if (self.clients.openWindow) await self.clients.openWindow(url);
    })()
  );
});
