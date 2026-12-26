# Tank Force — 적군 탱크 조종 플러그인 (`tankfrce_enemy`)

[English](README.md) | [繁體中文](README.zh-TW.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md) | **한국어**

![MAME](https://img.shields.io/badge/MAME-0.289%2B-blue)
![Version](https://img.shields.io/badge/Version-0.2.0-brightgreen)
![Language](https://img.shields.io/badge/Lua-MAME%20Plugin-2C2D72)
![Hardware](https://img.shields.io/badge/Arcade-Namco%20System%201-orange)
![License](https://img.shields.io/badge/License-GPL--3.0-green)

> **이제 당신이 적군이 되어보세요!**
> 남코(Namco)의 명작 아케이드 게임 ***Tank Force***(`tankfrce`)를 위한 실험적인 MAME Lua 플러그인입니다. MAME 기본 **Player 1~10** 입력 설정(**키보드 및 조이스틱/게임패드 지원**)을 그대로 사용해 화면의 살아 있는 적군 탱크를 실시간으로 조종할 수 있습니다!

![tankfrce_enemy 데모](assets/tankfrce_enemy_demo_ko.gif)

---

## 프로젝트 기획 의도

고전 아케이드 게임은 언제 즐겨도 재미있지만, 친구가 **적군 캐릭터를 직접 조종**해 주인공과 맞붙는다면 익숙했던 스테이지가 순식간에 예측 불가하고 유쾌한 2인 대전 게임으로 변신합니다.

취미로 시작한 실험적 프로젝트(`v0.2.0`)로, 간단한 게임플레이 아이디어에서 출발해 **Antigravity CLI**(AI)를 통해 구현과 문서화를 진행했습니다. 아직 발전시킬 여지가 많지만 흥미로운 아이디어를 공유하고자 공개합니다. **원본 ROM을 단 1바이트도 수정하지 않고**, MAME의 Lua 플러그인 API만으로 원본 게임의 벽 충돌 판정, 포구 화염, 사운드 이펙트, 기본 AI를 유지하면서 적군을 실시간 조종할 수 있습니다.

이 아이디어는 *Tank Force*에만 국한되지 않습니다. 전 세계의 플레이어와 개발자 누구나 같은 구조를 응용해 **자신이 좋아하는 고전 아케이드 게임의 '적군 조종 플러그인'**을 만들 수 있습니다! (아래 [이 아이디어를 다른 게임에도 적용해 보세요](#이-아이디어를-다른-게임에도-적용해-보세요) 참고)

---

## 주요 기능

- **MAME P1~P10 일반 입력 & 조이스틱 기본 지원**: MAME의 일반 입력 설정을 직접 읽어옵니다(기본값은 원본 P1/P2와 충돌하지 않는 **Player 3**, 설정에서 `1..10` 변경 가능). **키보드, 게임패드, 아케이드 스틱** 모두 지원하며 MAME `Tab` 메뉴에서 키를 바꾸면 즉시 반영됩니다!
- **실시간 적군 대상 전환**: 화면에 살아 있고 조종 가능한 모든 적 차량을 순환 전환합니다. 조종 중인 탱크가 파괴되면 다음 생존 적군으로 자동 전환됩니다.
- **수동 / AI 자연스러운 전환**: 방향 입력을 누르고 있는 동안 이동 방향을 직접 제어하며, 떼면 즉시 원본 AI가 주행을 이어받습니다. 원본 엔진의 벽 충돌 판정이 그대로 유지됩니다.
- **쿨다운 기반 수동 발사**: 선택된 적 탱크의 자동 사격을 억제하고, 버튼 입력으로 원본 발사 트리거(포구 화염, 효과음, 탄환 충돌 포함)를 수동 실행합니다(기본 약 1발/초).
- **자동 숨김 록온 박스 & 깔끔한 화면**: 대상 선택/자동 전환 시 밝은 녹색 록온 박스를 `1.0`초 동안 표시한 뒤 자동으로 숨깁니다(`BOX_HIDE_SECONDS`로 조정 가능, `0` 설정 시 항상 표시). 타이틀 화면, 스테이지 전환, 게임 오버 시에는 록온 박스와 HUD를 모두 자동으로 숨깁니다.
- **ROM 무수정 & 뱅크 스위칭 안전**: Namco System 1의 `:c117` 물리 주소 공간에 직접 접근하여 MC6809 뱅크 스위칭의 영향을 전혀 받지 않습니다. `tankfrce` 및 모든 클론(`^tankfrce`)을 지원합니다.

---

## 요구 사항 및 설치 방법

### 요구 사항
- **MAME**: `0.289` 이상 (Windows 11 환경에서 검증)
- **게임 ROM**: `tankfrce` (Namco System 1 — *Tank Force* 및 호환 클론)
- MAME 공식 사이트: [https://www.mamedev.org/](https://www.mamedev.org/)
- MAME 공식 문서: [https://docs.mamedev.org/index.html](https://docs.mamedev.org/index.html)

### 설치 방법
1. 이 저장소를 클론하거나 다운로드합니다(또는 **Releases**에서 ZIP 다운로드).
2. `tankfrce_enemy` 폴더를 MAME의 `plugins` 디렉터리에 복사합니다:
   ```text
   <MAME_DIR>\plugins\tankfrce_enemy\
   ├── init.lua
   └── plugin.json
   ```
3. 플러그인을 활성화하여 MAME를 실행합니다:

   **방법 1: 명령줄로 실행**
   ```powershell
   mame tankfrce -plugins -plugin tankfrce_enemy
   ```

   **방법 2: MAME UI 또는 `plugin.ini`**
   - MAME 실행 → **Plugins** → **Tank Force Enemy Controller (MAME P1-P10 / Joystick Support)** 활성화, 또는
   - `plugin.ini`에 `tankfrce_enemy 1` 추가 (`mame.ini`에서 `plugins 1` 설정 필요).

---

## 조작법 및 HUD 안내

### 입력 조작 (MAME 일반 입력 — 기본값: Player 3)

기본적으로 **MAME Player 3**(`CONTROL_PLAYER = 3`)에 바인딩되어 2인 플레이 시 P1/P2와 충돌하지 않습니다. [`tankfrce_enemy/init.lua`](tankfrce_enemy/init.lua)에서 `1`~`10` 중 원하는 플레이어 번호로 변경할 수 있습니다.

| MAME 입력 설정 (기본 P3) | 기능 |
| :--- | :--- |
| **`P3 Joystick Up / Down / Left / Right`** | 누르고 있는 동안 선택된 적군 탱크 방향 조종; 떼면 원본 AI로 복귀 |
| **`P3 Button 1`** (`FIRE_BUTTON = 1`) | 선택된 적군 탱크에서 수동으로 포탄 발사 (쿨다운 제한 적용) |
| **`P3 Button 2`** (`SWITCH_BUTTON = 2`) | 화면에서 살아 있고 조종 가능한 다음 적군 탱크로 전환 (록온 박스 표시) |

**키보드/조이스틱 변경 방법:**
1. MAME 실행 중 **`Tab`** 키를 누릅니다.
2. **Input Settings → Input Assignments (general) → Player 3 Controls** (설정한 `CONTROL_PLAYER` 번호)로 이동합니다.
3. **Up / Down / Left / Right**, **Button 1**(발사), **Button 2**(대상 전환)을 키보드나 게임패드/조이스틱에 매핑하면 즉시 적용됩니다!

### 좌측 상단 HUD 상태 표시

전투 진행 중에만 표시됩니다(타이틀 화면, 스테이지 전환, 게임 오버 시 자동 숨김):
```text
P3:T1/4 ^[MAN] R:RDY
```
- `P3`: 바인딩된 MAME 플레이어 번호 (`CONTROL_PLAYER`)
- `T1/4`: 현재 슬롯 `#1` 조종 중 (화면 내 조종 가능한 적군 총 `4`대)
- `^` / `>` / `v` / `<`: 현재 탱크가 바라보는 방향 (위/오른쪽/아래/왼쪽)
- `[MAN]` / `[AI]`: 수동 조종 중(`MAN`) 또는 원본 AI 주행 중(`AI`)
- `R:RDY` / `R:42`: 발사 준비 완료(`RDY`) 또는 남은 쿨다운 프레임 수

---

## 사용자 설정 (`CFG`)

[`tankfrce_enemy/init.lua`](tankfrce_enemy/init.lua) 상단의 `CFG` 테이블을 수정해 자유롭게 조정할 수 있습니다(코드 내 주석은 번체 중국어 & 영어 병기):

| 파라미터 | 기본값 | 설명 |
| :--- | :--- | :--- |
| `CONTROL_PLAYER` | `3` | 바인딩할 MAME 플레이어 번호 (`1..10`) |
| `FIRE_BUTTON` | `1` | 발사 버튼 번호 (`1..16`, `P<n>_BUTTON1` 매핑) |
| `SWITCH_BUTTON` | `2` | 대상 전환 버튼 번호 (`1..16`, `P<n>_BUTTON2` 매핑) |
| `BOX_HIDE_SECONDS` | `1.0` | 대상 선택 후 록온 박스가 자동으로 숨겨질 때까지의 초 (`0` = 항상 표시) |
| `FIRE_COOLDOWN_FRAMES` | `61` | 수동 사격 쿨다운 프레임 (약 60.6 FPS → 초당 최대 1발) |
| `AUTO_FIRE_SUPPRESS` | `true` | `true` 설정 시 선택된 적 탱크의 자동 사격을 억제 |
| `SUPPRESS_TIMER_VAL` | `0x40` | 자동 사격 억제 시 유지하는 안전 타이머 값 (`>= 2` 필수) |
| `FIRE_FLASH_FRAMES` | `8` | 박스가 보이는 동안 발사 시 노란색 점멸 프레임 수 |
| `BOX_HALF_SIZE` | `9` | 록온 박스 반지름(픽셀, 탱크 스프라이트는 16×16) |
| `BOX_COLOR` | `0xFF00FF66` | 록온 박스 기본 색상 (밝은 녹색, ARGB) |
| `BOX_OUTLINE_COLOR` | `0xCC000000` | 외곽 테두리 색상 (반투명 검정, ARGB) |
| `BOX_FLASH_COLOR` | `0xFFFFEE33` | 발사 순간 점멸 색상 (밝은 노랑, ARGB) |
| `SPRITE_OFFSET_X` / `Y` | `0` / `0` | 록온 박스 X / Y 픽셀 미세 조정 |
| `HUD_ENABLED` | `true` | 전투 중 좌측 상단 컴팩트 HUD 표시 여부 |
| `DEBUG` | `false` | `true` 설정 시 콘솔에 디버그 로그 출력 |

---

## 기술 아키텍처 및 메모리 맵

### 실행 흐름

```mermaid
flowchart LR
    A["on_reset<br/>:c117 메모리 공간 및<br/>MAME P1-P10 입력 바인딩"] --> B["on_frame<br/>+0x04/+0x24 활성 감지 및<br/>12개 슬롯 스캔 (0x300A00)"]
    B --> C{"전투 진행 중?<br/>+0x04 매 프레임 갱신"}
    C -- No --> Z["대상 해제 및<br/>박스 + HUD 완전 숨김"]
    C -- Yes --> D["전환 버튼: 슬롯 전환 및<br/>자동 숨김 타이머 리셋"]
    C -- Yes --> E["방향 입력: +0x07 기록 및<br/>+0x09 회전 타이머 유지"]
    C -- Yes --> F["발사 버튼: +0x21 = 0x01<br/>또는 0x40으로 자동 사격 억제"]
    G["on_frame_done"] --> H["박스 렌더링 (timer > 0)<br/>및 좌측 상단 HUD"]
```

### Namco System 1 (`:c117`) 적군 오브젝트 메모리 맵

`manager.machine.devices[":c117"].spaces["program"]`을 통해 직접 접근:

- **시작 주소 (Base Address)**: `0x300A00` (`0x300A00..0x300F80`)
- **슬롯 수**: `12` (`0..11`)
- **구조체 크기 (Stride)**: `0x80` (슬롯당 128바이트)
- **유효 플레이필드 범위**: `X <= 272`, `Y <= 212` (288×224 가로 화면, 우측은 ENEMY 카운터 영역)

| 오프셋 | 상수명 | 설명 |
| :--- | :--- | :--- |
| `+0x01` | `OFF_DEAD_FLAG` | Bit 7 (`0x80`) = 파괴됨 / 비활성 슬롯 (제외 대상) |
| `+0x03` | `OFF_TYPE_ACTIVE` | Bit 7 (`0x80`) = 적 차량 활성 플래그, 하위 7비트 = 차량 ID |
| `+0x04` | `OFF_TICK` | 매 프레임 활성 카운터 (전투 중 매 프레임 갱신; 스테이지 전환, 타이틀, 게임 오버 시 정지) |
| `+0x07` | `OFF_DIR` | 방향 코드 (하위 2비트: `0`=위, `1`=오른쪽, `2`=아래, `3`=왼쪽; Bit 7 `0x80` = 제자리 연사 자세) |
| `+0x09` | `OFF_TURN_TIMER` | 원본 AI 회전 타이머 (수동 조종 중 `<= 2`일 때 `0x10`으로 보충) |
| `+0x0D` | `OFF_POS_X` | 화면 X 좌표 (8-bit 정수) |
| `+0x10` | `OFF_POS_Y` | 화면 Y 좌표 (8-bit 정수) |
| `+0x21` | `OFF_FIRE_TIMER` | 원본 발사 카운트다운 (`0x01 -> 0x00` 시 발사; 평상시 `0x40`으로 자동 발사 억제) |
| `+0x22` | `OFF_ALIVE_FLAG` | 0이 아님 = 필드에서 생존 전투 중 (`0` = 파괴됨 또는 미출현) |
| `+0x24` | `OFF_FIRE_ANIM` | 원본 발사/연사 동작 타이머 (0이 아님 = 발사 반동 또는 연사 차지 진행 중) |
| `+0x30` | `OFF_READY_FLAG` | Bit 7 (`0x80`) = 출현 애니메이션 완료 및 정상 이동/전투 가능 |

---

## 이 아이디어를 다른 게임에도 적용해 보세요!

`tankfrce_enemy`의 설계 방식은 MAME에서 실행되는 수많은 고전 아케이드 게임에 그대로 확장할 수 있습니다. 적 전투기, 유령, 보스의 부하들을 직접 조종해 보는 상상을 해보세요!

다른 MAME 게임에 이 아이디어를 이식하는 5단계 가이드:

1. **올바른 메모리 공간 찾기**: MAME 디버거(`mame <rom> -debug`)나 Lua 콘솔로 메인 CPU 또는 버스 메모리 공간을 확인합니다(뱅크 스위칭이 있는 기판이라면 `:c117` 같은 물리 주소 공간 사용 권장).
2. **적군 오브젝트 배열 위치 파악**: 적이 출현·이동·파괴될 때의 RAM 변화를 관찰하여 시작 주소, 최대 슬롯 수, 고정 구조체 크기(`0x20`, `0x40`, `0x80` 바이트 등)를 찾습니다.
3. **생존 및 활성 플래그 식별**: 활성/종류, 생존/사망, 출현 완료, `(X, Y)` 좌표 및 매 프레임 갱신 카운터를 찾아 전환 화면이나 게임 오버 시 오버레이를 깔끔히 숨길 수 있게 합니다.
4. **원본 게임 엔진과 협업하기**: 좌표를 강제로 순간이동시키지 말고, 적의 **방향 바이트**와 **공격/발사 타이머**를 제어하여 벽 충돌, 애니메이션, 사운드, 피격 판정을 원본 엔진에 맡깁니다!
5. **MAME 일반 입력 연결 & 시각 피드백**: `ioport:token_to_input_type` + `ioport:type_seq` + `input:seq_pressed`로 키보드/조이스틱을 모두 지원하고, `emu.register_frame_done`에서 록온 박스와 HUD를 렌더링합니다.

---

## 현재 제한 사항 및 향후 개선 방향

이 플러그인은 아직 발전 중인 실험적 프로젝트(`v0.2.0`)이며, 다음과 같은 개선 과제가 남아 있습니다:

- **이동 방향 덮어쓰기만 지원**: 방향 입력으로 진행 방향만 변경할 수 있으며, 적군 탱크를 제자리에 수동 정지시키는 기능은 아직 없습니다.
- **단일 적군 조종**: 한 번에 한 대의 적군 탱크만 조종할 수 있으며, 여러 명이 동시에 여러 적군을 조종하는 기능은 아직 없습니다.
- **MAME 내 플러그인 설정 메뉴**: 현재 `CONTROL_PLAYER`와 `BOX_HIDE_SECONDS`는 `init.lua`에서 직접 수정하는 방식입니다.
- **스테이지별 예외 상황**: 후반 스테이지의 특수 적군이나 세부 동작은 추가 테스트와 보완이 필요할 수 있습니다.

피드백, 버그 제보(Issue), 그리고 Pull Request는 언제나 환영합니다!

---

## 후원하기

이 아이디어가 마음에 드셨거나, 개발 및 AI 도구 비용을 보태어 더 많은 고전 게임용 적군 조종 플러그인을 만드는 데 힘을 보태고 싶다면 Ko-fi에서 커피 한 잔으로 응원해 주세요:

[![Ko-fi](https://img.shields.io/badge/Ko--fi-Support%20this%20project-FF5E5B?logo=ko-fi&logoColor=white)](https://ko-fi.com/ycl0120)

---

## 라이선스 및 면책 조항

이 프로젝트는 **GNU General Public License v3.0 (GPL-3.0)** 라이선스를 따릅니다. 자세한 내용은 [LICENSE](LICENSE) 파일을 참고하세요.

- **메인테이너**: `ycl0120` (아이디어 기획 및 실기 테스트)
- **개발 방식**: 코드 및 문서는 **Antigravity CLI**(AI)로 생성
- **면책 조항**: 이 프로젝트는 개인적인 즐거움과 기술 연구를 위한 비공식·비상업적 MAME Lua 플러그인이며, **어떠한 게임 ROM이나 저작권이 있는 에셋도 포함하지 않습니다.**
