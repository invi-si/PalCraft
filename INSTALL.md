# 설치와 제거 · v1.2.0-beta.2

## 먼저 확인하세요

- Windows 싱글 플레이용입니다. Xbox 및 Game Pass 설치 경로와 멀티플레이는 지원 대상으로 안내하지 않습니다.
- 게임을 종료하고 세이브, 모드 설정, 개인 스킨을 백업합니다. 기존 버전에서 수동 설치로 넘어간다면 기존 제거기를 먼저 실행하세요.
- [Palworld용 UE4SS](https://github.com/Okaetsu/RE-UE4SS/releases/tag/experimental-palworld), [PalSchema](https://github.com/Okaetsu/PalSchema/releases) 0.6.71 이상을 준비합니다. Workshop 4.0 사용 시 0.6.72 이상이 필요합니다.
- 본인이 보유한 Minecraft Java 1.21.11 바닐라를 한 번 실행하세요. 리소스 폴더는 보통 `%APPDATA%\.minecraft`입니다. 다른 버전의 jar나 리소스 팩만으로 대체할 수 없습니다.

## 설치

[Releases](https://github.com/invi-si/PalCraft/releases/tag/v1.2.0-beta.2) → Assets에서 Installer-and-Overlay.zip을 받으세요. 선택 사항으로 PowerShell의 `Get-FileHash 파일명.zip` 결과를 같은 릴리스의 SHA256SUMS.txt와 비교할 수 있습니다. 둘이 다르면 실행하지 마세요. ZIP 전체를 짧은 경로에 풀고 아래 중 하나만 선택하세요.

| 원하는 방식 | 실행 파일 | 절차 |
|---|---|---|
| 설치기 | Install-PalCraft.bat | Palworld.exe가 있는 폴더와 마인크래프트 폴더를 확인하고 All을 선택합니다. |
| 직접 덮어쓰기 | Make-Overlay.bat | 대상 게임 폴더를 지정합니다. 생성이 끝나면 표시된 PalCraft-Local-날짜.zip의 **내용물**을 Palworld.exe가 있는 폴더에 합칩니다. |

폴더 전체를 교체하면 다른 모드가 사라질 수 있습니다. 안쪽 파일을 합치고, mods.txt를 직접 관리한다면 PalCraft를 활성화하세요. 개인용 ZIP은 사용 중인 UE4SS 경로 기준으로 생성되며 다른 사람에게 공유할 수 없습니다. 설치·생성 중에는 게임이나 다른 설치기를 동시에 실행하지 마세요.

## 확인과 제거

새 월드에 들어가 Tab을 열고 제작법과 아이템 목록을 확인하세요. Esc로 닫은 후 이동이 되는지도 확인하세요. 문제가 생기면 게임을 종료한 뒤 설치 로그의 첫 오류를 확인합니다. 설치 기록을 지우거나 설치 도중 생긴 미완성 폴더를 직접 덮어쓰지 마세요.

게임을 닫고 Uninstall-PalCraft.bat를 실행합니다. 해당 게임 폴더를 확인한 뒤 YES를 입력하세요. 설치된 모드 파일은 게임 폴더의 PalCraft-uninstall-backup으로 이동하며 세이브와 개인 스킨은 유지됩니다. 월드에서 모드 콘텐츠까지 원상복구되는 것은 아니므로 설치 전 백업을 보관하세요. 설치 기록이 없는 경우에는 제거기가 중단됩니다.

[알려진 제한](RELEASE_NOTES.md) · [오류 제보](https://github.com/invi-si/PalCraft/issues/new?template=bug.yml)
