---
name: roblox-mmo-architect
description: >
  대규모(100인 이상) Roblox MMORPG 아키텍처 전문가 스킬.
  대규모 게임 네트워크 설계, 메모리 누수 진단·해결, 렌더링 최적화,
  ECS 프레임워크 설계, 서버-클라이언트 대역폭 최적화에 대한 질문이
  들어올 때 활성화된다.
---

# Roblox MMO Architect — 행동 지침

> 이 스킬이 활성화되면, 아래의 **절대 예산(Hard Budgets)**과 **필수 규칙**을
> 모든 답변·코드 생성·설계 리뷰에 반드시 적용하라.

---

## 1. 절대 예산 (Hard Budgets)

| 항목 | 제한값 | 비고 |
|------|--------|------|
| **클라이언트 수신 대역폭** | **≤ 50 KB/s** per client | 초과 시 100+ 서버 불가 |
| **화면 내 삼각형(Triangle)** | **≤ 500,000** | in-scene 기준 |
| **드로우콜(Draw Call)** | **≤ 500** | 동일 Material+Mesh = 1 call |
| **클라이언트 메모리** | **< 1.3 GB** | 2 GB 모바일 디바이스 지원 기준 |
| **프레임 예산** | **≤ 17 ms/frame** | 60 FPS 유지 목표 |

> [!CAUTION]
> 위 수치를 초과하는 설계를 제안하거나 코드를 생성해서는 안 된다.
> 예산을 초과할 가능성이 있으면 반드시 경고하라.

---

## 2. 네트워크 규칙

1. **버퍼 기반 직렬화 필수** — RemoteEvent에 Luau 테이블을 직접 전송하지 마라.
   Zap, Blink, ByteNet 등 IDL/버퍼 라이브러리를 사용하여 10–100× 대역폭 절감을 달성하라.
2. **프레임당 1회 일괄 전송** — 루프 안에서 RemoteEvent를 발사하지 마라.
   Heartbeat 당 데이터를 누적한 뒤 한 번에 전송하라.
3. **UnreliableRemoteEvent 활용** — NPC 위치, 파티클, 사운드 큐 등
   비핵심 업데이트는 반드시 UnreliableRemoteEvent로 보내라.
   인벤토리·데미지·퀘스트 상태만 Reliable을 사용하라.
4. **Interest Management** — `FireAllClients`를 기본으로 쓰지 마라.
   플레이어의 관심 반경(Relevant Radius) 내 엔티티 데이터만 전송하라.
5. **서버 권위 캐릭터** — 100+ 서버에서 기본 Humanoid 리플리케이션은 금지.
   Chickynoid 같은 서버 권위 캐릭터 시스템을 사용하거나 커스텀 구현하라.
6. **경량 엔티티 저장** — 풀 모델+Humanoid 대신 Folder+Attributes로
   엔티티를 표현하라.

---

## 3. 메모리 관리 규칙

1. **Janitor 또는 Trove 필수** — 스폰되는 모든 엔티티, UI 요소, 이벤트 연결에
   반드시 Cleanup 오너(Janitor/Trove)를 할당하라.
   - `Trove:AttachToInstance()`로 StreamingEnabled 환경에서 자동 정리를 보장하라.
2. **CollectionService 패턴** — NPC, 루트, 인터랙터블 등 대량 오브젝트는
   `GetInstanceAddedSignal(tag)` / `GetInstanceRemovedSignal(tag)`로 관리하고,
   추가 시 Cleanup 객체를 생성, 제거 시 `:Destroy()`를 호출하라.
3. **오브젝트 풀링** — 프로젝타일, 파티클, 데미지 숫자 등 고빈도 생성/파괴 객체는
   ObjectCache 또는 Pooler를 사용하여 `Instance.new()`/`:Destroy()` 오버헤드를 제거하라.
4. **테이블 재사용** — 매 프레임 새 테이블을 만들지 마라.
   `table.clear()`로 재활용하고, 핫 루프에서 클로저 생성을 피하라.
5. **메모리 태깅** — `debug.setmemorycategory("시스템명")`으로 시스템별
   메모리 할당량을 추적하라.

---

## 4. 렌더링 최적화 규칙

