# Am I Nima — fan translations

[English](README.md) · [Русский](README.ru.md) · ไทย

mod ที่เพิ่มภาษารัสเซีย ฝรั่งเศส เยอรมัน สเปน โปรตุเกส (บราซิล) ญี่ปุ่น จีนตัวย่อ เกาหลี และไทย ให้กับ [Am I Nima](https://store.steampowered.com/app/3224600/) เป็นปลั๊กอินของ BepInEx 5 ชื่อ NimaTranslation

ข้อความทุกอย่างที่อ่านในเกมถูกแปลหมด รวมถึงหน้าไดอารี่และเกมค้นหาคำ ไฟล์ของเกมไม่ถูกแก้ และเซฟยังเล่นต่อได้แม้ถอด mod ออก ถ้าเกมอัปเดตแล้วมีบทพูดใหม่ บทพูดนั้นจะแสดงเป็นภาษาอังกฤษจนกว่าคำแปลจะตามทัน

## การติดตั้ง

ดาวน์โหลด `NimaTranslation-<version>.zip` จากหน้า [Releases](../../releases) แล้วแตกไฟล์ลงในโฟลเดอร์เกม ข้างไฟล์ `Am I Nima.exe` (Steam → Am I Nima → Manage → Browse local files) ถ้าจะถอด mod ให้ลบโฟลเดอร์ `BepInEx/plugins/NimaTranslation`

ถ้ามี BepInEx 5 สำหรับ mod อื่นอยู่แล้ว ให้ copy จาก zip แค่ `BepInEx/plugins/NimaTranslation`

เลือกภาษาได้ที่ Settings → Display → Language ทั้งในหน้าแรกของเกมและในเมนูหยุดเกม ภาษาเปลี่ยนทันทีโดยไม่ต้องเปิดเกมใหม่ ถ้าไม่ใช้บางภาษา ให้ลบโฟลเดอร์ของภาษานั้นออกจาก `BepInEx/plugins/NimaTranslation/languages/`

เจอบรรทัดที่แปลผิดหรือข้อความที่ล้นกรอบ ให้เปิด issue พร้อมภาพหน้าจอ และแนบไฟล์ `BepInEx/LogOutput.log` กับ `BepInEx/NimaTranslation-untranslated.log` จากโฟลเดอร์เกม

## การ build

ต้องมี Windows, .NET SDK 6 ขึ้นไป และ Python 3 ไม่ต้องมีตัวเกม เพราะปลั๊กอิน compile กับ stub ใน `lib/refs` (ส่วน Unity ดึงมาจาก NuGet)

```bat
build.cmd                  :: zip ใน dist\
build.cmd -Version 1.2.3
python -X utf8 scripts\check-languages.py
python -X utf8 scripts\check-ink-vars.py
```

`build.cmd` ดาวน์โหลด BepInEx 5.4.23.6 ไว้ใน `.cache/` และตรวจ hash ของไฟล์ ถ้าจะ build กับเกมที่ติดตั้งในเครื่องแทน ให้รัน `dotnet build src\NimaTranslation -p:ManagedDir="<game>\Am I Nima_Data\Managed"`

GitHub Actions ทำแบบเดียวกันทุกครั้งที่ push และเก็บ zip ไว้เป็น artifact ของการรันนั้น การ push tag `v*` จะสร้าง release

ไฟล์อยู่ที่ไหน:

- `src/NimaTranslation/` — ปลั๊กอิน (C#, BepInEx 5, Harmony)
- `languages/<code>/` — คำแปล: `language.json`, `strings.json` และรูปไดอารี่
- `fonts/` — ฟอนต์พร้อมไฟล์ license
- `scripts/` — build, ตัวตรวจ, `update-refs.ps1` และตัวสร้างรูปไดอารี่
- `docs/TECHNICAL.md` — ปลั๊กอินทำงานอย่างไร และวิธีเพิ่มภาษา; `docs/FORMAT.md` — รูปแบบของ language pack

หลังเกมอัปเดต ให้รัน `scripts\update-refs.ps1` เฉพาะเมื่อ build พัง บทพูดที่ mod ยังไม่รู้จักจะถูกบันทึกไว้ใน `BepInEx/NimaTranslation-untranslated.log` ให้เพิ่มบทพูดเหล่านั้นลงใน `strings.json`

## สัญญาอนุญาต

โค้ดใช้สัญญาอนุญาต MIT ดู [LICENSE](LICENSE) ฟอนต์ใช้ SIL Open Font License และไฟล์ license แนบไปกับฟอนต์แต่ละตัว BepInEx (LGPL-2.1) ถูกดาวน์โหลดตอน build และไม่ได้เก็บไว้ใน repo นี้ `lib/refs` เก็บ stub ของ assembly ของเกม ซึ่งมีแค่ signature ของ API ไม่มี logic หรือ asset ของเกม และใช้สำหรับ compile เท่านั้น (ดู `lib/refs/README.md`)

Am I Nima เป็นของ HO! Games โปรเจกต์นี้เป็นงานของแฟน ไม่ใช่งานทางการ
