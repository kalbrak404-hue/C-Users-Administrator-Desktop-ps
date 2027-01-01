# ps_addons

ضرر الهيد + إدخال وإخراج الشخص الميت من المركبة عن طريق الراديل منيو.
يحتاج QBCore (أو Qbox) و OneSync.

## التركيب

1. انسخ مجلد `ps_addons` إلى `C:\Users\Administrator\Desktop\ps\resources`.
2. في `server.cfg` أضف تحت `ensure qb-core`:

   ```
   ensure ps_addons
   ```

3. افتح `qb-radialmenu/fxmanifest.lua` وأضف في آخر الملف:

   ```lua
   dependency 'ps_addons'
   client_script '@ps_addons/radial.lua'
   ```

4. أعد تشغيل السيرفر كامل.

## التعديل

- عدد الطلقات، قائمة الأسلحة، المسافات والرسائل: `config.lua`.
- الكلمات اللي تنشال من الراديل وأسماء الأزرار: `radial.lua`.

## راديل منيو ثاني غير qb-radialmenu

تجاهل الخطوة 3، وخل أزرار المنيو حقك تشغل هذي الإيفنتات (client):

- `ps_addons:client:putInVehicle`
- `ps_addons:client:takeOutVehicle`
