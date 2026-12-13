// Gridmap 서비스 워커: 앱 화면과 지도 윤곽만 기기에 보관 (건축물·후기 데이터는 항상 새로 받음)
const C='gridmap-v2';
const SHELL=['./','index.html','land-50m.json','manifest.webmanifest','icons/icon-192.png','icons/apple-touch-icon.png'];
self.addEventListener('install',e=>{e.waitUntil(caches.open(C).then(c=>c.addAll(SHELL)).then(()=>self.skipWaiting()))});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k!==C).map(k=>caches.delete(k)))).then(()=>self.clients.claim()))});
self.addEventListener('fetch',e=>{
  const u=new URL(e.request.url);
  if(e.request.method!=='GET'||u.origin!==location.origin)return; // 구글·Supabase 요청은 건드리지 않음
  if(u.pathname.endsWith('land-50m.json')||u.pathname.includes('/icons/')){
    e.respondWith(caches.match(e.request).then(r=>r||fetch(e.request)));return;
  }
  // 페이지는 항상 최신을 먼저, 인터넷이 없을 때만 보관본
  e.respondWith(fetch(e.request).then(r=>{const cp=r.clone();caches.open(C).then(c=>c.put(e.request,cp));return r}).catch(()=>caches.match(e.request).then(r=>r||caches.match('index.html'))));
});
