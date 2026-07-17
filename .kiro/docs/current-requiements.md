Non-functional language switcher. Make it dynamically support English, Vietnamese, Russian, Simplified Chinese, Traditional Chinese, North Korean (yes, North Korean, South Korean words are prohibited). The language switch should only impact the app language, not the items name or the currency.
Also have a currency switcher + custom currency input (keep existing form, but can create custom currencies if not present in list). same as UoM.
Update UoM to ALL standards of language oriented counters + generic counters (m,kg, lb, etc...). Which means there will be default UoM for generics country-independent counters like metrics and imperial units. The UoM list will change depending on the language selector.
Hierarchy:
Language select: App language only.
UoM:
- Global UoM (contains all world convention UoM. length, weight, volume, heat, etc..):
   + Metric
   + Imperial
- Language specific UoM/ regional UoM(Contains all Language conventions of UoM in that country specifcally e.g. USA region settings have UoM: pcs, pints; etc...)
- Switching language will not change regional UoM. User can select 1 or many active regional UoMs for support of trans-regional use.
Currency:
- Supports USD, EUR, GBP, CAD, AUD, CHF, NZD: English; VND: Vietnamese;  CNY: Simplified Chinese; HKD, TWD: Traditional Chinese; KPW: North Korean; RUB, PRB: Russian 
Switching a language will prompt user to decide to switch currency to current language also. If user not decide to switch currency keep as is
Switching regions of UoM will not affect currency
Switching currency will not affect language & UoM
This means fix ALL of the custom expenses, field inputs from hardcoded "VND" to the currently using currency switcher. expense logic unchanged, just the currency.

In settings panel, remove the Top "mock user" profile. The app is user-less (no use of users). Reference /mnt/DATA/DATA/Github/Android/SmartCart-main/stitch_spendlogic_expressive_design_system/ settings page for more info.

Fix proper theming. Can switch themes: AMOLED black, Light mode, Material Design. ALL THEMES are material Design color by default. AMOLED theme just makes the background black, light theme just make the background light. ALL themes must be UX compatible (follow correct color theory, good contrast, good color scheme)

Change entire layout to Material 3 Design liquid glass like components and UI.  Use Material 3 Expressive. Clone git clone https://github.com/cavin-macwan/material-3-expressive-catalog.git in the codebase and gitignore it and use from there. Use https://pub.dev/packages/m3e_core also. 

Issues:

Language switcher is not Globally across ALL app languages. Vietnamese text still present in the projects/order/lineitem details, even when switch to English or North Korean. Incomplete translations of remaining UI. Next iteration will plan all DPRK terms for ALL app element texts ,  other language just translates directly (easy)

No currency format change upon switch to other currency. 50k vnd when switch to USD becomes 50k USD. Not good. Prompt user when switch from 1 currency to other, prompt the user to also convert the curreny to new currency, the currency change option in the settings became "Default currency", Because we will Update business logic. An order can be Currency independent (meaning 1 order could have different currency than others, e.g. Order 1 in VND, order 2 because its international purchase, so in USD). Ensure correct conversion. If the Default currency (previously named just "currency") is VND, then ensure when the subtotal checks out the odd currency order is auto converted into the default currency (order 2 with 10 USD subtotal becomes 260k VND when calculated). The display should be 2 numbers for each price impacted in the order: Original currency number (that specific order currency) | Default currency (ex: Item 1 subtotal: 10 $ | 260k VND)  same like that for ALL price fields.

For Default currency switch, if user switch to new currency, prompt user to choose convert all into new currency (conversion rate even with the custom currency orders, their currency also converts to actual default currency) or convert all non-custom orders to new currency (custom orders keep their currency settings, the subtotal still correctly converts them to the default currency)

For Currency conversion options, update the database schema to include for each order a conversion rate for the currency (conversion rate is float or double, value is compared from the currency -> USD, ex: VND->USD is VND/USD which is 26000/1 (example, the real conversion rate may change) which the value will be 26000) Store it in each order. The app shall keep the conversion rate independent per order created (because of fluctuating conversion rate, a old order could have different rates as new order, doing this would prevent new conversion rate overriding the old orders when apply new rates/currencies).
This also means conversion rates must be polled online. When app offline, it uses the latest conversion rates its stored in the app. The app is defaulted with the latest conversion rates up to the developers current development date (2026). For this, either search for ways to call/fetch conversion rates online using api/websearch for the app to poll the conversion rates efficiently/free.
