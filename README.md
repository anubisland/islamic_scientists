# islamic_scientists
عمل مشروع لمعرفة لعلماء المسلمين فى مختلف المجالات على مدار الوقت بداية من ظهور الاسلام

## الصوت الطبيعي

يعتمد الموقع على ملفات MP3 مولدة مسبقًا عبر `edge-tts` بدل صوت المتصفح الآلي. عند تعديل أي نص عربي أو إنجليزي في بيانات الموقع، أعد توليد الملفات الصوتية:

```powershell
python scripts\gen_tts.py --force
```

ولإعادة توليد مجال محدد أو صوت محدد فقط:

```powershell
python scripts\gen_tts.py --fields 1 --slots warm --langs ar
```

## Hosting

Served at https://scientists.elwazir.org/ (self-hosted, static files). Deploy with `scripts/deploy_elwazir.sh`. GitHub Pages keeps working: all paths are relative.

## About / Run / Deploy

A bilingual (Arabic/English) static encyclopedia of Muslim scholars with pre-generated narration audio.

- Live: https://scientists.elwazir.org/ (redirects to `site/`).
- Run locally: no build step. From the repo root run `python3 -m http.server 8000` and open http://localhost:8000/site/.
- App files: `site/index.html`, `site/scripts/app.js` (UI), `site/scripts/data.js` (content), `site/audio/` (MP3s from `scripts/gen_tts.py`), `site/sw.js` (offline cache; bump `CACHE_NAME` when changing caching).
- Deploy: `scripts/deploy_elwazir.sh` (needs SSH access to the elwazir host).
