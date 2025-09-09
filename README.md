ASTRACAT Resolver
=================

Минимальный каркас рекурсивного DNS-резолвера на базе libkres (Knot Resolver library).

Что внутри
- src/ - исходники на C (main + resolver module)
- Makefile - сборка через pkg-config (требуется libkres.pc доступен в PKG_CONFIG_PATH)
- etc/ - пример конфигурации (anchors, hints)
- doc/ - краткая документация и примечания по развертыванию
- bin/ - результат сборки (при make)

Важно
- Требуется установить libkres (knot-resolver library) и libknot (Knot DNS library).
  На Debian/Ubuntu: пакеты могут называться `knot-resolver` и `libknot-dev` / `libkres`.
  Проверьте наличие файла `libkres.pc` (pkg-config) — возможно понадобится добавить PKG_CONFIG_PATH.
- Этот проект — готовый каркас и отправная точка. Для продакшена потребуется дополнительная отладка и тестирование.
- См. документацию Knot Resolver для API и подробностей реализации: https://github.com/CZ-NIC/knot-resolver и https://knot-resolver.readthedocs.io.

Сборка
```
make
sudo setcap 'cap_net_bind_service=+ep' bin/astracat    # если хотите слушать 53 без root
./bin/astracat
```

Автор: ASTRACAT (шаблон)
