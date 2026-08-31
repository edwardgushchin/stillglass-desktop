<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/stillglass-logo-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/stillglass-logo.svg">
    <img src="assets/stillglass-logo.svg" alt="Stillglass" width="560">
  </picture>
</p>

<h3 align="center">Цельный рабочий стол GNOME из актуальных upstream-компонентов.</h3>

<p align="center">Stillglass согласует Shell, Files, поверхности GTK и значки в единый опыт, не превращая привычные приложения в самостоятельные долгоживущие форки.</p>

<p align="center">
  <a href="https://github.com/edwardgushchin/stillglass-desktop/actions/workflows/workspace-contracts.yml">
    <img alt="Проверка контрактов рабочего пространства" src="https://github.com/edwardgushchin/stillglass-desktop/actions/workflows/workspace-contracts.yml/badge.svg?branch=main">
  </a>
  <a href="LICENSE">
    <img alt="Лицензия GPL-3.0-or-later" src="https://img.shields.io/badge/license-GPL--3.0--or--later-blue?style=flat-square">
  </a>
  <img alt="Базовая версия GNOME 50.4" src="https://img.shields.io/badge/GNOME%20baseline-50.4-4A86CF?style=flat-square">
  <img alt="Целевая упаковка Arch Linux x86-64" src="https://img.shields.io/badge/packaging-Arch%20Linux%20x86--64-1793D1?style=flat-square">
  <img alt="Участники GitHub" src="https://img.shields.io/github/contributors/edwardgushchin/stillglass-desktop?style=flat-square">
  <img alt="Последний коммит GitHub" src="https://img.shields.io/github/last-commit/edwardgushchin/stillglass-desktop?style=flat-square">
</p>

<p align="center">
  <a href="#-о-проекте">О проекте</a> ·
  <a href="#-скриншоты">Скриншоты</a> ·
  <a href="#-философия">Философия</a> ·
  <a href="#-пользовательский-опыт">Возможности</a> ·
  <a href="#-компоненты">Компоненты</a> ·
  <a href="#-состояние-проекта">Состояние</a> ·
  <a href="#-сборка-и-проверка">Сборка</a> ·
  <a href="#-документация">Документация</a> ·
  <a href="#-участие-и-поддержка">Участие</a> ·
  <a href="#-лицензия-и-upstream">Лицензия</a>
</p>

<p align="center"><a href="README.md">English version</a></p>

## 📸 Скриншоты

Это прямые снимки изолированной F5-сцены Stillglass размером 1280×800, а не макеты. В них нет окон или пользовательских данных родительского рабочего стола. Вместе они показывают все визуальные слои, которыми владеет проект: поверхности GNOME Shell, нативный док, overview и сетку приложений, Files, оформление GTK, семейство значков и общий язык контекстных меню. У интегратора `stillglass-desktop` нет отдельного интерфейса. Обои Firewatch передаются только как разрешённый фон F5-сцены и не распространяются вместе со Stillglass.

<p align="center">
  <img src="assets/screenshots/desktop-and-dock.png" alt="Рабочий стол Stillglass с единой верхней панелью и нативным доком" width="100%">
  <br>
  <sub>Единая поверхность рабочего стола, верхняя панель и нативный док</sub>
</p>

<table>
  <tr>
    <td width="50%" align="center">
      <img src="assets/screenshots/calendar-and-notifications.png" alt="Календарь и уведомления Stillglass" width="100%">
      <br>
      <sub>Календарь и уведомления</sub>
    </td>
    <td width="50%" align="center">
      <img src="assets/screenshots/overview-and-dock.png" alt="Обзор Stillglass с нативным доком" width="100%">
      <br>
      <sub>Overview и нативный док</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="assets/screenshots/application-grid.png" alt="Сетка приложений Stillglass и семейство значков" width="100%">
      <br>
      <sub>Сетка приложений и семейство значков</sub>
    </td>
    <td width="50%" align="center">
      <img src="assets/screenshots/files-and-icons.png" alt="Окно Files Stillglass с оранжевыми значками папок" width="100%">
      <br>
      <sub>Files, поверхности GTK и палитра папок</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="assets/screenshots/file-context-menu.png" alt="Файловое контекстное меню Stillglass в Files" width="100%">
      <br>
      <sub>Контекстное меню Files</sub>
    </td>
    <td width="50%" align="center">
      <img src="assets/screenshots/desktop-context-menu.png" alt="Контекстное меню рабочего стола Stillglass на фоне обоев Firewatch" width="100%">
      <br>
      <sub>Согласованное меню рабочего стола Shell</sub>
    </td>
  </tr>
</table>

## 🚀 О проекте

