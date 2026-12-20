# xrctl · 3D SBS

[English](../README.md) · [简体中文](#zh-cn) · [Español](#es) · [Português (Brasil)](#pt-br) · [Français](#fr) · [日本語](#ja) · [Deutsch](#de) · [Русский](#ru) · [한국어](#ko) · [العربية](#ar)

<a id="zh-cn"></a>

## 简体中文

[在浏览器中测试 3D 显示效果](https://raydeoliveira.github.io/glassweave/)

在 Apple 芯片 Mac 或 x86_64 Linux 上用 Homebrew 安装。以下命令模拟 XREAL Air 2 Pro 切换到左右格式，不需要连接眼镜或输入许可证密钥。

```sh
brew install raydeoliveira/tap/xrctl
xrctl probe --fixture xreal-air --json
xrctl mode 3d-sbs --fixture xreal-air --dry-run --json
```

确认 `wrote` 为 `false`。`target_surface` 中的 3840 × 1080 表示每眼 1920 × 1080。查看已连接设备时，运行 `xrctl probe --json` 并检查 `commands`。Rokid 和雷鸟 RayNeo 尚不支持软件切换模式。所有型号均未在实机上验证。

<a id="es"></a>

## Español

[Abrir la prueba 3D en el navegador](https://raydeoliveira.github.io/glassweave/)

Usa Homebrew en un Mac con chip de Apple o en Linux x86_64. Simula el modo 3D lado a lado de las XREAL Air 2 Pro sin conectar gafas ni activar una licencia.

```sh
brew install raydeoliveira/tap/xrctl
xrctl probe --fixture xreal-air --json
xrctl mode 3d-sbs --fixture xreal-air --dry-run --json
```

Comprueba que `wrote` sea `false`. En `target_surface`, 3840 × 1080 significa 1920 × 1080 por ojo. Para ver las funciones de unas gafas conectadas, busca `commands` en `xrctl probe --json`. El programa no cambia el modo de Rokid ni RayNeo. Ningún modelo se ha verificado en gafas físicas.

<a id="pt-br"></a>

## Português (Brasil)

[Abrir o teste 3D no navegador](https://raydeoliveira.github.io/glassweave/)

Use o Homebrew em um Mac com chip da Apple ou no Linux x86_64. Simule o modo 3D lado a lado dos óculos XREAL Air 2 Pro sem conectar os óculos nem ativar uma licença.

```sh
brew install raydeoliveira/tap/xrctl
xrctl probe --fixture xreal-air --json
xrctl mode 3d-sbs --fixture xreal-air --dry-run --json
```

Confira se `wrote` é `false`. Em `target_surface`, 3840 × 1080 equivale a 1920 × 1080 por olho. Para ver os recursos de um aparelho conectado, procure `commands` em `xrctl probe --json`. O programa não troca o modo dos modelos Rokid ou RayNeo. Nenhum modelo foi verificado em óculos reais.

<a id="fr"></a>

## Français

[Ouvrir le test 3D dans le navigateur](https://raydeoliveira.github.io/glassweave/)

Avec Homebrew sur Mac à puce Apple ou Linux x86_64, simulez le mode 3D côte à côte des XREAL Air 2 Pro sans lunettes ni clé de licence.

```sh
brew install raydeoliveira/tap/xrctl
xrctl probe --fixture xreal-air --json
xrctl mode 3d-sbs --fixture xreal-air --dry-run --json
```

Vérifiez que `wrote` vaut `false`. Dans `target_surface`, 3840 × 1080 correspond à 1920 × 1080 par œil. Pour des lunettes connectées, consultez `commands` dans le résultat de `xrctl probe --json`. La commande de changement de mode ne fonctionne pas sur Rokid ou RayNeo. Aucun modèle n’a été testé sur du matériel réel.

<a id="ja"></a>

## 日本語

[ブラウザーで3D表示をテストする](https://raydeoliveira.github.io/glassweave/)

Apple シリコン搭載の Mac または x86_64 Linux で Homebrew を使い、XREAL Air 2 Pro の 3D 表示への切り替えをシミュレーションします。グラスもライセンスキーも不要です。

```sh
brew install raydeoliveira/tap/xrctl
xrctl probe --fixture xreal-air --json
xrctl mode 3d-sbs --fixture xreal-air --dry-run --json
```

`wrote` が `false` で、`target_surface` が 3840 × 1080（片目あたり 1920 × 1080）になっていることを確認します。接続した機器で使える操作は `xrctl probe --json` の `commands` で確認できます。Rokid と RayNeo のモード切り替えには未対応です。全機種とも実機では未検証です。

<a id="de"></a>

## Deutsch

[3D-Test im Browser öffnen](https://raydeoliveira.github.io/glassweave/)

Mit Homebrew auf einem Mac mit Apple-Chip oder unter Linux x86_64 kannst du den Wechsel der XREAL Air 2 Pro in den 3D-Modus simulieren. Dafür brauchst du weder Brille noch Lizenzschlüssel.

```sh
brew install raydeoliveira/tap/xrctl
xrctl probe --fixture xreal-air --json
xrctl mode 3d-sbs --fixture xreal-air --dry-run --json
```

Prüfe, ob `wrote` auf `false` steht und `target_surface` 3840 × 1080 meldet. Das sind 1920 × 1080 je Auge. Für angeschlossene Geräte zeigt `xrctl probe --json` die verfügbaren Befehle unter `commands`. Bei Rokid und RayNeo lässt sich der Modus nicht per Software umschalten. Tests an echten Brillen stehen für alle Modelle aus.

<a id="ru"></a>

## Русский

[Открыть 3D-тест в браузере](https://raydeoliveira.github.io/glassweave/)

На Mac с чипом Apple или в Linux x86_64 с Homebrew можно смоделировать переход XREAL Air 2 Pro в режим 3D. Очки и лицензионный ключ для этого не нужны.

```sh
brew install raydeoliveira/tap/xrctl
xrctl probe --fixture xreal-air --json
xrctl mode 3d-sbs --fixture xreal-air --dry-run --json
```

Убедитесь, что в поле `wrote` указано `false`, а в `target_surface` — 3840 × 1080, то есть 1920 × 1080 на глаз. Для подключённых очков проверьте список `commands` в выводе `xrctl probe --json`. Переключение режима у Rokid и RayNeo не поддерживается. Ни одна модель пока не проверена на реальных очках.

<a id="ko"></a>

## 한국어

[브라우저에서 3D 표시 테스트하기](https://raydeoliveira.github.io/glassweave/)

Apple Silicon Mac 또는 x86_64 Linux에서 Homebrew를 사용해 XREAL Air 2 Pro의 3D 모드 전환을 시뮬레이션합니다. 안경이나 라이선스 키는 필요하지 않습니다.

```sh
brew install raydeoliveira/tap/xrctl
xrctl probe --fixture xreal-air --json
xrctl mode 3d-sbs --fixture xreal-air --dry-run --json
```

`wrote`가 `false`이고 `target_surface`가 3840 × 1080인지 확인하세요. 한쪽 눈당 1920 × 1080입니다. 안경을 연결한 경우 `xrctl probe --json`의 `commands` 목록을 확인하세요. Rokid와 RayNeo의 모드 전환은 지원하지 않습니다. 아직 실제 안경에서 검증한 모델은 없습니다.

<a id="ar"></a>

## العربية

[فتح اختبار العرض ثلاثي الأبعاد في المتصفح](https://raydeoliveira.github.io/glassweave/)

استخدم Homebrew على جهاز Mac بمعالج Apple أو على Linux x86_64. تحاكي الأوامر وضع العرض جنبًا إلى جنب في نظارات XREAL Air 2 Pro دون توصيل نظارات أو تفعيل ترخيص.

```sh
brew install raydeoliveira/tap/xrctl
xrctl probe --fixture xreal-air --json
xrctl mode 3d-sbs --fixture xreal-air --dry-run --json
```

تحقق من أن قيمة `wrote` هي `false`. الدقة 3840 × 1080 في `target_surface` تعني 1920 × 1080 لكل عين. لمعرفة الأوامر المتاحة لجهاز متصل شغّل `xrctl probe --json` وراجع `commands`. لا يدعم البرنامج تبديل الوضع في نظارات Rokid أو RayNeo. لم تُختبر النماذج على نظارات فعلية.
