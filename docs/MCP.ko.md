# PalCraft MCP · 로컬 개발 도구

Python 3.10 이상, 표준 라이브러리만 사용합니다. 소스 저장소를 내려받고 MCP 클라이언트에서 아래의 실제 경로를 지정하세요. 게임이나 설치기에 자동 등록되지 않습니다.

```json
{
  "mcpServers": {
    "palcraft": {
      "command": "python",
      "args": ["-X", "utf8", "D:/Mods/PalCraft/tools/mcp/server.py"],
      "env": {
        "PALCRAFT_GAME": "D:/Games/Palworld",
        "PALCRAFT_LOG": "D:/Games/Palworld/Mods/NativeMods/UE4SS/UE4SS.log"
      }
    }
  }
}
```

소스만 볼 때는 env 전체를 생략하세요. PALCRAFT_GAME은 Palworld.exe가 있는 폴더입니다. PALCRAFT_LOG는 실제 UE4SS.log 경로로 바꾸세요. 연결 방식은 stdio입니다.

| 도구 | 요청 예시 | 확인 범위 |
|---|---|---|
| palcraft_catalog | 추가된 모듈 목록을 보여줘 | 저장소의 PalSchema 모듈과 Lua 파일 수 |
| palcraft_search | term에 Wither를 넣어서 등록 코드를 찾아줘 | Lua, JSON, 개발 문서에서 문자열 최대 20건 |
| palcraft_status | 설치 버전과 빠진 에셋이 있는지 봐줘 | 설치 당시 기록의 버전, 팩, 완료 여부, 누락 개수 |
| palcraft_verify | 설치 이후 바뀐 코드가 있는지 봐줘 | 설치 기록의 Lua와 스키마 JSON 경로 및 SHA-256 비교 |
| palcraft_log | 최근 로더 오류 건수를 집계해줘 | UE4SS.log 마지막 2 MiB의 관련 키워드 줄 수 |

설치 기록 자체의 신뢰성, PAK·개인 리소스, 현재 월드의 정상 동작까지 보증하지 않습니다. 로그의 동일 오류가 여러 줄로 세어질 수 있습니다. 소스 검색은 체크아웃한 코드를 읽습니다. 신뢰할 수 있는 저장소에서만 실행하세요.

공개판은 읽기 전용입니다. 개인 테스트 월드의 스폰·텔레포트·레이드 제어, 파일 쓰기와 임의 명령 실행은 포함하지 않습니다. 외부 네트워크 연결은 열지 않습니다. 연결한 AI 클라이언트에 검색 결과 등이 전달될 수 있으므로 비밀 정보를 소스에 넣지 마세요.

[개발 기록으로 보는 점검 순서](MODDING.ko.md)