Stillglass — это семейство downstream-компонентов рабочего стола GNOME, которое заставляет выбранные независимые части Linux-системы работать и выглядеть как единое целое. Проект согласует GNOME Shell, Files, визуальный слой GTK 3/4, поверхности приложений на libadwaita и семейство значков через общий контракт поведения и оформления.

Stillglass не является отдельным дистрибутивом Linux или набором слабо связанных расширений. Принятый опыт закрепляется точечными изменениями исходного кода, дизайн-токенами, интеграционными тестами, воспроизводимым предварительным размещением, нативными пакетами и контролируемым откатом.

## 🧭 Философия

Независимость компонентов — одновременно сильная и слабая сторона экосистемы Linux. С одной стороны, любой компонент может развиваться и быть заменён без необходимости заменять вместе с ним весь рабочий стол. Пользователь свободен собрать систему, которая подходит именно ему. С другой стороны, те же границы мешают выстроить цельный опыт для всей системы: поведение, визуальный язык и сценарии взаимодействия проектируются разными командами и развиваются в разном темпе.

Stillglass — попытка совместить эти качества для осознанно выбранного набора компонентов. Проект согласует UX и UI оболочки, Files, меню, уведомлений, дока, GTK-приложений и значков, чтобы они воспринимались частями одного рабочего стола, а не коллекцией несвязанных продуктов.

При этом Stillglass не стремится создавать постоянные, независимо развивающиеся форки GNOME Shell, Nautilus и остальных продуктов. Изменения поддерживаются как небольшие downstream-слои и переносятся поверх последних совместимых upstream-релизов. Пользователь сохраняет привычные приложения и улучшения их актуальных версий, получая при этом цельный и намеренно согласованный UX/UI.

## ✨ Пользовательский опыт

Текущий профиль Stillglass объединяет:

- единый спокойный язык матового стекла для панели, меню, уведомлений, календаря, Quick Settings, дока и выбранных поверхностей приложений;
- согласованные типографику, интервалы, геометрию углов и время взаимодействий в GNOME Shell и Files;
- нативный док с поддержкой нескольких мониторов и интеграцией с overview и сеткой приложений;
- встроенные в исходный код индикаторы состояния, погоду и имя активного приложения без runtime-зависимости от исходных расширений;
- согласованные слои GTK и значков, в которых акцент и палитры папок остаются заменяемыми дизайн-токенами;
- изолированное предварительное размещение, проверку пакетов, явную установку в живую систему и откат через пакеты.

Stillglass изменяет только те компоненты, которые необходимы для этого контракта. В текущей базе Mutter остаётся upstream-компонентом, а поведение внешних приложений, не относящееся к интеграции рабочего стола, остаётся в зоне их собственных проектов.

## 🧩 Компоненты

Пять репозиториев остаются независимыми, сохраняют upstream-историю и содержат проверяемые downstream-стеки изменений:

