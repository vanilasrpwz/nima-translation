# Am I Nima — ม็อดแปลภาษาโดยแฟนเกม

[English](README.md) · [Русский](README.ru.md) · ไทย

ม็อดที่ทำให้เล่น [Am I Nima](https://store.steampowered.com/app/3224600/) เป็นภาษาไทยได้ และยังมีภาษารัสเซีย ฝรั่งเศส เยอรมัน สเปน โปรตุเกส (บราซิล) ญี่ปุ่น จีนตัวย่อ และเกาหลีให้เลือกด้วย ตัวม็อดเป็นปลั๊กอินของ BepInEx 5 ชื่อ NimaTranslation

แปลครบทุกข้อความที่เห็นในเกม รวมถึงหน้าไดอารี่และเกมค้นหาคำ ม็อดไม่แตะไฟล์ของเกม เซฟเดิมจึงเล่นต่อได้ตามปกติแม้จะถอดม็อดออกไปแล้ว ถ้าเกมอัปเดตแล้วมีบทพูดใหม่ที่ยังไม่ได้แปล บทพูดนั้นจะขึ้นเป็นภาษาอังกฤษไปก่อน

## วิธีติดตั้ง

1. ดาวน์โหลด `NimaTranslation-<เวอร์ชัน>.zip` จากหน้า [Releases](../../releases)
2. เปิดโฟลเดอร์เกม: ใน Steam ไปที่ Am I Nima → Manage → Browse local files
3. แตกไฟล์ zip ลงในโฟลเดอร์นั้น ให้อยู่ระดับเดียวกับไฟล์ `Am I Nima.exe`

ถ้าเคยติดตั้ง BepInEx 5 ไว้แล้วสำหรับม็อดอื่น ให้คัดลอกจาก zip ไปแค่โฟลเดอร์ `BepInEx/plugins/NimaTranslation` ก็พอ

จะถอดม็อดออก ให้ลบโฟลเดอร์ `BepInEx/plugins/NimaTranslation`

## เปลี่ยนเป็นภาษาไทย

เข้าเมนู Settings → Display → Language ได้ทั้งจากหน้าแรกของเกมและตอนกดหยุดเกม แล้วเลือก "ไทย" ภาษาจะเปลี่ยนทันทีโดยไม่ต้องปิดเปิดเกมใหม่

ภาษาไหนที่ไม่ใช้ ลบโฟลเดอร์ของภาษานั้นใน `BepInEx/plugins/NimaTranslation/languages/` ทิ้งได้เลย

## สำหรับนักพัฒนา: build เอง

ต้องใช้ Windows, .NET SDK 6 ขึ้นไป และ Python 3 โดยไม่ต้องติดตั้งเกม เพราะปลั๊กอิน compile กับ stub ใน `lib/refs` ส่วนไลบรารีของ Unity ดึงมาจาก NuGet

```bat
build.cmd                  :: zip ใน dist\
build.cmd -Version 1.2.3
python -X utf8 scripts\check-languages.py
python -X utf8 scripts\check-ink-vars.py
```

`build.cmd` จะดาวน์โหลด BepInEx 5.4.23.6 มาไว้ใน `.cache/` และตรวจ hash ให้ ถ้าอยาก build กับไฟล์เกมจริงในเครื่องแทน ใช้คำสั่ง `dotnet build src\NimaTranslation -p:ManagedDir="<game>\Am I Nima_Data\Managed"`

ทุกครั้งที่ push, GitHub Actions จะ build แบบเดียวกันและเก็บ zip ไว้ในผลการรัน ถ้า push tag ที่ขึ้นต้นด้วย `v` จะได้ release ด้วย

โครงสร้างของ repo:

- `src/NimaTranslation/` — โค้ดปลั๊กอิน (C#, BepInEx 5, Harmony)
- `languages/<code>/` — คำแปลแต่ละภาษา: `language.json`, `strings.json` และรูปไดอารี่
- `fonts/` — ฟอนต์พร้อมไฟล์สัญญาอนุญาต
- `scripts/` — สคริปต์ build, สคริปต์ตรวจ, `update-refs.ps1` และตัวสร้างรูปไดอารี่
- `docs/TECHNICAL.md` — หลักการทำงานของปลั๊กอินและวิธีเพิ่มภาษา; `docs/FORMAT.md` — รูปแบบไฟล์ของ language pack

เมื่อเกมอัปเดต ไม่ต้องรัน `scripts\update-refs.ps1` เว้นแต่ build ไม่ผ่าน บทพูดใหม่ที่ม็อดยังไม่รู้จักจะถูกบันทึกลง `BepInEx/NimaTranslation-untranslated.log` นำไปเพิ่มใน `strings.json` ได้เลย

## ลิขสิทธิ์

โค้ดใช้สัญญาอนุญาต MIT (ดู [LICENSE](LICENSE)) ฟอนต์ใช้ SIL Open Font License โดยมีไฟล์สัญญาอนุญาตแนบมากับฟอนต์ BepInEx (LGPL-2.1) ดาวน์โหลดตอน build จึงไม่ได้เก็บไว้ใน repo นี้ ส่วน `lib/refs` เป็น stub ของ assembly ในเกม ซึ่งมีแค่รายชื่อ API ไม่มีโค้ดหรือ asset ของเกม และใช้สำหรับ compile อย่างเดียว (ดู `lib/refs/README.md`)

Am I Nima เป็นลิขสิทธิ์ของ HO! Games ม็อดนี้เป็นผลงานของแฟนเกม ไม่ได้เกี่ยวข้องกับผู้พัฒนาเกมอย่างเป็นทางการ
