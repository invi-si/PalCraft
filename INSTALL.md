# 설치와 제거 · v1.2.0-beta.2

## 먼저 확인하세요

**r4에서는 제작법, 팰 보관함, 기술, 팰 도감의 첫 페이지 전환 지연을 줄였습니다.** 전체 설치 또는 HUD와 스킨 설치 시 이 PC의 게임 파일로 아이콘 묶음을 만듭니다. 기존 사용자도 개선 사항을 적용하려면 세이브를 백업하고 게임을 종료한 뒤 r4로 다시 설치하세요. 팰월드 Windows 1.1.1.106792에서 확인했으며, 다른 빌드에서는 팰월드 아이콘을 개별적으로 불러올 수 있습니다.

- Windows 싱글 플레이용입니다. Xbox 및 Game Pass 설치 경로와 멀티플레이는 지원 대상으로 안내하지 않습니다.
- 게임을 종료하고 세이브, 모드 설정, 개인 스킨을 백업합니다. 기존 버전에서 수동 설치로 넘어간다면 기존 제거기를 먼저 실행하세요.
- **설치기 r4**는 빠진 선행 모드만 공식 GitHub에서 받아 SHA-256으로 확인합니다. 처음 설치할 때는 인터넷 연결이 필요합니다. 호환되는 기존 UE4SS와 PalSchema는 그대로 두며, 팰크래프트를 제거해도 두 모드는 남습니다.
- 본인이 보유한 Minecraft Java 1.21.11 바닐라를 한 번 실행하세요. 리소스 폴더는 보통 `%APPDATA%\.minecraft`입니다. 다른 버전의 jar나 리소스 팩만으로 대체할 수 없습니다.

## 선행 모드를 고르는 방식

| 기존 상태 | 설치기 r4 동작 |
|---|---|
| 둘 다 없음 | [UE4SS 4.0.0](https://github.com/Okaetsu/RE-UE4SS/releases/tag/palworld-4.0.0)과 [PalSchema 0.6.73](https://github.com/Okaetsu/PalSchema/releases/tag/0.6.73) 설치 |
| UE4SS 4.0.0만 있음 | PalSchema 0.6.73만 추가 |
| UE4SS 2281fa31만 있음 | [PalSchema 0.6.71](https://github.com/Okaetsu/PalSchema/releases/tag/0.6.71)만 추가 |
| 호환되는 두 모드가 있음 | 다운로드와 선행 모드 설치 생략 |
| 중복 로더, 불완전한 설치, 호환되지 않는 구버전 | 덮어쓰지 않고 중단. 기존 설치처에서 호환 버전을 맞춘 후 다시 실행 |

Workshop판과 수동판 UE4SS를 함께 로드하면 충돌합니다. 다른 로더 경로나 비활성화된 모드는 자동으로 판별하지 못할 수 있습니다. 4.0.0에는 PalSchema 0.6.72 이상이 필요합니다. 수동 ZIP에는 생성 당시 빠져 있던 선행 모드가 들어가므로 같은 PC에서 설치 상태가 바뀌기 전에만 적용하세요. GitHub 연결이나 해시 검증이 실패하면 파일을 임의로 바꾸지 말고 오류를 제보하세요.

## 설치

[Releases](https://github.com/invi-si/PalCraft/releases/tag/v1.2.0-beta.2) → Assets에서 [Installer-and-Overlay-r4.zip](https://github.com/invi-si/PalCraft/releases/download/v1.2.0-beta.2/PalCraft-v1.2.0-beta.2-Installer-and-Overlay-r4.zip)을 받으세요. 선택 사항으로 PowerShell의 `Get-FileHash 파일명.zip` 결과를 같은 릴리스의 SHA256SUMS-r4.txt와 비교할 수 있습니다. 둘이 다르면 실행하지 마세요. ZIP 전체를 짧은 경로에 풀고 아래 중 하나만 선택하세요.

| 원하는 방식 | 실행 파일 | 절차 |
|---|---|---|
| 설치기 | Install-PalCraft.bat | **한국어** 또는 **English**를 선택합니다. Palworld.exe가 있는 폴더와 마인크래프트 폴더를 확인하고 **전체**를 선택합니다. |
| 직접 덮어쓰기 | Make-Overlay.bat | 대상 게임 폴더를 지정합니다. 생성이 끝나면 표시된 PalCraft-Local-날짜.zip의 **내용물**을 Palworld.exe가 있는 폴더에 합칩니다. |

폴더 전체를 교체하면 다른 모드가 사라질 수 있습니다. 안쪽 파일을 합치고, mods.txt를 직접 관리한다면 PalCraft를 활성화하세요. 개인용 ZIP은 사용 중인 UE4SS 경로 기준으로 생성되며 다른 사람에게 공유할 수 없습니다. 설치·생성 중에는 게임이나 다른 설치기를 동시에 실행하지 마세요.

## 확인과 제거

새 월드에 들어가 Tab을 열고 제작법과 아이템 목록을 확인하세요. Esc로 닫은 후 이동이 되는지도 확인하세요. 문제가 생기면 게임을 종료한 뒤 설치 로그의 첫 오류를 확인합니다. 설치 기록을 지우거나 설치 도중 생긴 미완성 폴더를 직접 덮어쓰지 마세요.

게임을 닫고 Uninstall-PalCraft.bat를 실행합니다. 해당 게임 폴더를 확인한 뒤 YES를 입력하세요. 설치된 모드 파일은 게임 폴더의 PalCraft-uninstall-backup으로 이동하며 세이브와 개인 스킨은 유지됩니다. 월드에서 모드 콘텐츠까지 원상복구되는 것은 아니므로 설치 전 백업을 보관하세요. 설치 기록이 없는 경우에는 제거기가 중단됩니다.

[알려진 제한](RELEASE_NOTES.md) · [오류 제보](https://github.com/invi-si/PalCraft/issues/new?template=bug.yml)
