<div dir="rtl">

# rs-hud

یک HUD برای **ESX Legacy** که از صفر نوشته شده است:

- وضعیت بازیکن: جان، زره، گرسنگی، تشنگی، استقامت، اکسیژن، الکل و صدا
- سرعت‌سنج با دور موتور، دنده، سوخت، چراغ، قفل و کمربند ایمنی
- قطب‌نما و نام خیابان، مینی‌مپ مربعی و کارت سرور
- اعلان‌ها و نوار پیشرفت (با `bridge/` برای `ESX.ShowNotification` و `ESX.Progressbar`)
- پنل تنظیمات داخل بازی برای هر بازیکن، به فارسی و انگلیسی

## نصب

1. پوشه‌ی `rs-hud` را داخل `resources` سرور کپی کنید. اسم پوشه همان `rs-hud` بماند.
2. HUDهای دیگر (مثل `esx_hud`) را حذف کنید.
3. برای گرسنگی و تشنگی `esx_status` و `esx_basicneeds` را نگه دارید و در `esx_status/config.lua` مقدار `Config.Display = false` باشد.
4. اگر می‌خواهید اعلان‌ها و نوار پیشرفت خود ESX (`ESX.ShowNotification` و `ESX.Progressbar`) هم با این ظاهر نمایش داده شوند، پوشه‌های `esx_notify` و `esx_progressbar` را در `[core]` با دو پوشه‌ی هم‌نام از `bridge/` در همین ریپو جایگزین کنید. آن‌ها را فقط پاک نکنید، چون ESX خطا می‌دهد. اگر دست نزنید، اعلان‌های ESX مثل قبل کار می‌کنند.
5. در `server.cfg` بعد از `es_extended` این خط‌ها را بگذارید:

<div dir="ltr">

```cfg
ensure esx_status
ensure rs-hud
# needed to fly through the windscreen without a seatbelt
setr game_enableFlyThroughWindscreen true
```

</div>

6. در `config.lua` نام سرور (`Config.ServerName`)، دیسکورد (`Config.Discord`) و لوگو (`Config.Logo`) را عوض کنید. برای فارسی `Config.Locale = 'fa'` بگذارید.

## کلیدها و دستورها

| ورودی | کار |
|---|---|
| `/hud` | پنل تنظیمات |
| `/togglehud` | مخفی یا نمایش دادن HUD |
| `B` | بستن و باز کردن کمربند |
| `X` | لغو نوار پیشرفت |

بازیکن می‌تواند کلیدها را از تنظیمات GTA، بخش Key Bindings و سپس FiveM عوض کند.

## برای اسکریپت‌نویس‌ها

<div dir="ltr">

```lua
-- client
exports['rs-hud']:Notify('success', 'ذخیره شد', 5000, 'گاراژ')  -- success / error / info / warning

exports['rs-hud']:Progressbar('در حال تعمیر', 5000, {
    FreezePlayer = true,
    animation = { type = 'anim', dict = 'mini@repair', lib = 'fixing_a_ped' },
    onFinish = function() end,
    onCancel = function() end,
})

exports['rs-hud']:ToggleHud(false)
local belted = exports['rs-hud']:IsSeatbeltOn()

-- server
TriggerClientEvent('rs-hud:notify', source, 'error', 'پول کافی ندارید', 5000)
```

</div>

## نکته‌ها

- اگر اسکریپت دیگری کمربند دارد (مثل `esx_cruisecontrol`)، `Config.Seatbelt.enabled = false` بگذارید.
- سوخت از `ox_fuel`، `LegacyFuel`، `cdn-fuel` یا `okokGasStation` خوانده می‌شود و اگر هیچ‌کدام نباشد، از خود بازی.
- حلقه‌ی صدا سطح فاصله‌ی `pma-voice` را نشان می‌دهد.

## دیدن HUD در مرورگر

از ریشه‌ی ریپو دستور `python3 preview/serve.py` را اجرا کنید و آدرس `http://localhost:8000/preview/` را باز کنید. داده‌های بازی در این صفحه شبیه‌سازی شده‌اند.

## وضعیت تست

رابط کاربری در مرورگر Chromium و اسکریپت‌های Lua با یک FiveM شبیه‌سازی‌شده تست شده‌اند. **هنوز روی سرور واقعی FiveM تست نشده است.** مینی‌مپ مربعی، پوشه‌های `bridge` و پرت‌شدن از شیشه را حتماً داخل بازی بررسی کنید.

## منابع

- آیکون‌ها: [Lucide](https://lucide.dev) با مجوز ISC (`html/icons-LICENSE.txt`)
- فونت: [Vazirmatn](https://github.com/rastikerdar/vazirmatn) با مجوز OFL (`html/fonts/OFL.txt`)
- مختصات مینی‌مپ مربعی: مقادیر رایج در جامعه‌ی FiveM (Dalrae)

</div>
