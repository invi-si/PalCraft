# PalCraft v1.2.0-beta.2 · 공개 베타

**Windows 싱글 플레이** · 기존 세이브를 백업한 뒤 별도 월드에서 먼저 확인하세요. [설치 안내](https://github.com/invi-si/PalCraft/blob/main/INSTALL.md) · [오류 제보](https://github.com/invi-si/PalCraft/issues/new?template=bug.yml)

## 다운로드

**r4에서는 제작법, 팰 보관함, 기술, 팰 도감의 첫 페이지 전환 지연을 줄였습니다.** 전체 설치 또는 HUD와 스킨 설치 시 이 PC의 게임 파일로 아이콘 묶음을 만듭니다. 기존 사용자도 개선 사항을 적용하려면 세이브를 백업하고 게임을 종료한 뒤 r4로 다시 설치하세요. 팰월드 Windows 1.1.1.106792에서 확인했으며, 다른 빌드에서는 팰월드 아이콘을 개별적으로 불러올 수 있습니다.

설치기를 실행하면 한국어 또는 English를 선택할 수 있습니다.

**설치기 r4**는 빠진 선행 모드만 공식 GitHub에서 받아 SHA-256으로 확인합니다. 처음 설치할 때는 인터넷 연결이 필요합니다. 호환되는 기존 UE4SS와 PalSchema는 그대로 두며, 팰크래프트를 제거해도 두 모드는 남습니다. 새 설치에는 UE4SS 4.0.0과 PalSchema 0.6.73을 사용합니다. 게임 콘텐츠는 beta.2와 같습니다.

- [**Installer-and-Overlay-r4.zip**](https://github.com/invi-si/PalCraft/releases/download/v1.2.0-beta.2/PalCraft-v1.2.0-beta.2-Installer-and-Overlay-r4.zip) 하나로 설치, 개인용 ZIP 생성, 제거가 가능합니다. 전체 압축을 풀고 Install-PalCraft.bat 또는 Make-Overlay.bat 중 하나만 실행하세요.
- **Uninstaller.zip**은 설치 폴더를 지운 사용자를 위한 별도 제거기입니다. 게임 폴더에 남은 설치 기록을 읽습니다.
- [**SHA256SUMS-r4.txt**](https://github.com/invi-si/PalCraft/releases/download/v1.2.0-beta.2/SHA256SUMS-r4.txt)는 r4 설치기 검증용입니다. 기존 SHA256SUMS.txt는 구형 설치기와 별도 제거기용입니다. 아래 Source code는 개발용입니다.

Palworld용 UE4SS 및 PalSchema 0.6.71 이상이 필요합니다. Workshop 4.0은 0.6.72 이상을 사용하세요. 본인 소유의 Minecraft Java Edition 1.21.11 바닐라를 먼저 실행하세요. 각 PC에서 로컬 리소스를 가져오므로 완성된 개인용 ZIP은 재배포하지 마세요.

## 이번 베타

- 섬과 보스 전투, 제작 및 인벤토리 관련 변경을 포함합니다. beta.1에서 누락된 마법 부여된 책과 네더의 별 아이콘, 크리에이티브 탭 이미지 12개, 개인 스킨 캐시 생성을 수정했습니다.
- 테스트한 beta.2에서 개인 테스트 월드 전용 파티 기술 보정 기능을 제외하고, 공개 베타용 설치기와 안내문을 갱신했습니다. [읽기 전용 개발 MCP](https://github.com/invi-si/PalCraft/blob/main/docs/MCP.ko.md)는 소스 저장소에서 선택해 사용할 수 있습니다.
- 개인 촬영 도구, 별도 모드, 마인크래프트 원본 리소스와 음악은 배포하지 않습니다. 일부 레이드 연출과 아이콘은 영상과 다를 수 있습니다.

## 확인한 범위와 알려진 문제

r4에서 생성한 아이콘 묶음과 UI 수정본으로 제작법, 팰 보관함, 기술, 팰 도감을 총 74회 전환했습니다. 재설치와 제거, 개인용 ZIP 생성은 별도 폴더에서 확인했습니다.

테스트 월드에서 스킨·인벤토리·제작법·퀘스트·크리에이티브 목록을 확인했습니다. 공개용 ZIP의 전체 설치, 별도 제거 및 개인용 ZIP 생성은 게임과 분리한 폴더에서 검증했습니다. 새 설치기 GUI부터 모든 보스까지 다시 플레이한 검증은 남아 있습니다.

월드에 따라 위더나 워든의 이동·공격이 멈출 수 있습니다. 일부 PalSchema 0.6.72 환경에서 게임 함수 네 개를 찾지 못해 잘못된 아이템의 자동 정리가 동작하지 않을 수 있습니다. 월드 로딩이 조금 길어질 수 있으며, 보관함을 처음 열 때 약간의 지연이 남을 수 있습니다.

**English** · Public beta for Windows single player. Installer r4 reduces delays when browsing recipes, Pal storage, technology and the Paldeck. Full and HUD installs build icon atlases from your own game files. To update, back up saves, close the game and reinstall with r4. Tested on Palworld Windows 1.1.1.106792. Other builds may load Palworld icons individually. Back up saves. Extract Installer-and-Overlay and run Install-PalCraft.bat or Make-Overlay.bat. Choose 한국어 or English on startup. Installer r4 downloads only missing prerequisites from the official GitHub releases and checks SHA-256. A clean install uses UE4SS 4.0.0 and PalSchema 0.6.73. Compatible installations are preserved. Never combine Workshop and manual loaders. Uninstalling PalCraft leaves shared dependencies intact. Launch vanilla Minecraft Java 1.21.11 once first. Never redistribute generated overlays. [English guide](https://github.com/invi-si/PalCraft/blob/main/README.en.md).
