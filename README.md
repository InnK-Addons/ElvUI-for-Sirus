<p align="center">
  <img src="https://raw.githubusercontent.com/InnK-Addons/.github/main/banners/ElvUI-Sirus-Reborn.webp" alt="ElvUI для Sirus Reborn" width="100%">
</p>

<p align="center">
  <a href="https://github.com/InnK-Addons/ElvUI-for-Sirus/releases/download/reborn-latest/ElvUI-reborn-latest.zip"><img src="https://img.shields.io/badge/Reborn-скачать_ZIP-ffb31a?style=for-the-badge&labelColor=0a0d1c" alt="Скачать ElvUI для Reborn"></a>
  <a href="https://discord.gg/innk"><img src="https://img.shields.io/badge/Discord-InnK_Addons-b46bff?style=for-the-badge&logo=discord&logoColor=white&labelColor=0a0d1c" alt="Discord InnK Addons"></a>
</p>

# ElvUI для Sirus Reborn

ElvUI заменяет стандартный интерфейс Sirus Reborn 5.4.8. Команда `/ec` открывает настройки рамок персонажа и группы, панелей команд, сумок, чата и индикаторов здоровья.

[Что изменилось](CHANGELOG.md) · [Сообщить об ошибке](#support) · [Версия для 3.3.5a с DF UI](https://github.com/InnK-Addons/ElvUI-for-Sirus/tree/main)

## Установка и обновление

1. Закройте игру. Скачайте [ElvUI для Reborn](https://github.com/InnK-Addons/ElvUI-for-Sirus/releases/download/reborn-latest/ElvUI-reborn-latest.zip) и обязательный пакет [!InnK-Libs для Reborn](https://github.com/InnK-Addons/InnK-Libs/releases/download/reborn-latest/InnK-Libs-reborn-latest.zip).
2. Распакуйте оба архива в `Interface\AddOns` клиента Reborn. Папки `!InnK-Libs`, `ElvUI`, `ElvUI_Libraries` и `ElvUI_Options` должны лежать рядом. При обновлении заменяйте все три папки ElvUI вместе.
3. Включите все четыре модуля в списке модификаций. Войдите в игру и откройте настройки командой `/ec`. Модуль `ElvUI_Options` загрузится при первом открытии.

У двух клиентов отдельные выпуски. Для обновления Reborn используйте ссылки выше, даже если на GitHub пометку **Latest** получила сборка для 3.3.5a.

<a name="custom-texts"></a>
## Свой текст на рамках

Откройте `/ec` → «Рамки юнитов», выберите нужную рамку и раздел «Свой текст». Задайте тексту имя и укажите формат. Например, `[name:health]` выводит имя в цвете здоровья. Другие примеры можно скопировать из раздела «Доступные тэги».

<a name="paging"></a>
## Переключение панелей

В разделе «Панели команд» выберите панель и откройте «Переключение панелей». Здесь работают условия макросов. Например, `[combat] 2;` переключает панель на вторую страницу в бою. Перед изменением сохраните прежнее условие, чтобы его можно было вернуть.

<a name="performance"></a>
## Производительность

Если частота кадров падает только с ElvUI, сравните её в одном и том же месте с обычным набором аддонов и в режиме диагностики. Команда `/edebug on` временно отключает сторонние аддоны и перезагружает интерфейс. Команда `/edebug off` снова включает отключённые аддоны.

<a name="support"></a>
## Как сообщить об ошибке

На сервере [InnK Addons в Discord](https://discord.gg/innk) введите `/report`. Укажите ElvUI, клиент Reborn и версию аддона. Опишите, что вы сделали перед ошибкой, и приложите текст ошибки Lua или снимок экрана.
