# PalCraft · 팰크래프트

**팰월드에서 마인크래프트 스킨을 입고, 블록으로 집을 짓고, 위더와 싸워 보세요.** 팰크래프트는 두 게임을 좋아하는 팬이 만든 비공식 싱글 플레이 모드입니다.

[**설치기 r4 다운로드**](https://github.com/invi-si/PalCraft/releases/download/v1.2.0-beta.2/PalCraft-v1.2.0-beta.2-Installer-and-Overlay-r4.zip) · [릴리스 안내](https://github.com/invi-si/PalCraft/releases/tag/v1.2.0-beta.2) · [설치와 제거](INSTALL.md) · [오류 제보](https://github.com/invi-si/PalCraft/issues/new?template=bug.yml) · [개발 가이드](docs/MODDING.ko.md) · [English](README.en.md)

> **v1.2.0-beta.2** · Windows 싱글 플레이용입니다. 버그가 남아 있으니 세이브를 백업하고 새 월드에서 먼저 시작해 주세요. 이전 정식 버전은 [v1.1](https://github.com/invi-si/PalCraft/releases/tag/v1.1)입니다.

## 어디부터 가볼까요?

- **평원섬**에서 알렉스와 거래하고 대장장이 브람, 화살 제작자 리나를 만나 보세요.
- **사막섬, 정글섬, 버섯섬**에는 각각 Ivory Rattle, Mossback, Fungal Host가 기다리고 있습니다.
- 팰월드 자원을 바꿔 마인크래프트 방식으로 아이템을 만들고 블록을 배치하세요. 직접 쓰던 스킨도 가져올 수 있습니다.
- 워든과 위더, 엔더드래곤에 도전하거나 전용 레이드에서 히로빈을 만나 보세요.
- 건축부터 해 보고 싶다면 전체 설치 후 Esc → 게임 모드에서 크리에이티브로 전환하고 Tab → 아이템 목록을 여세요. 모드 선택은 월드별로 저장됩니다.

## 설치는 두 가지 방법 중 하나만

Windows용 Palworld와 본인 소유의 **Minecraft Java Edition 1.21.11**을 준비하세요. 마인크래프트 바닐라 버전을 한 번 실행해 두세요.

**r4에서는 제작법, 팰 보관함, 기술, 팰 도감의 첫 페이지 전환 지연을 줄였습니다.** 전체 설치 또는 HUD와 스킨 설치 시 이 PC의 게임 파일로 아이콘 묶음을 만듭니다. 기존 사용자도 개선 사항을 적용하려면 세이브를 백업하고 게임을 종료한 뒤 r4로 다시 설치하세요. 팰월드 Windows 1.1.1.106792에서 확인했으며, 다른 빌드에서는 팰월드 아이콘을 개별적으로 불러올 수 있습니다.

**설치기 r4**는 빠진 선행 모드만 공식 GitHub에서 받아 SHA-256으로 확인합니다. 처음 설치할 때는 인터넷 연결이 필요합니다. 호환되는 기존 UE4SS와 PalSchema는 그대로 두며, 팰크래프트를 제거해도 두 모드는 남습니다.

1. 게임을 종료하고 [설치 패키지 r4](https://github.com/invi-si/PalCraft/releases/download/v1.2.0-beta.2/PalCraft-v1.2.0-beta.2-Installer-and-Overlay-r4.zip)를 짧은 경로에 전부 풉니다. 소스 코드 ZIP으로는 설치할 수 없습니다.
2. **자동 설치**는 `Install-PalCraft.bat`를 실행하고 **한국어** 또는 **English**를 선택하세요. 두 게임 폴더를 확인하세요. 영상처럼 플레이하려면 **전체**를 선택하세요.
3. **수동 설치**를 선호하면 2번을 건너뛰고 `Make-Overlay.bat`를 실행하세요. 생성된 개인용 ZIP 안의 폴더를 Palworld.exe 옆에 합칩니다. 생성된 파일에는 본인 게임의 리소스가 들어 있으니 공유하지 마세요.

제거는 설치 패키지의 `Uninstall-PalCraft.bat` 또는 [별도 제거기](https://github.com/invi-si/PalCraft/releases/download/v1.2.0-beta.2/PalCraft-v1.2.0-beta.2-Uninstaller.zip)를 사용하세요. 설치 기록이 필요합니다. [설치 전 점검 및 복구 안내](INSTALL.md)

## 버그를 발견했다면

[제보 양식](https://github.com/invi-si/PalCraft/issues/new?template=bug.yml)에 **어디서 무엇을 했는지, 예상과 실제 결과, 새 월드에서도 발생하는지** 알려 주세요. 공개 게시판입니다. 개인 경로, 계정 정보, 토큰, 세이브와 전체 로그를 올리지 마세요. [기존 제보 검색](https://github.com/invi-si/PalCraft/issues)

## 모드 개발자분들께

자유롭게 포크해서 더 재미있는 기능을 만들어 주세요. 재현 가능한 버그 수정과 호환성 개선 PR을 환영합니다.

- [PalCraft MCP](docs/MCP.ko.md) · AI 도구에서 소스와 등록 데이터 검색, 설치 기록 확인, 파일 비교, UE4SS 오류 집계가 가능합니다. Python 표준 라이브러리로 실행하는 선택 사항입니다.
- [다음 모드를 만들 때 참고할 기록](docs/MODDING.ko.md) · 위더가 한 번 공격한 뒤 멈춘 사례, 입력 복구, 에셋 누락, 프레임 지연을 조사한 순서와 배포 점검법을 정리했습니다.
- [코드 구조](ARCHITECTURE.md) · [기여 방법](CONTRIBUTING.md) · [빌드 제약](BUILD.md) · [베타 변경 사항](RELEASE_NOTES.md)

코드는 [GPL-3.0-or-later](LICENSE), 자체 제작 아트는 [별도 라이선스](LICENSE-ART.md)를 따릅니다. [제3자 자료](THIRD_PARTY.md)도 확인하세요. Pocketpair, Mojang 또는 Microsoft의 공식 제품이 아닙니다.