| Репозиторий | Текущая upstream-база | Ответственность |
| --- | --- | --- |
| [`stillglass-shell`](https://github.com/edwardgushchin/stillglass-shell) | GNOME Shell `50.4` | Поверхности Shell, нативные интеграции, док и поведение взаимодействий |
| [`stillglass-nautilus`](https://github.com/edwardgushchin/stillglass-nautilus) | Nautilus `50.2.2` | Изменения Files, которые нельзя безопасно выразить в GTK или Shell |
| [`stillglass-gtk-theme`](https://github.com/edwardgushchin/stillglass-gtk-theme) | Зафиксированный WhiteSur GTK | Поверхности GTK 3/4, оформление для libadwaita и визуальные токены |
| [`stillglass-icon-theme`](https://github.com/edwardgushchin/stillglass-icon-theme) | Зафиксированный WhiteSur icons | Семейство значков, семантические ресурсы и заменяемые палитры |
| `stillglass-desktop` | Согласованные зафиксированные ревизии | Контракты рабочего пространства, сборка, упаковка, установка и откат |

Точные совместимые ревизии задаёт `config/components.lock`. В документе об [архитектуре](docs/ARCHITECTURE.md) объясняется разделение upstream-исходников, дизайн-токенов, поведения и развёртывания.

## 🚧 Состояние проекта

Stillglass активно разрабатывается и пока не имеет стабильного пользовательского релиза. Сейчас репозиторий представляет проверяемый профиль рабочего стола для сборки из исходников, а не универсальный установщик для любого дистрибутива Linux.

| Область | Текущее состояние |
| --- | --- |
| Проверенная база рабочего стола | GNOME Shell `50.4`, Nautilus `50.2.2`, GNOME Wayland |
| Целевая упаковка | Семейство Arch Linux, `x86_64` |
| Композитор | Upstream Mutter и текущий поставщик размытия `gnome-rounded-blur` |
| Модель поставки | Пять локальных pacman-пакетов из проверенного дерева предварительного размещения |
| Этап допуска | Полная вложенная сессия VS Code F5, визуальная приёмка и журналы без ошибок |
| Установка в живую систему | Явное подтверждение, предварительный снимок и откат через пакеты |

[Матрица миграции](docs/MIGRATION_STATUS.md) отделяет уже принадлежащее исходному коду Stillglass поведение от работы за границами принятого профиля. Успешная сборка или упаковка сама по себе не объявляется визуальной приёмкой.

## 🛠 Сборка и проверка

Текущий процесс рассчитан на машину разработки из семейства Arch Linux. Репозитории должны быть соседями, чтобы интегратор мог проверить их происхождение от upstream-проектов и зафиксированные ревизии:

```bash
mkdir stillglass-workspace
cd stillglass-workspace

git clone https://github.com/edwardgushchin/stillglass-desktop.git
git clone --branch stillglass/50.4 https://github.com/edwardgushchin/stillglass-shell.git
git clone --branch stillglass/50.2.2 https://github.com/edwardgushchin/stillglass-nautilus.git
git clone --branch stillglass/main https://github.com/edwardgushchin/stillglass-gtk-theme.git
git clone --branch stillglass/main https://github.com/edwardgushchin/stillglass-icon-theme.git

git -C stillglass-shell remote add upstream https://gitlab.gnome.org/GNOME/gnome-shell.git
git -C stillglass-nautilus remote add upstream https://gitlab.gnome.org/GNOME/nautilus.git
git -C stillglass-gtk-theme remote add upstream https://github.com/vinceliuice/WhiteSur-gtk-theme.git
git -C stillglass-icon-theme remote add upstream https://github.com/vinceliuice/WhiteSur-icon-theme.git

cd stillglass-desktop
make status
./tests/test-layout.sh
./tests/test-lock.sh
./tests/test-deployment-contract.sh
```

Эти проверки воспроизводят переносимые контракты рабочего пространства из публичного CI. Полный этап сопровождения дополнительно требует инструменты упаковки Arch и вложенную среду допуска F5.

Собрать все устанавливаемые компоненты в изолированное дерево и проверить его:

```bash
make stage
make stage-check
```

Создать и проверить пакеты Arch, не устанавливая их:

```bash
make package
make package-check
```

Эти команды не изменяют живой рабочий стол. Установка является отдельной явной операцией с требованиями к машине, приватным снимком состояния и обычным выходом и входом в GNOME. Перед ней необходимо прочитать полное руководство по [развёртыванию и откату](docs/DEPLOYMENT.md).

## 📚 Документация

| Документ | Назначение |
| --- | --- |
| [Архитектура](docs/ARCHITECTURE.md) | Владение слоями, обновление upstream и граница развёртывания |
| [Состояние миграции](docs/MIGRATION_STATUS.md) | Подтверждённое поведение в исходниках и оставшийся объём |
| [Стеки изменений](docs/PATCH_STACK.md) | Планируемая атомарная серия downstream-изменений |
| [Развёртывание](docs/DEPLOYMENT.md) | Контракт предварительного размещения, установки, приёмки и отката |
| [Участие](CONTRIBUTING.md) | Структура репозиториев, рабочий процесс и требования приёмки |
| [Поддержка](SUPPORT.md) | Каналы вопросов и состав полезного отчёта |
| [Безопасность](SECURITY.md) | Приватные сообщения об уязвимостях и граница проекта |

## 🤝 Участие и поддержка

Отчёты об ошибках, предложения по дизайну и точечные изменения приветствуются. Сначала прочитайте [руководство по поддержке](SUPPORT.md), проверьте существующие [issues](https://github.com/edwardgushchin/stillglass-desktop/issues) и [discussions](https://github.com/edwardgushchin/stillglass-desktop/discussions), затем выберите подходящий шаблон.

Перед pull request прочитайте [CONTRIBUTING.md](CONTRIBUTING.md) и [Code of Conduct](CODE_OF_CONDUCT.md). Изменение интерфейса не завершено, пока его спецификация, автоматические проверки, визуальная приёмка во вложенной F5-сессии и полные чистые журналы не согласуются. Предполагаемые уязвимости следует передавать приватно по [политике безопасности](SECURITY.md).

## 💻 Участники

<a href="https://github.com/edwardgushchin/stillglass-desktop/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=edwardgushchin/stillglass-desktop" alt="Участники Stillglass">
</a>

## 📃 Лицензия и upstream

Интеграционный код и документация этого репозитория доступны по лицензии [GNU GPL v3 или более поздней версии](LICENSE). Каждый репозиторий компонента сохраняет собственную upstream-лицензию, уведомления об авторских правах и атрибуцию. GNOME, GNOME Shell и Nautilus являются товарными знаками или проектами своих владельцев; Stillglass — независимый downstream-проект, не одобренный GNOME Foundation.