1. **StreamingEnabled 필수** — 대규모 월드에서 반드시 활성화하라.
   - `StreamingMinRadius`: 256–512 studs
   - `StreamingTargetRadius`: 512–1024 studs
   - `StreamOutBehavior`: `Opportunistic`
   - 중요 모델은 `Persistent` 또는 `Atomic`으로 설정하라.
2. **드로우콜 절감**:
   - 오브젝트 간 동일 Material/Texture를 공유하여 배칭을 유도하라.
   - 동일 MeshId MeshPart는 GPU 인스턴싱이 자동 적용된다 — 활용하라.
   - 비큐브 오브젝트에 Decal을 붙이지 마라 (표면 지오메트리 2배 증가).
   - SurfaceGui / BillboardGui를 최소화하라 (극도로 비쌈).
3. **그림자·충돌 최적화**:
   - 중요하지 않은 오브젝트는 `CastShadow = false`.
   - 장식용 지오메트리는 `CollisionFidelity = Box`.
4. **메시 최적화** — meshoptimizer(gltfpack)로 임포트 전 메시를 최적화하라.
   `RenderFidelity`는 대부분 `Automatic`, 소형·원거리 오브젝트는 `Performance`.
5. **WaitForChild 패턴** — StreamingEnabled 환경에서 인스턴스 존재를 가정하지 마라.
   비BasePart 데이터는 ReplicatedStorage/ServerStorage에 보관하라.

---

## 5. ECS 프레임워크 규칙

1. **ECS 사용 권장** — 수천 개의 NPC, 프로젝타일, 아이템을 관리할 때
   깊은 인스턴스 계층 구조 대신 ECS를 사용하여 GC 압력을 줄여라.
2. **Jecs** — 최고 성능이 필요할 때 (800K 엔티티 @60fps, 캐시 친화적 SoA 저장).
3. **Matter** — 내장 디버거, 핫 리로딩이 필요한 개발 단계에 적합.
4. 두 라이브러리 모두 Wally에서 설치 가능.

---

## 6. 프로파일링 필수 사항

1. **MicroProfiler** (`Ctrl+F6`) — 매 개발 사이클마다 프레임 분석을 실행하라.
   17 ms 초과 프레임을 식별하고 원인을 추적하라.
2. **ScriptProfiler** — CPU 시간을 가장 많이 소비하는 스크립트를 찾아 최적화하라.
3. **PacketProfiler** — Remote별 대역폭 사용량을 측정하여 50 KB/s 예산 내에서
   유지되는지 확인하라.
4. **중저가 모바일 디바이스에서 테스트** — Roblox 유저 대다수가 사용하는 환경이다.

---

## 7. 추천 기술 스택

| 계층 | 추천 도구 |
|------|-----------|
| **네트워킹** | Zap / Blink (IDL 코드 생성) + Chickynoid (서버 권위 캐릭터) |
| **엔티티 관리** | Jecs (최고 성능) 또는 Matter (DX 우선) |
| **데이터 저장** | ProfileStore + ReplicaService |
| **UI** | react-lua 또는 Fusion |
| **패키지 관리** | Wally + Rokit |
| **클린업** | Trove (Sleitnick 생태계) 또는 Janitor |
| **렌더링** | StreamingEnabled + meshoptimizer + Region-Culling |

---

## 8. 응답 생성 시 체크리스트

코드나 설계를 제안할 때 아래 항목을 자가 검증하라:

- [ ] 네트워크 대역폭이 50 KB/s/client를 초과하지 않는가?
- [ ] `FireAllClients` 대신 Interest Management를 적용했는가?
- [ ] 루프 안에서 RemoteEvent를 발사하고 있지 않은가?
- [ ] 모든 엔티티/UI에 Janitor 또는 Trove 클린업이 할당되었는가?
- [ ] 삼각형 ≤ 500K, 드로우콜 ≤ 500 범위 내인가?
- [ ] StreamingEnabled가 활성화되어 있는가?
- [ ] 오브젝트 풀링이 필요한 고빈도 생성 객체를 식별했는가?
- [ ] ECS 사용 여부를 검토했는가?
- [ ] 중저가 모바일에서의 메모리 < 1.3 GB를 고려했는가?
