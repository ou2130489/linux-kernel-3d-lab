# Правовой кейс и модельная документация (`docs/legal-case-study/`)

> **Примечание:** В данной директории размещен **модельный (шаблонный) пакет правовой документации**, разработанный автором в рамках практики по IT-праву и Legal Design на базе архитектуры проекта `linux-kernel-3d-lab`.  
> Сам открытый репозиторий распространяется по лицензии **MIT** (см. файл `LICENSE` в корне), а данный пакет демонстрирует полную юридическую упаковку программного продукта для коммерциализации по моделям **On-Premise** и **Cloud SaaS** в двух юрисдикциях (РФ и международный рынок / GDPR / право Англии и Уэльса). Все персональные данные, реквизиты и контакты (`@linuxkernel3d.ru`) в текстах являются условными.

## Состав пакета документов (Markdown-версия для Git)

### 1. Правовой аудит (Legal Due Diligence) и Open Source комплаенс
* [`Legal_Audit_Linux_Kernel_3D_Lab_Notion.md`](Legal_Audit_Linux_Kernel_3D_Lab_Notion.md) — квалификация ПО по ст. 1261 ГК РФ, проверка совместимости лицензий (`MIT`, `GNU LGPL v2.1+`, `GNU GPL v2`), оценка рисков `trusted_mods` и симуляции SecOps-инцидентов (RU).
* [`Legal_Audit_Linux_Kernel_3D_Lab_EN.md`](Legal_Audit_Linux_Kernel_3D_Lab_EN.md) — отчет Legal Due Diligence по международным стандартам (EN).

### 2. Лицензионная и договорная обвязка (On-Premise и SaaS)
* [`EULA_Linux_Kernel_3D_Lab.md`](EULA_Linux_Kernel_3D_Lab.md) — проприетарное лицензионное соглашение по ст. 1286 ГК РФ с дисклеймерами по безопасности и товарному знаку Linux® (RU).
* [`EULA_Linux_Kernel_3D_Lab_EN.md`](EULA_Linux_Kernel_3D_Lab_EN.md) — международное лицензионное соглашение с оговорками `AS IS` и ограничением ответственности (EN).
* [`SaaS_Terms_of_Service_RU.md`](SaaS_Terms_of_Service_RU.md) — публичная оферта на доступ к облачной лаборатории (RU).
* [`SaaS_Terms_of_Service_EN.md`](SaaS_Terms_of_Service_EN.md) — международное соглашение об облачной подписке и правила AUP (EN).
* [`06_Updated_B2B_B2C_and_Arbitration_v2.md`](06_Updated_B2B_B2C_and_Arbitration_v2.md) — обновление v2.0: разделение B2C-оферты и B2B Enterprise-договора с ЭДО, блок реквизитов и арбитражная оговорка **LCIA (Лондон)** по праву Англии и Уэльса (RU / EN).

### 3. Защита персональных данных (152-ФЗ / GDPR) и UX-интеграция
* [`Privacy_Policy_Linux_Kernel_3D_Lab_RU.md`](Privacy_Policy_Linux_Kernel_3D_Lab_RU.md) — Политика обработки ПДн по ФЗ № 152-ФЗ с требованием локализации баз данных в РФ (RU).
* [`Privacy_Policy_Linux_Kernel_3D_Lab_EN.md`](Privacy_Policy_Linux_Kernel_3D_Lab_EN.md) — Политика конфиденциальности по стандартам EU GDPR для эфемерных контейнеров (EN).
* [`04_UX_Spec_and_Consent_152FZ_RU.md`](04_UX_Spec_and_Consent_152FZ_RU.md) — ТЗ для разработчиков на верстку чекбоксов, схему таблицы БД (`user_legal_consents` с SHA-256 хэшированием) и отдельное Согласие на обработку ПДн по ст. 9 152-ФЗ (RU).
* [`04_UX_Spec_and_Consent_GDPR_EN.md`](04_UX_Spec_and_Consent_GDPR_EN.md) — UX Legal Design спецификация и форма явного согласия по стандарту GDPR (EN).

### 4. Депонирование в Роспатенте и договор с заказчиком
* [`05_Rospatent_Registration_Package.md`](05_Rospatent_Registration_Package.md) — сведения для формы заявления (РП) и реферат программы для ЭВМ для регистрации в ФИПС (RU).
* [`Contract_IT_Legal_Package_NPD.md`](Contract_IT_Legal_Package_NPD.md) — договор возмездного оказания юридических услуг для самозанятого (НПД) с Техническим заданием (RU).
